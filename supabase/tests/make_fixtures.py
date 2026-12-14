#!/usr/bin/env python3
"""Fixtures for the migration tests, derived from tools/place_images/selection.json.

* seed_places.sql — one row per audited place with the image_url the
  migration expects to find (all other columns are dummies).
* test_manifest.json — a manifest shaped like the pipeline's real output, with
  deterministic fake checksums/sizes, so the SQL generator can be tested
  without downloading anything.
"""
import hashlib
import json
import sys
from pathlib import Path

repo = Path(__file__).resolve().parents[2]
out = Path(sys.argv[1])
sel = json.loads((repo / "tools/place_images/selection.json").read_text())

q = lambda s: "'" + str(s).replace("'", "''") + "'"
rows = []
for s in sel:
    if s["action"] == "new_place":
        continue
    added_by = "'00000000-0000-0000-0000-00000000000b'" if s.get("preserve_user_content") or s["action"] == "keep_user_content" else "null"
    rows.append(f"({q(s['place_id'])}, {q(s['place_id'])}, 'nature', 'Colombo', 7.0, 80.0, 'test', "
                f"{q(s['expected_current_image_url'])}, {added_by})")
(out / "seed_places.sql").write_text(
    "insert into public.places (id, name, category, district, latitude, longitude, description, image_url, added_by) values\n"
    + ",\n".join(rows) + ";\n")

entries = []
for s in sel:
    if s["action"] not in ("replace", "rehost", "new_place"):
        entries.append({"place_id": s["place_id"], "action": s["action"]})
        continue
    sha1 = hashlib.sha1(s["file"].encode()).hexdigest()
    prefix = f"places/{s['place_id']}/{sha1[:10]}"
    W, H = 4000, 3000
    entries.append({
        "place_id": s["place_id"], "action": s["action"], "role": "hero", "commons_title": s["file"],
        "source_url": "https://commons.wikimedia.org/wiki/" + s["file"].replace(" ", "_"),
        "original": {"path": f"{prefix}/original.jpg", "content_type": "image/jpeg", "bytes": 1, "sha1": sha1,
                     "sha256": "0" * 64, "width": W, "height": H},
        "variants": [{"width": w, "height": H * w // W, "path": f"{prefix}/w{w}.webp", "bytes": 1,
                      "sha256": "0" * 64, "content_type": "image/webp"} for w in (720, 1280, 1920, 2560)],
        "focal_x": s["focal_x"], "focal_y": s["focal_y"], "alt_text": s["alt_text"],
        "author": "Test O'Author", "licence": "CC BY-SA 4.0",
        "licence_url": "https://creativecommons.org/licenses/by-sa/4.0",
        "attribution_text": f"“{s['file'][5:]}” by Test O'Author, CC BY-SA 4.0, via Wikimedia Commons",
        "expected_current_image_url": s.get("expected_current_image_url"),
    })
(out / "test_manifest.json").write_text(json.dumps({
    "bucket": "place-images", "project_url": "https://jrepeqykdgsckrlvujnt.supabase.co",
    "compat_width": 1280, "entries": entries}, indent=1))
