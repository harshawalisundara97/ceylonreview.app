# Ceylon Review: Premium Immersive Redesign (Plan for Approval)

> **Status:** PLAN ONLY. No application code has been changed. Implementation starts only
> after explicit approval of this document and of the decisions in §11.
> **Branch:** `2026-12-05-premium-immersive-redesign` (dated `<YYYY-MM-DD>-<task>` convention
> used by every non-dependabot branch merged to `main`).

---

## 1. What exists today (audit of the real Flutter app)

### 1.1 Architecture (keep as-is)
`app/lib/` is cleanly layered: `domain/` (models + repository interfaces) → `data/supabase/`
(production repos) + `data/sample/` (test stand-ins) → `application/` (Riverpod 3 providers)
→ `presentation/` (screens + widgets). **The redesign touches only `presentation/` and
`core/theme/`**, plus at most one small new presentation-level provider (map selection).
No repository, provider contract, Supabase table, RLS rule or auth flow changes.

### 1.2 Screen inventory

| # | Screen | File | Lines | State today |
|---|---|---|---|---|
| 1 | Splash (animated pin + lotus) | `screens/splash/splash_screen.dart` | 205 | Good motion piece, light-era palette |
| 2 | Login / Register / Forgot password | `screens/login/login_screen.dart` | 301 | Plain centered form. Not an onboarding |
| 3 | Reset password | `screens/login/reset_password_screen.dart` | 141 | Plain form |
| 4 | Home | `screens/home/home_screen.dart` | 437 | Greeting, search field, pills, trending rail, 2-column mosaic. Inline search results |
| 5 | Category browse | `screens/category/category_screen.dart` | 210 | Tinted header, pills, 2-column grid |
| 6 | Search & Filters | `screens/search/search_screen.dart` | 22 | **"Coming soon" placeholder.** Search lives inline on Home plus `filters_bottom_sheet.dart` |
| 7 | Place detail | `screens/place_detail/place_detail_screen.dart` | 402 | SliverAppBar hero, rating, description, photos, reviews. Directions = snackbar |
| 8 | Write review | `screens/write_review/write_review_screen.dart` | 226 | Single form: dropdown, stars, 3 photos, text |
| 9 | Map | `screens/map/map_screen.dart` | 160 | Light OSM tiles, Material pin icons, modal sheet |
| 10 | Saved (tab) | `screens/saved/saved_screen.dart` | 21 | **"Coming soon" placeholder**, although favorites already work (shown on Profile) |
| 11 | Profile | `screens/profile/profile_screen.dart` | 214 | Avatar, ListTiles, favorites list, reviews list |
| 12 | Leaderboard | `screens/leaderboard/leaderboard_screen.dart` | 432 | Animated podium + ranked rows |
| 13 | Add a Place | `screens/add_place/add_place_screen.dart` | 363 | Long form + map pin picker |
| 14 | Moderation (admin) | `screens/moderation/moderation_screen.dart` | 87 | Utility list |
| — | Shell | `shell/app_shell.dart` | 144 | 5 tabs (Home · Map · Review · Saved · You), blurred M3 `NavigationBar` |

Shared widgets: `place_card`, `category_pill_row`, `filters_bottom_sheet`, `review_tile`,
`rating_stars`, `star_picker`, `user_avatar`, `section_header`, `photo_viewer`, `language_picker`.

### 1.3 Data that is actually available (this caps what we may show)

| Entity | Fields we can design with |
|---|---|
| `Place` | name, category, district, lat/lng, rating, reviewCount, description, **one** `imageUrl` (Wikimedia), trending, priceLevel, opensAt/closesAt (→ `isOpenNow`), addedBy (community badge) |
| `Review` | author name/id, 1–5 rating, text, createdAt, up to 3 `photoUrls` |
| Leaderboard | points (10 per review), rank, daily rank change |
| Favorites | set of place ids per user |
| Device | location (distance + "near you"), locale, theme mode |

**Not in the backend** (shown in the Nocturne mock-ups, so **we will not show them**, to avoid
fake data): verified visits, "best season", place tags, visit type, helpful votes, photo
counts beyond review photos, saved *collections*, badges, Friends leaderboard scope.
Anything we display that is derived must be computed from real data (for example, the
rating distribution is calculated from the place's real reviews).

### 1.4 Gaps against the creative direction
- Reads as styled Material 3: default `NavigationBar`, `ListTile`, `SwitchListTile`,
  `DropdownButtonFormField`, `CircularProgressIndicator`, uniform rectangular cards.
- Photography is under-used. The strongest asset (real place photos) appears at
  thumbnail size almost everywhere except the place-detail hero.
- No depth system: one flat elevation, no parallax, no shared-element transitions,
  default `MaterialPageRoute` everywhere.
- Typography: Bricolage Grotesque + Plus Jakarta Sans are fetched at runtime by
  `google_fonts`, and the app sets no Sinhala/Tamil fallback fonts.
- Map is the stock light OSM style inside a dark app. It is the weakest screen visually.
- Two tabs/screens are placeholders (Saved, Search).
- Native splash and launcher are still Ceylon Green `#0F6E56` while the app launches dark.

### 1.5 Evaluation of the two references
| Reference | Keep | Drop |
|---|---|---|
| **Nocturne handoff** (`docs/design_handoff_ceylonreview_mobile/`) | Dark ground/surface/accent tokens, outlined-accent primary buttons, category colours used as accents (kickers, hairlines, glows, pins), screen list and flows, 3-step review idea | Gradient placeholder tiles (we have real photos), data fields the backend does not have (§1.3), "headings never above weight 500" (too timid for a cinematic hero) |
| **React UI kit** (`ui_kits/ceylon-app/`) | Category-theming concept, copy rules (`4.7`, `1.2k`, `2.3 km`), real-places rule | Light Ceylon Green look and M3 chrome. It is the older direction |

**Decision:** Nocturne is the base. On top of it we add an editorial + cinematic layer:
photography-led layouts, a serif display face, a depth/motion system, and an immersive map.

---

## 2. Design direction: "Nocturne Cinema"

One idea runs through every screen: **night-time Sri Lanka seen through a lens.** Deep
indigo ground, real photography lit like film stills, and the category colour glowing in
the scene like ambient light (a saffron glow for temples, a cyan glow for beaches).
Editorial serif headlines carry the luxury feel, and a precise sans carries the UI.

Principles:
1. **Photo first.** Every place appears with its photo at a meaningful size. No grey boxes.
2. **Depth with purpose.** 3D is used for hierarchy (what is in front matters now) and
   for spatial meaning (the map). Never as decoration.
3. **Category as light.** The active category tints glows, hairlines, kickers, pins and
   focus states through a 360 ms cross-fade. Surfaces stay neutral.
4. **Varied rhythm.** Each section uses a different composition (perspective carousel,
   portrait mood tiles, ranked editorial list, staggered mosaic) so nothing reads as a
   repeated card grid.
5. **Calm motion.** Short, physical, interruptible. Nothing loops forever on core screens.
   Everything is static under reduced motion.

---

## 3. Design system v2 (`core/theme/`)

### 3.1 Colour
| Token | Value | Notes |
|---|---|---|
| `bgDeep` | `#0E0F18` | Behind heroes, map ocean |
| `bg` | `#161826` | Screen ground (Nocturne) |
| `surface` | `#232532` | Cards, inputs, rows (Nocturne) |
| `surfaceRaised` | `#1B1D2A` | Sheets |
| `glass` | `#232532` @ 60% + blur 20 | **Only** nav bar, map overlays, hero chips (see perf §6) |
| `hairline` | `#3F424D` | 1 px edges |
| `textPrimary` | `#F2EFEA` | Warm white (was `#E9E9ED`). Contrast vs `bg` ≈ 15.8:1 |
| `textSecondary` | `#F2EFEA` @ 64% | ≥ 7:1 on `bg` |
| `textMuted` | `#F2EFEA` @ 48% | Meta only, ≥ 4.5:1 |
| `accent` | `#9184D9` | Borders, focus, progress |
| `accentBright` | `#B5ABFC` | Accent labels/icons, FAB |
| `star` | `#FFB951` | Ratings |
| Category | Food `#FFB59C` · Nature `#A7DC7F` · Beaches `#5BD6F0` · Hotels `#D5BBFF` · Temples `#FFB95E` · Shopping `#FFB0CD` | Accents and glows only |

`CeylonTokens` gains `glow` (category colour at 22% alpha), `hairlineCategory` and the
text tiers. All of them lerp, so the existing `themeAnimationDuration` cross-fade keeps
working for every new token.

### 3.2 Typography (bundled, no runtime download)
| Role | Face | Size / LH / Weight / Tracking |
|---|---|---|
| Hero | **Fraunces** (variable serif, opsz) | 40 / 1.02 / 500 / −1% |
| Display | Fraunces | 32 / 1.08 / 500 |
| Headline | Fraunces | 26 / 1.15 / 500 |
| Title | **Inter** | 18 / 1.3 / 600 |
| Body | Inter | 15 / 1.55 / 400 (accessibility floor 14) |
| Label | Inter | 14 / 1.2 / 500 |
| Kicker | Inter | 11 / 1.2 / 600 / +12%, uppercase |
| Numeric hero (ratings) | Fraunces, tabular figures | 44 / 1 / 400 |

- Inter matches the Nocturne spec. Fraunces gives the editorial and luxury tone.
- Fallbacks: **Noto Serif Sinhala / Noto Sans Sinhala / Noto Sans Tamil** through
  `fontFamilyFallback`, so si/ta locales render properly (they are not handled today).
- Font files are shipped under `assets/google_fonts/`. The existing `google_fonts` package
  loads bundled files first, so the app makes no network request for fonts and the first
  paint does not flash. **No new dependency.**

### 3.3 Space, radius, elevation, motion
- Spacing: 4 · 8 · 12 · 16 · 20 · 24 · 32 · 40 · 56. Screen gutter **20**.
- Radii: hero 28 · card 22 · tile 16 · input/button 14 · chip 999.
- Elevation (three levels): `edge` (1 px hairline) · `float` (hairline + one soft shadow
  tinted with the category colour, blur 32, y 16, 28%) · `sheet` (y −20, blur 44, black 50%).
  Never stacked shadows.
- Motion tokens: press 120 ms · micro 160 ms · entrance 240 ms (+40 ms stagger, max 6) ·
  theme 360 ms · shared-element 420 ms · map camera 700 ms. Curve
  `Cubic(0.2, 0, 0, 1)` (emphasized). Springs for drag release.
- `Motion.reduced(context)` wraps `MediaQuery.disableAnimationsOf`. Every animated
  component checks it and renders its end state.

### 3.4 New shared components (`presentation/widgets/ui/`)
| Component | Purpose |
|---|---|
| `CinematicImage` | Cached network photo, fade-in, decode sized to the layout (`cacheWidth`), scrim presets, 2 px category hairline, graceful fallback (category glow + glyph, not grey) |
| `DepthCard` | Press scale 0.97 + optional tilt (±6°, perspective 0.0012), `float` elevation |
| `PerspectiveCarousel` | `PageView` where each page rotates ±14° on Y, scales 0.86→1 and dims by distance from the centre |
| `ParallaxHero` | Image that moves at 0.45× scroll speed, stretches on overscroll, and has layered foreground slots |
| `GlassPanel` | One blurred surface with tint + hairline (used sparingly) |
| `CategoryGlow` | Animated radial ambient light in the active category colour (screen backgrounds) |
| `CategoryRail` | Replaces `CategoryPillRow` everywhere (keeps the same provider and toggle semantics) |
| `RatingBlock` | Serif numeral + stars + review count (+ optional distribution bars) |
| `KickerLabel`, `SectionTitle` | Editorial section heads with optional "See all" |
| `DepthPageRoute` | Push: incoming scales 0.94→1 with fade. Outgoing recedes to 0.96 and dims |
| `Reveal` | Staggered fade-up entrance (≈40 lines, so no `flutter_animate` dependency) |
| `ShimmerSkeleton` | Replaces spinners with layout-shaped skeletons |
| `AccentButton` / `GhostButton` | Outlined-accent primary, ghost secondary |
| `FloatingNavBar` | Floating glass pill with a raised centre Review button |

---

## 4. Screen-by-screen redesign

Real-data source given in **[brackets]**.

### 4.1 Splash → Onboarding / Login (`splash`, `login`, `reset_password`)
- **Splash:** keep the pin-drop and lotus-bloom painter, recoloured on `bgDeep`. The
  wordmark rises, then the scene cross-fades into onboarding.
- **Onboarding/Login (one screen, two states):**
  - Full-bleed **layered photo stack**: three real place photos [top-rated place per
    category, `allPlacesProvider`; reading places needs no auth under RLS] at three depths.
    Swiping the intro pages moves the layers at different speeds (parallax).
  - Headline in Fraunces: "The island, reviewed by people who actually went." Language
    segmented control EN · සිං · தமி [`localeProvider`].
  - "Get started" opens a **glass auth sheet** (sign in ⇄ create account) with the same
    validators, error handling, forgot-password dialog and auth calls [`authProvider`].
- Reset password: same glass sheet styling.

### 4.2 Home / Discover (`home_screen.dart`)
Top to bottom, each section with a different composition:
1. **Header:** kicker "SATURDAY · COLOMBO" [date + district of nearest place when location is
   known, otherwise date only], serif greeting "Where to, Nadeesha?" [auth user], avatar
   with gradient ring (opens the You tab).
2. **Cinematic featured carousel:** `PerspectiveCarousel` of trending places [`trendingPlacesProvider`].
   Cards are 300×400 with full-bleed photo, a category glow behind the card, kicker, serif
   name, rating, and "2.3 km" when location is known. Neighbouring cards sit back in 3D.
   The page indicator is a thin progress line in the category colour. Tapping a card opens
   detail through a **shared-element Hero** (the image grows into the detail hero).
3. **Search bar:** glass, opens the new Search screen with a Hero transition.
4. **"Explore by mood": category navigation as portrait tiles** (not pills): six 112×150
   tiles, each using the best-rated real photo of that category, category-tinted gradient,
   category glyph and name. Selecting one re-themes the app (existing provider) and opens
   Category Explore.
5. **"Top rated on the island" (Popular):** editorial ranked list: large serif numerals
   01–05 overlapping a 3:2 photo, name, district, rating [`allPlacesProvider` sorted by rating].
6. **"Near you":** horizontal compact cards with distance [`filteredPlacesProvider` with
   distance sort + `locationProvider`]. Without location permission this shows a single
   elegant "Turn on location" card, never fake distances.
7. **"Fresh on the island":** keeps the 2-column staggered mosaic (filtered by active
   category, existing filters), restyled with `CinematicImage` and hairlines.
- The background has a faint `CategoryGlow` that shifts colour with the active category.

### 4.3 Explore Categories (`category_screen.dart`)
- **Immersive category hero (360 px):** the category's top photo with parallax, a heavy
  gradient into `bg`, kicker "42 PLACES · 1.2K REVIEWS" [computed], serif title ("Beaches"),
  and a one-line local blurb (existing l10n strings).
- **Category rail** pinned under the hero. Switching category cross-fades the hero photo,
  glow, accents and grid (360 ms), giving a "changing scenes" effect.
- Sort chips (Rating · Nearest · Price) wired to the existing `placeFiltersProvider`, plus a
  filter button that opens the restyled sheet.
- Grid: alternating **large feature tile (full width, 16:10) + pair of tiles** rhythm instead of
  a uniform grid. Staggered `Reveal` entrance.

### 4.4 Search & Filters (new real screen replaces placeholder)
- Opened from Home's search bar (Hero transition of the bar). Auto-focused glass field.
- Before typing: "Recent searches" (kept in memory for the session, no persistence) and
  "Popular right now" chips [trending place names].
- While typing: results [`placeSearchProvider`] as 64 px thumbnail rows with the match
  highlighted, category kicker and rating.
- Filters are inline (not a sheet here): sort segmented control, price level, open now
  [`placeFiltersProvider`, all existing fields].
- Empty state: illustration glyph + "Can't find it? Add a place" (existing Add Place flow).
- Home's inline search is removed in favour of this screen. Behaviour stays the same and
  the widget tests move with it.

### 4.5 Place details (`place_detail_screen.dart`): the flagship
1. **Parallax hero, 460 px**, arriving through a shared-element transition from the card.
   Photo + bottom scrim into `bg` + category glow bleeding from below. Glass circle
   buttons: back, save (fills with category colour, small burst micro-interaction), share.
2. **Layered title card:** a `surface` panel overlapping the hero by 40 px (the depth
   layer). Kicker "BEACHES · MATARA · COMMUNITY?", serif name, and an "Open now · 07:00–22:00"
   status pill [`isOpenNow`, hours] plus price level "₨₨" [priceLevel].
3. **Rating block:** big serif `4.7` + stars + "128 reviews", next to **rating-distribution
   bars (5→1) computed from the place's real reviews**, which grow in on first view.
4. About: description with "Read more" expansion.
5. **Photo gallery:** asymmetric collage (one large + two stacked) of place photo + all
   review photos [`reviewsForPlaceProvider`]. "+N" tile opens the existing `PhotoViewer`
   (restyled, swipe-down to dismiss).
6. **Location preview:** 160 px rounded mini-map (dark tiles, non-interactive) with the
   category pin and district. "Open in map" jumps to the Map tab focused on this place.
   "Directions" opens Google/Apple Maps (**needs `url_launcher`, see §7. Today it is a
   snackbar**).
7. **Reviews:** cards with avatar (initials, colour hashed from the author id), name,
   stars, relative date, text, photo strip; the existing report flag and admin delete stay.
   "Your rating" badge (existing feature) is kept.
8. **Sticky bottom action bar** (glass): "Write a review" (accent) + save toggle. It
   appears once the hero scrolls away.

### 4.6 Write a Review (`write_review_screen.dart`): 3 calm steps
Same submit logic, validation and limits (`ReviewSubmitter`, ≥ 10 chars, ≤ 3 photos).
- **Header:** place mini-hero (photo, name) when opened from a place. From the nav tab the
  first step is "Which place?": a searchable list with thumbnails replaces the dropdown
  [`allPlacesProvider`].
- **Step 1 · Rate:** five large stars (56 px) with spring scale + amber glow on select; a
  word under it (Rough · Not great · Fine · Really good · Best on the island, new l10n
  strings in en/si/ta).
- **Step 2 · Photos:** 3-slot grid; "Camera" / "Gallery" tiles with dashed accent border;
  remove ✕; first photo marked "Cover".
- **Step 3 · Words:** focused text area with live counter and a gentle "10 characters
  minimum" hint.
- Progress: 3-segment bar in accent. Footer: Back (ghost) + Next/Post (accent). Post is
  disabled-looking until valid.
- **Success state:** animated check ring, "+10 points" [leaderboard rule] and current rank
  [`myRankProvider`, refreshed], "See your rank" → Leaderboard, "Done".

### 4.7 Interactive Map (`map_screen.dart`): the 3D moment
Two modes in one screen:
- **Island view (default, 3D diorama).** Sri Lanka drawn from **real Natural Earth geometry**
  (from the `world-atlas` npm package, the same source the Nocturne prototype used) as a
  **CustomPainter extruded "floating island":** top face lit with a soft gradient, 10 px
  stacked side walls for thickness, a soft shadow on the ocean below, the whole plane tilted
  ~38° with a `Matrix4` perspective. Real places become **standing 3D pins** (billboarded so
  they stay upright, with stem and ground shadow) in category colours, placed by real lat/lng.
  - Drag to orbit a little (yaw ±20°), pinch to zoom 1–2.2×; inertia; reduced motion → static.
  - A **snapping card carousel** at the bottom is synced with the pins: swiping a card moves
    the camera to its pin and lifts it; tapping a pin scrolls to its card.
  - Category rail on top filters pins with a fade/scale (existing provider).
- **Street view (flat).** A toggle (or zooming past 2.2×) cross-fades into `flutter_map`
  with **dark tiles**, custom teardrop markers and the same synced carousel, keeping the
  selection. Add-a-place FAB is kept.
- Why not a true 3D GL map (Mapbox/MapLibre): see §5.2.

### 4.8 Profile / You (`profile_screen.dart`)
- Header: soft category-glow backdrop, 88 px avatar with gradient ring, serif name, email.
- **Stats strip** (3 glass tiles, count-up animation): Reviews [`myReviewsProvider`],
  Points + Rank [`myRankProvider`], Saved [`myFavoriteIdsProvider`].
- "Places you've explored": category coverage chips derived from the user's real reviews
  (for example "3 Beaches · 2 Temples"). Real data instead of the mock-up's fake badges.
- Segmented tabs: **Reviews** (cards with place photo strip, stars, date) | **Saved**.
- Settings group (custom rows, no `ListTile` look): Language, Dark mode (see decision D2),
  Leaderboard, Moderation (admins), Sign out.

### 4.9 Additional screens
- **Saved tab (placeholder → real):** a grid of saved places [favorites + `allPlacesProvider`]
  grouped by category with category headers, unsave via optimistic toggle (existing
  notifier), empty state that links to Discover. No "collections" (not in backend).
- **Leaderboard:** restyle the existing animated podium as **3D pedestals** (perspective
  boxes with lit top faces, rank-1 glow in star gold), "You" card, ranked rows with deltas.
- **Add a Place:** sectioned form with progress feel, photo drop tile, dark map pin picker.
  Same validation and controller.
- **Moderation:** restyle only (utility screen).
- **Native splash + launcher:** regenerate with `bg #161826` (currently green).

---

## 5. 3D and motion: approach and feasibility

### 5.1 Techniques (all core Flutter, GPU-friendly)
| Effect | How | Cost |
|---|---|---|
| Perspective carousel | `Transform` with `Matrix4..setEntry(3,2,0.0012)..rotateY()` driven by `PageController.page` | Negligible (one transform per visible page) |
| Parallax hero | `Flow` / custom `SingleChildLayoutDelegate` reading scroll offset; translate only, no relayout | Negligible |
| Tilt on press | Pointer position → rotateX/Y (±6°), spring back | Only during interaction |
| Shared-element photo | `Hero` + custom `flightShuttleBuilder` morphing radius 22 → 0 | One frame cost during flight |
| Depth page transitions | Custom `PageRouteBuilder` (scale + fade, `FadeTransition` not `Opacity`) | Low |
| 3D island map | Pre-projected `Path` cached once; extrusion = N translated fills of the same path in a `RepaintBoundary`; camera = one `Matrix4` | One cached picture; repaints only on camera change |
| Billboard pins | Project lat/lng through the same matrix (`MatrixUtils.transformPoint`), draw upright in an overlay | O(places), tiny |
| 3D podium | Two skewed quads per pedestal (CustomPaint) | Static |
| Category transitions | Existing `ThemeData` lerp + `CategoryGlow` `TweenAnimationBuilder<Color>` + `AnimatedSwitcher` on hero photos | Low |

### 5.2 Considered and rejected
- **Mapbox / MapLibre GL (true 3D terrain):** heavy native SDKs, API keys and billing,
  extra iOS/Android setup, no parity in tests, noticeable start-up/memory cost on mid-range
  Android. The diorama gives the "3D island" feeling at a fraction of the cost, and the
  flat street map remains for real navigation. (Could be a later upgrade.)
- **Rive / Lottie / three.js / `flutter_gl` / Unity:** add runtime and asset weight, and
  need a motion designer's files we don't have.
- **Gyroscope parallax (`sensors_plus`):** battery cost and a new dependency for a
  marginal effect.
- **Blur on scrolling content:** `BackdropFilter` inside lists is the #1 cause of jank on
  mid-range Android, so it is used only on fixed overlays (nav bar, map controls, hero buttons).

### 5.3 Performance budget and safeguards
- Target: 60 fps (16 ms) on a mid-range Android (for example a Galaxy A2x) in `--profile`, with
  Impeller.
- Images: decode at display size (`cacheWidth` = logical width × DPR), disk cache, ≤ 1 hero
  decode at full width at a time.
- At most one active `BackdropFilter` per screen region, `RepaintBoundary` around carousels,
  map and animated heroes; no `Opacity` / `ClipPath` animations (they force `saveLayer`).
- No infinite animations on core screens (only the splash sequence and a one-time onboarding
  intro).
- **Reduced motion** (`MediaQuery.disableAnimations`): carousels become flat, parallax is off,
  tilt is off, map camera moves instantly, the hero flight becomes a fade.
- Accessibility: contrast ≥ 4.5:1 for all text, tap targets ≥ 44 px, `Semantics` labels on
  icon buttons, pins and carousels, layouts verified at text scale 1.3 and on 360×640 up to
  430×932.

---

## 6. Responsiveness
Compositions are driven by `LayoutBuilder` breakpoints on width: compact < 380 (carousel card
0.78 width, 2 mood tiles visible), regular 380–430, large > 430 (tablet-ish: 3-column mosaic,
wider carousel). Hero heights scale with screen height (clamped). Tested on 360×640, 390×844,
430×932 and a 600-wide tablet portrait.

---

## 7. Dependencies

| Package | Status | Why |
|---|---|---|
| `cached_network_image` | **Proposed** | Disk cache + fade-in for Supabase/Wikimedia photos. Big perceived-speed win for a photo-led UI, fewer network bytes |
| `url_launcher` | **Proposed, needs your OK** (D4) | Real "Directions" (Google/Apple Maps). Today it is a snackbar |
| Fonts | No new package | Bundled files through existing `google_fonts` |
| Animations, 3D, map diorama | No new package | Core Flutter + existing `flutter_map` |
| Island geometry | Dev-time data only | Simplified Natural Earth Sri Lanka polygon committed as a small Dart const (public domain) |

Map tiles for street view: see decision D3.

---

## 8. Tests and CI (per `CLAUDE.md` §3)
- The 69 existing tests stay green. Widget tests that find widgets by text/icon move with the
  redesign (same behaviour, new structure). Keys used by tests are preserved.
- New tests: `Reveal`/carousel/tilt render end-states under reduced motion; rating
  distribution maths; Saved screen (real favorites, unsave); Search screen (query → results,
  empty → Add Place); review step guards (cannot advance without rating, ≥ 10 chars to post,
  success shows points); map projection maths (lat/lng → island coordinates, pin ↔ card sync);
  shell navigation.
- `flutter analyze` + `flutter test` run locally (Flutter SDK must be installed in this
  container first) and on CI.
- Note: `CLAUDE.md` refers to `.github/workflows/flutter-ci.yml`, but the workflow file is
  `.github/workflows/ci.yml` (same job). Worth fixing the doc.

---

## 9. Portfolio screenshots (from the real running app)

**Method:** build the actual app for web (`flutter build web --release`, CanvasKit
renderer, so the same widget tree, fonts and real Supabase data as mobile). Then drive it with
the pre-installed Playwright Chromium at a fixed phone viewport **430×932 @3× → 1290×2796 px**
(App Store 6.7" size) and capture each screen after images settle. Location is set to Colombo
in the browser so "Near you" and distances are real computations.

- Set: Onboarding/Login · Home · Explore (Beaches) · Search · Place detail (top + scrolled) ·
  Map (island view + selected pin) · Write review (step 1 + success) · Profile · Saved ·
  Leaderboard.
- Output: `screenshots/redesign/raw/*.png` (untouched app pixels), plus an optional
  `framed/` set (device frame + backdrop + caption) for the website and social. Framing only
  surrounds the real capture and never edits the UI.
- Same viewport, same status-bar time, same demo account, same category theme rules for all
  screenshots → consistent set.
- Also recommended: a short capture on a real Android device (`flutter run --profile`) to
  confirm smoothness. That needs your phone/computer; this container has no emulator.

**Blockers to resolve before screenshots (D5, D6):**
1. This container's network currently **blocks** the Supabase project host, `upload.wikimedia.org`
   and the map tile host, so the app cannot load real data or photos here. They need to be
   allowed in the environment settings (I'll propose the exact hosts when we get there).
2. Signed-in screens need a **real demo account** with a few real reviews and saved places
   (for example a "portfolio" persona). Credentials must not be pasted in chat.

---

## 10. Delivery phases

| Phase | Scope | Exit criteria |
|---|---|---|
| 0 | Install Flutter SDK here, baseline `analyze` + `test` green | Baseline report |
| 1 | Design system v2: tokens, bundled fonts + Sinhala/Tamil fallbacks, motion utils, shared components (§3.4), floating nav, page route | Component tests + a hidden-in-release component gallery screen for review |
| 2 | Home + Category Explore + Search (new) | Tests updated/added, green |
| 3 | Place details | ″ |
| 4 | Write review (3 steps + success) | ″ |
| 5 | Map (island diorama + street view + synced carousel) | ″ + projection tests |
| 6 | Profile, Saved (new), Leaderboard, Login/Onboarding, Reset, Add Place, Moderation, native splash/icon | ″ |
| 7 | QA: reduced motion, text scale, small/large screens, contrast, perf review; screenshots | Screenshot set delivered |

After each phase I send in-progress screenshots so you can steer early.

---

## 11. Decisions needed before implementation

| # | Question | Recommendation |
|---|---|---|
| D1 | Typography: **Fraunces (serif display) + Inter**, or keep the brand's Bricolage Grotesque for display? | Fraunces + Inter (premium editorial) |
| D2 | Light mode: keep the toggle (light gets the new components with light tokens, not portfolio-polished) or make the app **dark-only**? | Dark-only for this release; less to maintain, and one coherent look |
| D3 | Street-view map tiles: (a) OSM tiles darkened with a colour matrix (free, no key, already used); (b) CARTO Dark Matter (best look; free tier has commercial limits); (c) MapTiler/Stadia dark (needs API key + account) | (a) now, (c) for production scale |
| D4 | Add `url_launcher` for real Directions? | Yes |
| D5 | Screenshot data: allow the Supabase, Wikimedia and tile hosts in this environment's network so the web build loads real data here? | Yes |
| D6 | Demo account: you create one (and add a few real reviews/saves). How do I sign in? (a) you add its email/password as environment variables in the environment settings; (b) you capture the signed-in screenshots on your device with the build I prepare | (a) |
| D7 | Branching: one branch with all phases → one large PR, or **one branch + PR per phase** (dated names) as `CLAUDE.md` and the Nocturne `IMPLEMENTATION.md` suggest? | One PR per phase |
| D8 | Some Wikimedia photos are low-resolution or poorly lit. For a cinematic hero, may I suggest better freely-licensed photos for specific places (a data update in Supabase, done separately and only with your OK)? | Yes, as a separate content task |
