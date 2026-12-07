# Phase 2: Home, Category Explore and Search — audit and plan

Phase 2 of the approved redesign plan
(`docs/superpowers/specs/2026-12-05-premium-immersive-redesign-design.md`, §4.2–4.4 and §10).
It builds on the Phase 1 design system (PR #50), so this branch starts from
`2026-12-05-redesign-p1-design-system`, not `main`.

## 1. Audit (Phase 1 branch, live data, 430 × 932)

Captured from the real screens through the developer preview
(`lib/main_gallery.dart?screen=home|category|search`), signed out, live Supabase data.

### Home (`screens/home/home_screen.dart`)
- One `ListView`: greeting, inline `TextField`, `CategoryPillRow`, a 220 px `PlaceCard` rail
  ("Trending This Week") and a two-column mosaic. Reads as the old Material layout in new
  colours; none of the Phase 1 components (carousel, cinematic cards, glow, reveal, skeletons)
  are used.
- Same rhythm all the way down: rail, then grid. No editorial sections.
- Search is inline: typing replaces the whole feed with results. No recent or popular
  searches, and filters live in a separate sheet.
- Loading states are `CircularProgressIndicator`s.
- Mosaic tiles use `Image.network` directly (no cache, no decode sizing) with a grey icon
  fallback, which breaks the "no grey boxes" rule.
- Distances are shown to one decimal at any range ("218.0 km").
- Untested: the inline search path (results, empty state, Add Place link).

### Category (`screens/category/category_screen.dart`)
- Tinted header with no photography. The category's strongest asset (its photos) only
  appears in small cards.
- Uniform two-column `PlaceCard` grid. With 3–4 places per category (live data) the
  screen is half empty.
- Sort is hidden in the filter sheet. `PlaceSort.label` is hard-coded English, so the sort
  chips are not localized in si/ta.
- Back and filter buttons are not offset by the top safe-area inset (same bug class as the
  place-details hero fixed on `fix/map-attribution-hero-safe-area`).

### Search (`screens/search/search_screen.dart`)
- "Coming soon" placeholder; not reachable from the app.

### Data that caps the design (live, 2026-12-06)
- 21 places: 3–4 per category, 7 trending, longest name 32 characters.
- `Place` has no creation date, so a "Fresh / newest" section would be invented. The mosaic
  keeps its honest title ("Places You'll Love").
- Some Wikimedia photos return HTTP 429 to headless browsers (robot policy). Not worked
  around; affected images show the designed fallback in captures.

## 2. Plan

The redesign changes only `presentation/` and the l10n files, plus one pure helper
extracted from an existing provider (no behaviour change). No repository, Supabase, auth or
provider contract changes.

### 2.1 Home / Discover
1. **Header:** kicker "SUNDAY · COLOMBO" (weekday + district of the nearest place when
   location is known, otherwise "· Sri Lanka" as today), serif greeting (existing strings),
   avatar when signed in. On `CategoryGlow`.
2. **Search bar:** a solid glass bar (no blur inside scrolling content) that opens the new
   Search screen through a `Hero`. The filter icon still opens the filter sheet.
   *Deviation from the spec's order:* the bar sits under the greeting, above the carousel, as
   in the Nocturne handoff, because search is the primary task.
3. **Featured carousel:** `PerspectiveCarousel` of `CinematicPlaceCard`s (trending places),
   category-coloured progress line, distance when known. Card height follows screen width.
4. **Explore by mood:** six portrait tiles (112 × 150), each with the best-rated real photo of
   its category, category gradient, glyph and name. Tap → select that category (re-themes the
   app) and open Category Explore.
5. **Top rated on the island:** ranked list 01–05 (rating, then review count), large serif
   numeral overlapping a 3:2 photo.
6. **Near you:** with location, compact cards sorted by real distance; without it, one
   "Turn on location" card (never fake distances); skeletons while locating.
7. **Places You'll Love:** the existing two-column mosaic (active category + filters),
   rebuilt on `CinematicImage` + `Reveal`. When a category is active, the header shows a chip
   to return to All (this replaces the pill row's "tap again to clear").
- Skeletons replace spinners. Distances: one decimal under 10 km, whole km above.
- The shared-element photo flight into Place detail is **moved to Phase 3**, because it needs
  the detail screen's hero to carry the matching tag.

### 2.2 Category Explore
- **Immersive hero** (≈ 42 % of screen height, 300–380 px): the category's top-rated photo
  with parallax, hero scrim into the ground, kicker "4 PLACES · 8.7K REVIEWS" (computed from
  the list), serif title, blurb. Photo and glow cross-fade when the category changes.
- **Fixed glass back/filter buttons**, offset by the top safe-area inset (fixed overlay, so
  the blur stays off scrolling content).
- **Pinned category rail** (`CategoryPillRow`) under the hero.
- **Sort chips** Rating · Nearest · Price (price only where prices exist), wired to
  `placeFiltersProvider`; Nearest asks for location like the sheet does.
- **Grid rhythm:** full-width 16:10 feature tile, then a pair of `PlaceCard`s, repeated, with
  a staggered `Reveal`.
- **Empty state** when filters exclude everything: message + Reset filters.

### 2.3 Search (new screen)
- Back button + `Hero` glass field, auto-focused, clear button. Queries are debounced 250 ms.
- **Before typing:** "Recent searches" (in memory for the session, no persistence, with
  Clear) and "Popular right now" chips (trending place names).
- **Results:** "N matches", 64 px thumbnail rows, match highlighted in the name, category ·
  district kicker, rating.
- **Inline filters:** sort (Rating · Nearest · Price), price ₨–₨₨₨, Open now, all on
  `placeFiltersProvider`. Applied to search results through the same pure helper as
  `filteredPlacesProvider` (`applyPlaceFilters`, extracted without behaviour change).
- **Empty:** glyph, "No places found", and for signed-in users "Can't find it? Add this
  place" (existing Add Place flow with the query prefilled).
- Home's inline search is removed; this screen replaces it.

### 2.4 Shared
- New l10n strings in en/si/ta (section titles, location card, recent/popular, match count,
  localized sort labels, empty filters). The Sinhala and Tamil strings are my translations
  and should be checked by a native speaker.
- The filter sheet uses the localized sort labels too.

### 2.5 Tests
- Home: greeting, carousel, mood tile → Category, ranked order, Near you with and without
  location, search bar → Search, filter icon → sheet, mosaic scroll, back to All.
- Category: hero kicker counts, sort chips drive the provider, rail switches category,
  feature/pair rhythm, empty state + reset, back.
- Search: popular chips, results + highlight, recent searches, filters narrow results, empty
  state with Add Place (signed in only), error state.
- `applyPlaceFilters` unit tests; overflow matrix (en/si/ta × 320/390/430 × text scale
  1.0/1.3) for the three screens; reduced motion.

### 2.6 Visual testing
Web build of the developer preview, captured with headless Chromium at 430 × 932 (and
360 × 640) with location set to Colombo: Home (top + scrolled), Category (two categories),
Search (empty, typed, no results), si and ta, reduced motion. These are **review captures**,
not the final portfolio screenshots, which wait until every phase is done.

## 3. Changes found in visual testing
- **Category rail:** the pill row now builds all six pills and scrolls the active one to the centre, only within the row. Before, opening Category on Temples or Shopping left the active pill off-screen.
- **Category hero:** the counts, title and blurb fade out over the first part of the collapse instead of sliding under the pinned rail. The fade follows the scroll, so it also applies under reduced motion.
- **PlaceCard meta row:** compact cards show the count as `(1.9k)`. When the card is too narrow for both the count and the distance, the count is dropped, then the glyph, and only then is the text cut. Before, half-width cards cut both values, for example `1.…` and `95 …`.
- **Counts and distances:** values are rounded before the format is chosen, so 9,960 reads `10k` and 9.97 km reads `10 km`, not `10.0k` and `10.0 km`. The fix applies to `compactCount`, `formatDistanceKm` and `Place.reviewCountLabel`.
