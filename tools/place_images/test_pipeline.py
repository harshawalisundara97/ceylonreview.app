"""Offline tests for the place photo pipeline (no network, no credentials).

    python3 -m unittest discover -s tools/place_images -p 'test_*.py'
"""
import io
import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
sys.path.insert(0, str(HERE))
import pipeline  # noqa: E402

SELECTION = json.loads((HERE / "selection.json").read_text())
PLACEHOLDER_VENUES = {"beach-wadiya", "ministry-of-crab", "nuga-gama", "tri-hotel", "odel"}


class LicenceRules(unittest.TestCase):
    def test_accepts_free_licences(self):
        for lic in ["CC0", "Public domain", "CC BY 2.0", "CC BY 3.0", "CC BY-SA 4.0", "CC BY-SA 2.5", "FAL"]:
            self.assertRegex(lic, pipeline.ALLOWED_LICENCES, lic)

    def test_rejects_non_commercial_no_derivatives_and_unknown(self):
        for lic in ["CC BY-NC 4.0", "CC BY-NC-SA 4.0", "CC BY-ND 4.0", "Fair use", "All rights reserved", "",
                    "CC BY-SA 4.0 or worse", "GFDL"]:
            self.assertNotRegex(lic, pipeline.ALLOWED_LICENCES, lic)


class WikimediaEtiquette(unittest.TestCase):
    def test_requires_contact_for_user_agent(self):
        with mock.patch.dict(os.environ, {"WIKIMEDIA_CONTACT": ""}):
            with self.assertRaises(SystemExit):
                pipeline._ua()

    def test_user_agent_names_the_tool_and_contact(self):
        with mock.patch.dict(os.environ, {"WIKIMEDIA_CONTACT": "https://example.invalid/contact"}):
            ua = pipeline._ua()
        self.assertTrue(ua.startswith("CeylonReviewPhotoPipeline/1.0 (https://example.invalid/contact)"))

    def test_refuses_hosts_outside_wikimedia(self):
        for url in ["https://images.example.com/a.jpg", "https://thumb.wikimedia.org/x.jpg", "http://localhost/x"]:
            with self.assertRaises(ValueError):
                pipeline._get(url)


class SelectionFile(unittest.TestCase):
    def test_every_audited_place_is_covered_once(self):
        ids = [s["place_id"] for s in SELECTION]
        self.assertEqual(len(ids), len(set(ids)))
        self.assertEqual(len([s for s in SELECTION if s["action"] != "new_place"]), 21)

    def test_only_the_five_venues_get_placeholders(self):
        self.assertEqual({s["place_id"] for s in SELECTION if s["action"] == "placeholder"}, PLACEHOLDER_VENUES)

    def test_image_entries_are_complete(self):
        for s in SELECTION:
            if s["action"] in ("replace", "rehost", "new_place"):
                self.assertTrue(s["file"].startswith("File:"), s["place_id"])
                self.assertGreater(len(s["alt_text"]), 20, s["place_id"])
                self.assertTrue(0 <= s["focal_x"] <= 1 and 0 <= s["focal_y"] <= 1, s["place_id"])
            if s["action"] != "new_place":
                self.assertTrue(s["expected_current_image_url"].startswith("https://"), s["place_id"])

    def test_community_content_is_preserved(self):
        by_id = {s["place_id"]: s for s in SELECTION}
        self.assertEqual(by_id["a00992e2-a8b3-4975-95ba-82e3389993fb"]["action"], "keep_user_content")
        self.assertTrue(by_id["25c66d97-f897-4a42-9f2e-4e2b679948ec"]["preserve_user_content"])


class GeneratedSql(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.TemporaryDirectory()
        d = Path(cls.tmp.name)
        subprocess.run([sys.executable, str(REPO / "supabase/tests/make_fixtures.py"), str(d)], check=True)
        subprocess.run([sys.executable, str(HERE / "pipeline.py"), "sql", "--manifest", str(d / "test_manifest.json"),
                        "--out-dir", str(d)], check=True, capture_output=True)
        cls.data = (d / pipeline.SQL_OUT.name).read_text()
        cls.new = (d / pipeline.NEW_PLACES_SQL_OUT.name).read_text()

    @classmethod
    def tearDownClass(cls):
        cls.tmp.cleanup()

    def test_is_one_transaction(self):
        for text in (self.data, self.new):
            self.assertIn("\nbegin;\n", text)
            self.assertTrue(text.rstrip().endswith("commit;"))

    def test_every_update_is_guarded_on_the_audited_url(self):
        updates = [b for b in self.data.split(";") if "update public.places" in b]
        self.assertEqual(len(updates), 20)  # 15 photos + 5 placeholders
        for u in updates:
            self.assertRegex(u, r"where id = '[^']+' and image_url = 'https://")

    def test_never_deletes_and_never_touches_other_tables(self):
        lowered = (self.data + self.new).lower()
        self.assertNotIn("delete from", lowered)
        self.assertNotIn("storage.objects", lowered)
        for table in ("reviews", "favorites", "profiles"):
            self.assertNotIn(f"public.{table}", lowered)

    def test_quotes_are_escaped(self):
        self.assertIn("Test O''Author", self.data)

    def test_new_destinations_are_a_separate_change(self):
        self.assertNotIn("'sigiriya'", self.data)
        self.assertNotIn("'nine-arch-bridge'", self.data)
        self.assertIn("'sigiriya'", self.new)
        self.assertIn("'nine-arch-bridge'", self.new)

    def test_no_credentials_in_sql(self):
        for text in (self.data, self.new):
            self.assertNotIn("service_role", text)
            self.assertNotRegex(text, r"eyJ[A-Za-z0-9_-]{10,}")  # JWT-shaped keys


class Upload(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        d = Path(self.tmp.name)
        subprocess.run([sys.executable, str(REPO / "supabase/tests/make_fixtures.py"), str(d)], check=True)
        self.patch = mock.patch.object(pipeline, "MANIFEST", d / "test_manifest.json")
        self.patch.start()

    def tearDown(self):
        self.patch.stop()
        self.tmp.cleanup()

    def run_upload(self, apply, env):
        out = io.StringIO()
        with mock.patch.dict(os.environ, env, clear=False), mock.patch("sys.stdout", out), \
             mock.patch("urllib.request.urlopen") as urlopen:
            try:
                pipeline.upload(type("A", (), {"apply": apply})())
            except SystemExit as e:
                return str(e), out.getvalue(), urlopen
        return None, out.getvalue(), urlopen

    def test_dry_run_lists_objects_and_sends_nothing(self):
        err, out, urlopen = self.run_upload(False, {})
        self.assertIsNone(err)
        self.assertIn("85 objects", out)  # 17 photos x (original + 4 variants)
        self.assertIn("dry run only", out)
        urlopen.assert_not_called()

    def test_apply_needs_credentials_from_the_environment(self):
        err, _, urlopen = self.run_upload(True, {"SUPABASE_URL": "", "SUPABASE_SERVICE_ROLE_KEY": ""})
        self.assertIn("must be set", err)
        urlopen.assert_not_called()

    def test_apply_refuses_another_project(self):
        secret = "not-a-real-key-123"
        err, out, urlopen = self.run_upload(True, {"SUPABASE_URL": "https://other.supabase.co",
                                                   "SUPABASE_SERVICE_ROLE_KEY": secret})
        self.assertIn("does not match", err)
        self.assertNotIn(secret, err + out)
        urlopen.assert_not_called()


class Variants(unittest.TestCase):
    def test_exif_orientation_and_srgb(self):
        from PIL import Image
        im = Image.new("RGB", (40, 20), "red")
        exif = Image.Exif()
        exif[0x0112] = 6  # rotate 90 degrees on display
        buf = io.BytesIO()
        im.save(buf, "JPEG", exif=exif)
        out = pipeline._to_srgb(Image.open(io.BytesIO(buf.getvalue())))
        self.assertEqual(out.size, (20, 40))
        self.assertEqual(out.mode, "RGB")


if __name__ == "__main__":
    unittest.main()
