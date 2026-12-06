# Ceylon Review: portfolio screenshot pack

These are screenshots of the running Ceylon Review app (Flutter web build in headless Chromium, real
Supabase data, read-only) and portfolio presentations made from them. Nothing here is a drawn mockup
of a screen. The device frames are generic (no brand logos), and each screenshot sits inside its frame
unaltered apart from scaling and the screen's rounded corners.

## What build is shown

- **Design:** "Nocturne Cinema" **Phase 1**, the design system: dark theme, typography, place cards,
  category pills, section headers, avatars and the floating nav bar. Source: PR #50
  (`2026-12-05-redesign-p1-design-system` at `d0cb5b4`), **not merged yet**.
- **Screen layouts are pre-Phase-2.** Phase 2 (the per-screen redesign) has not started. Each screen
  here is its current layout in Phase 1 styling, not a final redesigned screen.
- **Photo work:** the unmerged photo branch (`2026-12-06-place-photo-implementation` at `3a4e2cc`) is
  merged into the capture build for its designed "Photo coming soon" placeholder and the
  "Photo credits" profile entry. Neither branch is merged into `main`, and nothing was deployed.

## Display rules (all honest; none invents data)

1. **Misleading photos are replaced by the designed placeholder.** Per the approved photo plan, these
   places show "Photo coming soon" instead of their current, wrong image: Beach Wadiya, Ministry of
   Crab, Nuga Gama, Tri Hotel, ODEL and Heritance Kandalama.
2. **Ratings and review counts come from real reviews only.** The seeded `rating` / `review_count`
   values stored on places are not shown, because no review rows support them. So most places show
   `0.0 · 0 reviews`, and Ministry of Crab shows `5.0 · 1 review` (one real review).
3. **The signed-in screens use a read-only stand-in for the owner's session.** They show the owner's
   display name and real public reviews. The email address is not shown. Favourites are private, so
   the empty state is shown. Admin tools are hidden. No sign-in happened, and nothing was written.

## Device and format

- Screenshots: **1290 × 2796 PNG** (a 430 × 932 pt viewport at 3×, the size of an iPhone Pro Max),
  with phone safe areas (59 pt top, 34 pt bottom), so layouts sit as they would on a device.
- Presentations: JPEG (quality 90). Single-device images are 2000 × 2600. Compositions are 3000 to
  5200 px wide.
- No browser chrome or debug UI is visible. There is no status-bar clock or battery icon either:
  those are not drawn, so none is faked.

## Map attribution

Map tiles © OpenStreetMap contributors (ODbL). The app does not show an attribution on the map yet
(see "Issues found"), so every presentation of the map carries the line
"Map data © OpenStreetMap contributors". Keep that line wherever the map screenshot is published.

## Files

### `original-screenshots/` (30 PNGs: 10 screens in 3 languages)

The same ten files are in each of `en/` (English), `si/` (Sinhala) and `ta/` (Tamil):

| File | Screen |
|---|---|
| `01-home.png` | Home / Discover |
| `02-explore-categories-beaches.png` | Explore Categories (Beaches) |
| `03-place-ministry-of-crab.png` | Place Details: Ministry of Crab |
| `04-place-mirissa-beach.png` | Place Details: Mirissa Beach |
| `06-map.png` | Interactive Sri Lanka Map |
| `07-write-review.png` | Write a Review (Ministry of Crab preselected; nothing submitted) |
| `08-search-beach.png` | Search (inline search on Home, query "beach") |
| `09-profile.png` | User Profile |
| `10a-login.png` | Login: Sign In |
| `10b-register.png` | Login: Create Account |

Number 05 is not used, because the Sigiriya screen could not be captured (see below).

### `iphone-presentations/` (English)

| File | Screen |
|---|---|
| `iphone-01-home.jpg` | Home / Discover |
| `iphone-02-explore-categories-beaches.jpg` | Explore Categories (Beaches) |
| `iphone-03-place-ministry-of-crab.jpg` | Place Details: Ministry of Crab |
| `iphone-04-place-mirissa-beach.jpg` | Place Details: Mirissa Beach |
| `iphone-06-map.jpg` | Interactive Sri Lanka Map |
| `iphone-07-write-review.jpg` | Write a Review |
| `iphone-08-search-beach.jpg` | Search (on Home) |
| `iphone-09-profile.jpg` | User Profile |
| `iphone-10a-login.jpg` | Sign In |
| `iphone-10b-register.jpg` | Create Account |

### `android-presentations/` (English)

The same ten screens as above, named `android-<same key>.jpg` (for example
`android-01-home.jpg`, `android-06-map.jpg` and `android-10b-register.jpg`).

### `showcase-compositions/`

| File | Contents |
|---|---|
| `01-hero-iphone.jpg` | Hero: Home, Ministry of Crab and Mirissa Beach on iPhone, with a title |
| `02-core-flow-iphone.jpg` | Core flow: Discover, Explore categories, Place details, Write a review |
| `03-trilingual-home.jpg` | Home in English, Sinhala and Tamil |
| `04-trilingual-place-details.jpg` | Ministry of Crab details in English, Sinhala and Tamil |
| `05-cross-platform.jpg` | iPhone (Home) and Android (Map) side by side |
| `06-all-screens-overview.jpg` | All ten captured screens |
| `07-sign-in-and-register.jpg` | Sign in (iPhone) and Create account (Android) |
| `08-android-search-detail-profile.jpg` | Android: Search, Mirissa Beach details, Profile |

### `capture/` (to reproduce the pack)

| File | Purpose |
|---|---|
| `main_screenshots.dart` | Flutter entry point for the capture build: the three display rules above, read-only |
| `cap.js` | Playwright capture script (430 × 932 at 3×) |
| `render.py` | Builds the presentations and compositions (Pillow, with the app's own fonts) |
| `screens.json` | Screen keys and names |

To reproduce:

1. On a checkout of PR #50 with the photo branch merged in, copy `main_screenshots.dart` to `app/lib/`.
2. Build and serve it:
   `flutter build web --release --no-web-resources-cdn -t lib/main_screenshots.dart -o <dir>`, then
   serve `<dir>` on `127.0.0.1:8765`. `--no-web-resources-cdn` matters when the CanvasKit CDN is
   unreachable.
3. Capture one screen per argument, for example
   `node cap.js out/en - "01-home=screen=home&locale=en"`. Screens 08 and 10b add an action:
   `;search:beach` and `;tap:215,678`.
4. Build the presentations: `python3 render.py out docs/portfolio/ceylon-review all`. The script
   reads the fonts from `app/assets/fonts`, which PR #50 provides.

`cap.js` never sends a request to Wikimedia. Photos load only from an optional local cache of copies
the browser had already downloaded, so any photo not in the cache shows the app's fallback.

## Screens not available, or shown differently

- **Place Details: Sigiriya** is **not available**. Sigiriya is not in the app's data yet: adding it
  (and Nine Arch Bridge) is part of the unapproved photo/data branch, and its photo is not built. No
  substitute or mock screen was made.
- **Search:** the dedicated Search screen is still a "Coming soon" placeholder. The working search is
  the field on Home, so that is what is shown (`08-search-beach`).
- **Photos that fall back to a category tile:**
  - Ella Rock Lookout: its image file is missing from storage.
  - Ravana Falls: Wikimedia refused automated requests during capture. Its request was not retried
    and the bot policy was not worked around.
- **Expected request failures during capture**, which don't affect the screens shown:
  - `place_images` returns 404, because the photo branch's table is not in production.
  - Ella Rock Lookout's image returns 400.
  - Wikimedia requests are blocked on purpose.
- **Place names and descriptions** stay in English in the Sinhala and Tamil captures, because the
  place data is not translated (only the UI is).

## Issues found during capture (reported, not fixed)

1. On the place-details hero, the back, save and share buttons ignore the top safe area, so on a
   notched phone they sit under the status bar.
2. "1 reviews": the count is not pluralised.
3. Compact and grid card meta rows truncate (for example "0 re…" and "Mat…").
4. "Write a Review" wraps onto two lines in Sinhala and Tamil.
5. Tamil "Already have an account? Sign in" wraps onto two left-aligned lines.
6. The Tamil nav label for "Saved" is squeezed to a small size.
7. The map uses light OpenStreetMap tiles (not dark-styled) and shows no OSM attribution, which the
   OSM licence requires. On the map screen, a round button peeks out from behind the nav bar at the
   bottom right.
8. Release web builds hide Flutter's overflow stripes, so overflow was checked by eye on all
   30 captures. PR #50's overflow test matrix also covers this.

## Merge note for whichever of PR #50 and the photo branch merges second

- `place_card.dart` conflicts: keep PR #50's version.
- In `place_photo.dart`, `AppColors.seedOf(...)` must become `AppColors.categoryColor(...)`.
