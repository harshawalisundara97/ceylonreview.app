# Phase 2 — Discover (Home, Category, Search): review captures

The images in `screens/` are captured from running builds of this branch. None are mock-ups. They are review captures, not the final portfolio screenshots, which wait until every phase is done. The plan and audit are in [PLAN.md](PLAN.md).

## How they were made

- **Build:** `flutter build web --release --no-web-resources-cdn -t lib/main_gallery.dart`.
  - The developer preview renders the real screens as a guest: `?screen=home|category|search`, with `cat`, `locale` and `reduced=1` as needed.
- **Capture:** headless Chromium (Playwright), geolocation set to Colombo Fort.
  - 430 × 932 at 3× (1290 × 2796), plus 360 × 640 at 3× (1080 × 1920) for the `-360` files.
  - Search captures type their query into the field. Scrolled captures use the mouse wheel, and the pointer is then moved off the content so no hover state shows.
- **Data:** places, ratings and reviews are read live from the production Supabase project through the app's own repositories, without signing in. Nothing was added, changed or mocked.
- **Format:** lossless WebP (pixel-exact).

## Files

| File | Shows |
|---|---|
| `category-temples-ta` | Category in Tamil, opened on Temples: hero counts, the rail scrolled to the active pill, sort chips, feature tile, then a pair |
| `category-nature-360` | Category at 360 × 640, scrolled: pinned rail, and pair cards where the review count gives way to the distance |
| `search-results` | Search for "beach": inline filters, match count, highlighted matches |
| `search-none` | Search with no results (signed out, so no Add Place link) |
| `search-si` | Search in Sinhala |

## Known gaps

- **No Home capture is committed.** Home's lead card, its Food mood tile and the ranked list all use the Ministry of Crab photo, which is a close-up portrait of an identifiable person, not of the restaurant. Home was reviewed from local captures. Replacing that photo is a data task, separate from this phase.
- **Missing photos:** Wikimedia sometimes refuses images to the headless browser under its robot policy (HTTP 429). Affected cards show the designed fallback. We did not work around this.
- **Signed-in screens:** these need the demo account, which has not been provided yet.
- **Translations:** the new Sinhala and Tamil strings are my own and need a native speaker's review.
