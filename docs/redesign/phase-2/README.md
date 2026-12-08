# Phase 2: review captures

The images in `screens/` are captured from running builds of this branch. None are mock-ups. They are review captures, not the final portfolio screenshots, which wait until every phase is done. The plans and audits are in [PLAN.md](PLAN.md) (Home, Category, Search) and [REMAINING_SCREENS.md](REMAINING_SCREENS.md) (every other screen, with a status table).

## How they were made

- **Build:** `flutter build web --release --no-web-resources-cdn -t lib/main_gallery.dart`.
  - `--no-web-resources-cdn` matters: without it the page loads CanvasKit from a CDN, and a sandbox without that host stays on the splash.
  - The developer preview renders the real screens: `?screen=<name>`, with `cat`, `locale`, `reduced=1` and `scale=1.3` as needed. The names are listed in `lib/presentation/dev/screen_preview.dart`.
  - `&user=1` signs in a **preview user** (`lib/presentation/dev/preview_session.dart`). Reads stay real. What the preview user does (saving, posting a review) stays in memory and never reaches Supabase. Adding places and uploading photos are refused. `&saved=N` bookmarks the N top-rated real places, `&admin=1` shows admin UI, and `&place=<id>` picks the place for `place` and `review`.
- **Capture:** headless Chromium (Playwright), geolocation set to Colombo Fort.
  - 430 × 932 at 3× (1290 × 2796), plus 360 × 640 at 3× (1080 × 1920) for the `-360` files.
  - Search captures type their query into the field. Scrolled captures use the mouse wheel, and the pointer is then moved off the content so no hover state shows.
- **Data:** places, ratings and reviews are read live from the production Supabase project through the app's own repositories, without signing in. Nothing was added, changed or mocked.
- **Format:** lossless WebP (pixel-exact).

## Capturing

`app/tool/capture_flow.js` drives the built preview in headless Chromium: it opens a query, then taps, types, scrolls and screenshots, as a JSON spec lists. Usage and the spec format are in the file's header.

```bash
node tool/capture_flow.js <built web dir> <out dir> <spec.json>
```

- Taps are in CSS pixels of the viewport, so read positions from a 1× capture.
- Scroll with `["scroll", dy, x]` from a column away from embedded maps.
- At 3× the headless browser drops wheel events partway down long pages, so capture scrolled states at 1×.

## Island outline

The island map's coastline (`lib/core/geo/sri_lanka_outline.dart`) is generated, not drawn by hand. The source is Natural Earth's 1:10m countries (public domain), via the `world-atlas` 2.0.2 npm package. To regenerate it, run `tool/sri_lanka_outline.py`; its docstring has the commands.

## Files

| File | Shows |
|---|---|
| `category-temples-ta` | Category in Tamil, opened on Temples: hero counts, the rail scrolled to the active pill, sort chips, feature tile, then a pair |
| `category-nature-360` | Category at 360 × 640, scrolled: pinned rail, and pair cards where the review count gives way to the distance |
| `search-results` | Search for "beach": inline filters, match count, highlighted matches |
| `search-none` | Search with no results (signed out, so no Add Place link) |
| `search-si` | Search in Sinhala |
| `map-island` | Map, island view: the tilted island with real places as upright pins, and the synced carousel |
| `map-streets` | Map, streets view: dark tiles, pins, recentre and my-location controls, OSM credit |
| `saved` | Saved for the preview user, with six real places bookmarked: filter pills with counts, grouped by category |
| `profile` | Profile for the preview user: stats, explored categories, settings, the empty "your reviews" state |
| `profile-ta-large-360` | Profile in Tamil at 360 × 640 with 1.3× text: stats switch to two by two |
| `write-rate` | Write Review, step 1: a place chosen, four stars, the rating word |
| `login`, `login-si-360` | Login in English, and in Sinhala at 360 × 740 |
| `reset-password` | Set a new password (after a recovery link) |
| `moderation-empty` | Moderation's empty queue |

## Known gaps

- **Seeded ratings are not real reviews.** Sixteen of the 21 live places still carry the sample figures from the seed (`app/lib/data/sample/sample_data.dart`). For example, Mirissa Beach shows 4.7 from 3,100 reviews, and Dambulla 4.8 from 2,900. Only 7 review rows exist. The database trigger recomputes `rating` and `review_count` only when a place's reviews change, so these figures never got reset. The UI shows what the database holds. Resetting them is a data change on production and waits for approval. Once they are reset, those places show the new "Not yet rated" state.
- **No Leaderboard or reviewed Place Details capture is committed.** Both show real people's names from live data.
- **Photo viewer:** no live review has photos, so the viewer was checked in widget tests only.
- **No Home capture is committed.** Home's lead card, its Food mood tile and the ranked list all use the Ministry of Crab photo, which is a close-up portrait of an identifiable person, not of the restaurant. Home was reviewed from local captures. Replacing that photo is a data task, separate from this phase.
- **Missing photos:** Wikimedia sometimes refuses images to the headless browser under its robot policy (HTTP 429). Affected cards show the designed fallback. We did not work around this.
- **Signed-in screens:** reviewed with the preview user above. A real demo account is still needed to review them with real activity (reviews, points, rank).
- **Translations:** the new Sinhala and Tamil strings are my own and need a native speaker's review.
