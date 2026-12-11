#!/usr/bin/env python3
"""Curated place photography pipeline for Ceylon Review.

    python3 tools/place_images/pipeline.py build   # download + verify + variants + manifest
    python3 tools/place_images/pipeline.py sql     # data migration from the manifest
    python3 tools/place_images/pipeline.py upload  # dry run: list what would be uploaded
    python3 tools/place_images/pipeline.py upload --apply   # needs approval + env vars

Inputs: selection.json (committed). Outputs: build/ (git-ignored image files),
manifest.json and the generated SQL (committed, reviewable).

Rules this script enforces:
* Wikimedia: one request at a time, >= 1 s apart, a User-Agent with contact
  details (WIKIMEDIA_CONTACT, per Wikimedia's policy), honours Retry-After;
  originals fetched once and cached in build/.
* Every original is checked against the SHA-1 that Commons publishes.
* Originals are stored byte-for-byte; only the WebP display variants are
  re-encoded (sRGB, EXIF orientation applied, metadata stripped).
* Credentials come only from the environment (SUPABASE_URL,
  SUPABASE_SERVICE_ROLE_KEY) and are never printed or written to disk.
"""
from __future__ import annotations

import argparse
import hashlib
import html
import io
import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

HERE = Path(__file__).resolve().parent
BUILD = HERE / "build"
SELECTION = HERE / "selection.json"
MANIFEST = HERE / "manifest.json"
REPO = HERE.parent.parent
SQL_OUT = REPO / "supabase" / "migrations" / "20261206000200_place_images_data.sql"
NEW_PLACES_SQL_OUT = REPO / "supabase" / "migrations" / "20261206000300_add_sigiriya_nine_arch_bridge.sql"

BUCKET = "place-images"
PROJECT_URL = "https://jrepeqykdgsckrlvujnt.supabase.co"  # public, also in app config
VARIANT_WIDTHS = (720, 1280, 1920, 2560)
COMPAT_WIDTH = 1280  # places.image_url points at this variant
WEBP_QUALITY = 82
# Wikimedia's User-Agent policy requires contact details (a URL or email) for
# automated clients; it answers 429 without them. The contact is supplied by
# the operator through WIKIMEDIA_CONTACT and is never committed.
def _ua() -> str:
    contact = os.environ.get("WIKIMEDIA_CONTACT", "").strip()
    if not contact:
        raise SystemExit("Set WIKIMEDIA_CONTACT (a URL or email) as Wikimedia's User-Agent policy requires.")
    return f"CeylonReviewPhotoPipeline/1.0 ({contact}) python-urllib/{sys.version_info[0]}.{sys.version_info[1]}"
API = "https://commons.wikimedia.org/w/api.php"
ALLOWED_LICENCES = re.compile(r"^(CC0|Public domain|CC BY(-SA)? [0-9.]+|FAL)$")
ALLOWED_HOSTS = {"commons.wikimedia.org", "upload.wikimedia.org"}

_last_request = [0.0]


def _get(url: str, *, binary: bool = False, tries: int = 5):
    host = urllib.parse.urlparse(url).hostname
    if host not in ALLOWED_HOSTS:
        raise ValueError(f"refusing to fetch from {host}")
    for attempt in range(tries):
        wait = 1.0 - (time.time() - _last_request[0])
        if wait > 0:
            time.sleep(wait)
        _last_request[0] = time.time()
        req = urllib.request.Request(url, headers={"User-Agent": _ua()})
        try:
            with urllib.request.urlopen(req, timeout=120) as r:
                data = r.read()
            return data if binary else json.loads(data)
        except urllib.error.HTTPError as e:
            if e.code in (429, 503):
                time.sleep(min(int(e.headers.get("Retry-After") or 0) or 10 * (attempt + 1), 120))
                continue
            raise
    raise RuntimeError(f"gave up after {tries} tries: {url}")


def _strip(s: str) -> str:
    s = re.sub(r"<[^>]+>", "", s or "")
    return re.sub(r"\s+", " ", html.unescape(s)).strip()


def commons_info(title: str) -> dict:
    q = {
        "action": "query", "format": "json", "maxlag": "5", "titles": title,
        "prop": "imageinfo", "iiprop": "url|size|sha1|mime|extmetadata",
    }
    r = _get(API + "?" + urllib.parse.urlencode(q))
    page = next(iter(r["query"]["pages"].values()))
    if "imageinfo" not in page:
        raise LookupError(f"not on Commons: {title}")
    ii = page["imageinfo"][0]
    m = ii.get("extmetadata", {})
    g = lambda k: _strip(m.get(k, {}).get("value", ""))
    return {
        "title": page["title"], "page": ii["descriptionurl"], "url": ii["url"],
        "width": ii["width"], "height": ii["height"], "sha1": ii["sha1"], "mime": ii["mime"],
        "licence": g("LicenseShortName"), "licence_url": g("LicenseUrl") or None,
        "artist": g("Artist"), "attribution": g("Attribution"), "credit": g("Credit"),
        "restrictions": g("Restrictions"), "description": g("ImageDescription")[:500],
    }


def _ext(mime: str) -> str:
    return {"image/jpeg": "jpg", "image/png": "png", "image/tiff": "tif", "image/webp": "webp"}[mime]


def _to_srgb(im):
    from PIL import Image, ImageCms, ImageOps
    im = ImageOps.exif_transpose(im)
    icc = im.info.get("icc_profile")
    if icc:
        try:
            src = ImageCms.ImageCmsProfile(io.BytesIO(icc))
            im = ImageCms.profileToProfile(im, src, ImageCms.createProfile("sRGB"), outputMode="RGB")
        except Exception:
            im = im.convert("RGB")
    return im.convert("RGB")


def build(args) -> None:
    from PIL import Image
    Image.MAX_IMAGE_PIXELS = 200_000_000
    selection = json.loads(SELECTION.read_text())
    entries = []
    for s in selection:
        if s["action"] not in ("replace", "rehost", "new_place"):
            entries.append({k: s[k] for k in ("place_id", "action")} | {"note": s.get("note", "")})
            continue
        info = commons_info(s["file"])
        if not ALLOWED_LICENCES.match(info["licence"]):
            raise SystemExit(f"{s['place_id']}: licence {info['licence']!r} not allowed")
        prefix = f"places/{s['place_id']}/{info['sha1'][:10]}"
        local = BUILD / prefix
        local.mkdir(parents=True, exist_ok=True)
        orig = local / f"original.{_ext(info['mime'])}"
        if not orig.exists() or hashlib.sha1(orig.read_bytes()).hexdigest() != info["sha1"]:
            print(f"  downloading {info['title']}", file=sys.stderr)
            data = _get(info["url"], binary=True)
            if hashlib.sha1(data).hexdigest() != info["sha1"]:
                raise SystemExit(f"{s['place_id']}: SHA-1 mismatch for {info['title']}")
            orig.write_bytes(data)
        raw = orig.read_bytes()
        im = _to_srgb(Image.open(io.BytesIO(raw)))
        W, H = im.size
        variants = []
        for w in [w for w in VARIANT_WIDTHS if w < W] or [W]:
            h = round(H * w / W)
            out = local / f"w{w}.webp"
            if not out.exists() or args.force:
                im.resize((w, h), Image.LANCZOS).save(out, "WEBP", quality=WEBP_QUALITY, method=6)
            b = out.read_bytes()
            variants.append({"width": w, "height": h, "path": f"{prefix}/{out.name}", "bytes": len(b),
                             "sha256": hashlib.sha256(b).hexdigest(), "content_type": "image/webp"})
        if not any(v["width"] == COMPAT_WIDTH for v in variants):
            raise SystemExit(f"{s['place_id']}: no {COMPAT_WIDTH}px variant")
        author = info["attribution"] or info["artist"]
        title = info["title"][5:].rsplit(".", 1)[0]
        public_domain = info["licence"] in ("CC0", "Public domain")
        entries.append({
            "place_id": s["place_id"], "action": s["action"], "role": "hero",
            "commons_title": info["title"], "source_url": info["page"],
            "original": {"path": f"{prefix}/{orig.name}", "content_type": info["mime"], "bytes": len(raw),
                         "sha1": info["sha1"], "sha256": hashlib.sha256(raw).hexdigest(),
                         "width": W, "height": H},
            "variants": variants,
            "focal_x": s["focal_x"], "focal_y": s["focal_y"], "alt_text": s["alt_text"],
            "author": author, "licence": info["licence"], "licence_url": info["licence_url"],
            "attribution_text": (f"“{title}” by {author}, {info['licence']}" if not public_domain
                                 else f"“{title}” by {author} ({info['licence']})") + ", via Wikimedia Commons",
            "restrictions": info["restrictions"], "commons_description": info["description"],
            "expected_current_image_url": s.get("expected_current_image_url"),
        })
        print(f"ok {s['place_id']:40} {W}x{H} {info['licence']:14} {len(variants)} variants", file=sys.stderr)
    MANIFEST.write_text(json.dumps({
        "generated_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "bucket": BUCKET, "project_url": PROJECT_URL, "compat_width": COMPAT_WIDTH,
        "entries": entries}, ensure_ascii=False, indent=1) + "\n")
    print(f"wrote {MANIFEST.relative_to(REPO)}", file=sys.stderr)


def public_url(path: str) -> str:
    return f"{PROJECT_URL}/storage/v1/object/public/{BUCKET}/{path}"


def _q(s) -> str:
    return "null" if s is None else "'" + str(s).replace("'", "''") + "'"


def sql(args) -> None:
    m = json.loads(Path(args.manifest).read_text())
    sel = {s["place_id"]: s for s in json.loads(Path(args.selection).read_text())}
    data_out, new_out = Path(args.out_dir) / SQL_OUT.name, Path(args.out_dir) / NEW_PLACES_SQL_OUT.name
    out = ["-- GENERATED by tools/place_images/pipeline.py sql from manifest.json. Do not edit by hand.",
           "-- Curated place photography: place_images rows + places.image_url updates.",
           "-- Every places update is guarded on the expected current value, so a row that",
           "-- changed since the audit is left alone (and shows up in the verification query).",
           "-- Re-running is safe: inserts skip existing heroes, updates match nothing twice.",
           "begin;", ""]
    for e in m["entries"]:
        pid, s = e["place_id"], sel[e["place_id"]]
        if e["action"] == "new_place":
            continue  # handled in the separate new-destinations migration
        if e["action"] == "placeholder":
            out += [f"-- {pid}: no licensed photo of the venue; show the designed placeholder.",
                    "insert into public.place_image_history (place_id, previous_image_url, new_image_url, reason)",
                    f"select id, image_url, '', 'misleading image removed pending official photography' from public.places",
                    f"where id = {_q(pid)} and image_url = {_q(s['expected_current_image_url'])};",
                    f"update public.places set image_url = '' where id = {_q(pid)} and image_url = {_q(s['expected_current_image_url'])};", ""]
            continue
        if e["action"] not in ("replace", "rehost"):
            continue
        out.append(_insert_image(e, s["expected_current_image_url"]))
        new_url = public_url(next(v["path"] for v in e["variants"] if v["width"] == m["compat_width"]))
        reason = {"replace": "licensed replacement", "rehost": "re-hosted from Wikimedia to own storage"}[e["action"]]
        if s.get("preserve_user_content"):
            reason += "; original community upload kept in history (object missing in storage)"
        out += ["insert into public.place_image_history (place_id, previous_image_url, new_image_url, reason)",
                f"select id, image_url, {_q(new_url)}, {_q(reason)} from public.places",
                f"where id = {_q(pid)} and image_url = {_q(s['expected_current_image_url'])};",
                f"update public.places set image_url = {_q(new_url)}",
                f"where id = {_q(pid)} and image_url = {_q(s['expected_current_image_url'])};", ""]
    out += ["commit;", ""]
    data_out.parent.mkdir(parents=True, exist_ok=True)
    data_out.write_text("\n".join(out))
    print(f"wrote {data_out}", file=sys.stderr)
    _new_places_sql(m, sel, new_out)


def _insert_image(e: dict, expected_url: str | None = None) -> str:
    """Insert the hero row; for an existing place only while it still shows the audited image."""
    o = e["original"]
    guard = f"id = {_q(e['place_id'])}" + ("" if expected_url is None else f" and image_url = {_q(expected_url)}")
    widths = "{" + ",".join(str(v["width"]) for v in e["variants"]) + "}"
    prefix = o["path"].rsplit("/", 1)[0]
    return "\n".join([
        "insert into public.place_images (place_id, role, sort, storage_prefix, original_path, original_content_type,",
        "  original_sha1, width, height, variant_widths, focal_x, focal_y, alt_text, author, licence, licence_url,",
        "  source_url, attribution_text)",
        f"select {_q(e['place_id'])}, 'hero', 0, {_q(prefix)}, {_q(o['path'])}, {_q(o['content_type'])},",
        f"  {_q(o['sha1'])}, {o['width']}, {o['height']}, '{widths}', {e['focal_x']}, {e['focal_y']}, {_q(e['alt_text'])},",
        f"  {_q(e['author'])}, {_q(e['licence'])}, {_q(e['licence_url'])}, {_q(e['source_url'])}, {_q(e['attribution_text'])}",
        f"where exists (select 1 from public.places where {guard})",
        "on conflict do nothing;"])


def _new_places_sql(m: dict, sel: dict, new_out: Path) -> None:
    new = [e for e in m["entries"] if e["action"] == "new_place"]
    out = ["-- GENERATED by tools/place_images/pipeline.py sql. Separate data change: new destinations.",
           "-- Facts: Wikidata (see docs/photos/NEW_DESTINATIONS.md). Ratings start at 0 with no reviews.",
           "begin;", ""]
    for e in new:
        p = sel[e["place_id"]]["place"]
        url = public_url(next(v["path"] for v in e["variants"] if v["width"] == m["compat_width"]))
        out += ["insert into public.places (id, name, category, district, latitude, longitude, rating, review_count,",
                "  description, image_url, trending)",
                f"values ({_q(e['place_id'])}, {_q(p['name'])}, {_q(p['category'])}, {_q(p['district'])}, {p['latitude']}, {p['longitude']},",
                f"  0, 0, {_q(p['description'])}, {_q(url)}, false)",
                "on conflict (id) do nothing;", _insert_image(e), ""]
    out += ["commit;", ""]
    new_out.write_text("\n".join(out))
    print(f"wrote {new_out}", file=sys.stderr)


def upload(args) -> None:
    m = json.loads(MANIFEST.read_text())
    files = []
    for e in m["entries"]:
        if e["action"] not in ("replace", "rehost", "new_place"):
            continue
        for f in [e["original"]] + e["variants"]:
            files.append((f["path"], f["content_type"], f["bytes"], f["sha256"] if "sha256" in f else None))
    total = sum(f[2] for f in files)
    print(f"{len(files)} objects, {total/1e6:.1f} MB, bucket {m['bucket']}")
    if not args.apply:
        for p, ct, b, _ in files:
            print(f"  would upload {p} ({ct}, {b/1e3:.0f} kB)")
        print("dry run only. Re-run with --apply after approval.")
        return
    url = os.environ.get("SUPABASE_URL", "").rstrip("/")
    key = os.environ.get("SUPABASE_SERVICE_ROLE_KEY", "")
    if not url or not key:
        raise SystemExit("SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY must be set in the environment")
    if url != m["project_url"]:
        raise SystemExit("SUPABASE_URL does not match the manifest's project")
    for path, ct, b, sha in files:
        data = (BUILD / path).read_bytes()
        if sha and hashlib.sha256(data).hexdigest() != sha:
            raise SystemExit(f"local file changed since manifest: {path}")
        req = urllib.request.Request(
            f"{url}/storage/v1/object/{m['bucket']}/{urllib.parse.quote(path)}", data=data, method="POST",
            headers={"Authorization": f"Bearer {key}", "apikey": key, "Content-Type": ct,
                     "Cache-Control": "public, max-age=31536000, immutable", "x-upsert": "false"})
        try:
            urllib.request.urlopen(req, timeout=300).read()
            print(f"  uploaded {path}")
        except urllib.error.HTTPError as e:
            body = e.read().decode(errors="replace")[:200]
            if e.code in (400, 409) and "exists" in body.lower():
                print(f"  exists   {path}")
            else:
                raise SystemExit(f"upload failed for {path}: HTTP {e.code}")
    verify(args)


def verify(args) -> None:
    """Fetch every public URL and compare bytes with the manifest."""
    m = json.loads(MANIFEST.read_text())
    bad = 0
    for e in m["entries"]:
        if e["action"] not in ("replace", "rehost", "new_place"):
            continue
        for f in [e["original"]] + e["variants"]:
            req = urllib.request.Request(public_url(f["path"]))
            try:
                data = urllib.request.urlopen(req, timeout=120).read()
                ok = hashlib.sha256(data).hexdigest() == f["sha256"]
            except urllib.error.HTTPError:
                ok = False
            bad += not ok
            print(f"  {'ok ' if ok else 'BAD'} {f['path']}")
    if bad:
        raise SystemExit(f"{bad} object(s) missing or different")


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    b = sub.add_parser("build"); b.add_argument("--force", action="store_true"); b.set_defaults(fn=build)
    q = sub.add_parser("sql")
    q.add_argument("--manifest", default=str(MANIFEST)); q.add_argument("--selection", default=str(SELECTION))
    q.add_argument("--out-dir", default=str(SQL_OUT.parent)); q.set_defaults(fn=sql)
    u = sub.add_parser("upload"); u.add_argument("--apply", action="store_true"); u.set_defaults(fn=upload)
    sub.add_parser("verify").set_defaults(fn=verify)
    a = ap.parse_args()
    a.fn(a)


if __name__ == "__main__":
    main()
