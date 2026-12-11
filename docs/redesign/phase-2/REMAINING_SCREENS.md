# Phase 2, part 2: audit and plan for every remaining screen

Phase 2 first covered Home, Category and Search ([PLAN.md](PLAN.md)). This part covers every other screen, sheet and dialog reachable in the app. They are found from the real navigation: `main.dart` (splash → reset password | login | shell), `shell/app_shell.dart` (five tabs), and every `push`, `showModalBottomSheet` and `showDialog` call in `lib/`.

Rules for all of them, from the approved plan:
- Nocturne Cinema tokens and components only.
- Real data only.
- No new backend.
- Supabase calls, auth and business logic unchanged.
- Every animation checks `Motion.reduced`.

## Status

Every screen below has been redesigned, tested and checked in the running app (web build of the developer preview, see [README.md](README.md)). The visual checks covered en/si/ta at 320, 360, 390 and 430 px, 1.3× text, reduced motion, and the loading, empty, error and success states that can be reached with real data. The widget tests cover the rest, including the same width × language × text-scale matrix (`app/test/remaining_screens_test.dart`).

| Screen | Redesigned | Widget tests | Checked in the running app | Notes |
|---|---|---|---|---|
| Place Details | Yes | Yes | Yes | Photo viewer checked only in tests: no live review has photos |
| Map (island and streets) | Yes | Yes | Yes | |
| Write Review (tab and pushed) | Yes | Yes | Yes | Posting checked with the preview user (stays in memory) |
| Saved | Yes | Yes | Yes | |
| Profile and settings group | Yes | Yes | Yes | |
| Leaderboard | Yes | Yes | Yes | |
| Login / Register / Forgot password | Yes | Yes | Yes | |
| Reset password | Yes | Yes | Yes | |
| Language sheet | Yes | Yes | Yes | |
| Report sheet, sign-out and delete dialogs | Yes | Yes | Yes | |
| Add a Place | Yes | Yes | Yes | |
| Moderation (admin) | Yes | Yes | Empty state only | Real reports are admin-only, so the list was checked in tests |
| Splash and native launch | Yes | Yes | Yes | |
| **Edit Profile** | **Blocked** | — | — | No backend support (see below) |

## Navigation map

```
Splash ─► ResetPassword (recovery link) ─► Shell
       └► Login (sign in ⇄ create account) ─► ForgotPassword dialog
       └► Shell
            ├ Home ─► Search, Category, PlaceDetail, Filters sheet
            ├ Map ─► place sheet ─► PlaceDetail ; FAB ─► AddPlace ─► PlaceDetail
            ├ Write review (tab)
            ├ Saved
            └ Profile ─► Language sheet, Leaderboard, Moderation (admin), PlaceDetail
PlaceDetail ─► WriteReview, PhotoViewer, Delete-place dialog (admin), Report sheet (ReviewTile)
```

## Screens that do not exist

| Asked about | Finding | Decision |
|---|---|---|
| Register | Not a separate screen: it is Login's "create account" mode | Redesigned as part of Login |
| Settings | Not a separate screen: Language, Leaderboard, Moderation and Sign out are rows on Profile | Redesigned as Profile's settings group |
| Language selection | A bottom sheet (`language_picker.dart`), opened from Login and Profile | Redesigned |
| **Edit Profile** | **Does not exist, and the backend cannot support it.** `AuthRepository` has no profile update. The name lives in auth metadata, in `profiles`, and copied into every review's `author_name` (see `docs/BACKEND_PLAN.md`). A rename would need a migration or trigger to keep these in step. Avatars need a storage bucket and a column | **Blocked.** Not built, and no non-working button is shown. Needs a backend task first |

## Screen by screen

### Place Details (`place_detail_screen.dart`)
- **Current implementation:**
  - `SliverAppBar` with a 322 px hero and a hand-made scrim.
  - Back, save and share buttons with `top: AppSpacing.xl`.
  - Rating row, description, Write a review and Get directions buttons, a photo strip, and review cards.
  - Admin delete in a dialog.
- **Design quality:** the plain Phase 0 layout with a dark theme applied. It doesn't use `CinematicImage`, `RatingBlock`, glass buttons, the category glow or the serif title scale, and spinners are used for loading.
- **Missing redesign work:**
  - Parallax hero with a category glow.
  - Layered title panel showing open/closed status, hours and price level.
  - `RatingBlock` with distribution bars computed from the real loaded reviews.
  - Description that expands.
  - Photo collage that opens the viewer.
  - Location preview card.
  - Review cards.
  - Sticky bottom action bar.
  - Skeletons for loading.
- **Functional issues:**
  - **Share** only shows a snackbar that says "Share". The button does nothing, so it will be removed. No share package was approved.
  - **Get directions** only shows a snackbar. It will open the device's maps app through `url_launcher` (decision D4).
  - The **"Most helpful"** label claims an order that doesn't exist (there are no helpful votes). It will be removed.
  - **Hero buttons sit under the status bar** on notched phones. The same bug is fixed on `fix/map-attribution-hero-safe-area`. The redesign avoids it by using the app bar's own safe-area layout.
  - The not-found and error states are bare `AppBar`s.
- **Required tests:**
  - Hero, title, kicker and status.
  - The rating block counts only real reviews.
  - Description expands.
  - Photo tile opens the viewer.
  - Directions builds the right map URL.
  - Save toggles the favourite.
  - Write a review opens the form for this place.
  - Admin delete is confirmed.
  - Loading, error and not-found states.
  - Overflow matrix and reduced motion.

### Interactive Map (`map_screen.dart`)
- **Current implementation:**
  - `FlutterMap` with standard light OSM tiles and Material `location_pin` icons.
  - Category pills on top, a modal sheet per place, and an Add Place FAB.
- **Design quality:** the weakest screen. A light, stock map sits inside a dark app, and the sheet is generic.
- **Missing redesign work:**
  - Dark tiles from a colour matrix over the same OSM tiles (decision D3a, no new host).
  - Teardrop category pins with a selected state.
  - A snapping place-card carousel synced with the pins: swiping moves the camera, tapping a pin scrolls to its card.
  - Glass controls: recentre and my location.
  - Count chip.
  - The plan also calls for a 3D island diorama view (see the note under the next heading).
- **Functional issues:**
  - The FAB sits under the floating nav bar.
  - There is no OSM attribution. That is fixed on `fix/map-attribution-hero-safe-area`; see "Map-fix branch".
  - A loading spinner replaces the whole map.
- **Required tests:**
  - Pins match the filtered places.
  - Tapping a pin selects its card, and the card opens details.
  - The category rail filters the pins.
  - Add Place appears only when signed in.
  - Error state.
  - Projection maths.
  - Reduced motion moves the camera instantly.

### Write Review (`write_review_screen.dart`, tab and pushed)
- **Current implementation:** one long form with a `DropdownButtonFormField` of places, a 40 px star picker, Camera/Gallery buttons, a text field and Post.
- **Design quality:** Material defaults, with no hierarchy or sense of progress.
- **Missing redesign work:**
  - Three steps (Rate, Photos, Words) with a progress bar.
  - A place header showing the photo.
  - A searchable place picker with thumbnails instead of the dropdown.
  - Large stars with a word for each rating.
  - Photo slots.
  - Character counter.
  - A success state showing the real +10 points and refreshed rank.
- **Functional issues:**
  - **A failed submit is not caught**, so the user gets no message and the error is unhandled.
  - As a tab, the form is never cleared after posting, so a back step is needed.
- **Required tests:**
  - Can't continue without a rating.
  - Needs at least 10 characters to post.
  - At most 3 photos.
  - The place picker filters as you type.
  - Success shows the points.
  - A failure shows the error and keeps the input.
  - Opening from a place pre-selects that place.
  - Overflow matrix.

### Saved (`saved_screen.dart`)
- **Current implementation:** a "Coming soon" placeholder, although favourites work (they are listed on Profile).
- **Design quality:** placeholder.
- **Missing redesign work:**
  - Saved places from `myFavoriteIdsProvider` and `allPlacesProvider`, grouped by category with a header per category.
  - Count kicker.
  - Unsave works directly (the notifier already handles it).
  - An empty state that leads to Discover.
  - Signed-out and error states.
  - No collections, because the backend has none.
- **Functional issues:** a whole tab is dead.
- **Required tests:**
  - Grouping and counts.
  - Unsave removes the place.
  - Empty state.
  - Error state.
  - Overflow matrix.

### Profile and the settings group (`profile_screen.dart`)
- **Current implementation:** a tinted header, `ListTile` settings, the full favourites list as large cards, the review list, and an outlined Sign out button.
- **Design quality:** a stock Material list, with favourites duplicated from Saved.
- **Missing redesign work:**
  - Header with an avatar ring, serif name and email.
  - Stats strip of reviews, points with rank, and saved, all from real providers.
  - "Places you've explored": category coverage worked out from the user's reviews.
  - The user's reviews as cards showing the place photo.
  - A custom settings group with Language, Leaderboard, Moderation (admins only) and Sign out.
- **Functional issues:**
  - Sign out runs immediately with no confirmation, and the button is easy to hit while scrolling.
  - "Your favourites" duplicates the Saved tab, so it becomes a count with a link.
- **Required tests:**
  - Stats come from the providers.
  - Language opens the sheet.
  - Leaderboard opens.
  - Moderation is visible only to admins.
  - Sign out asks for confirmation and then signs out.
  - Empty reviews state.
  - Overflow matrix.

### Login, Register and Forgot password (`login_screen.dart`)
- **Current implementation:** a centred form with a green `location_pin` logo (`AppColors.ceylonGreen`, the old brand) and a language icon in the corner. It toggles between sign in and create account, with a forgot-password `AlertDialog`.
- **Design quality:** the old brand look with a dark theme applied. It is not the planned onboarding.
- **Missing redesign work:**
  - A layered stack of real top-rated place photos, one per category, with parallax.
  - A Fraunces headline.
  - An EN · සිං · தமி segmented language control.
  - Auth form in a glass panel with a segmented Sign in / Create account switch.
  - Password visibility toggles.
  - A restyled forgot-password sheet.
  - Validators and calls unchanged.
- **Functional issues:**
  - In the forgot-password dialog, errors appear as a snackbar **behind** the dialog's barrier. They will show inline instead.
  - The password can't be shown.
- **Required tests:**
  - Mode switch shows the name field.
  - Validators.
  - Password visibility toggle.
  - Forgot password sends and shows the sent state, and shows an error inline.
  - The language control changes the locale.
  - Overflow matrix including a keyboard inset.

### Reset password (`reset_password_screen.dart`)
- **Current implementation:** a plain form with a green icon.
- **Missing redesign work:** the same glass panel style as Login, visibility toggles and a strength hint (length only, matching the validator).
- **Functional issues:** none found.
- **Required tests:** mismatch error, submit calls `updatePassword`, cancel signs out.

### Leaderboard (`leaderboard_screen.dart`)
- **Current implementation:** an animated podium with a bobbing crown, a "your rank" card and ranked rows. It uses the Phase 1 tokens.
- **Missing redesign work:**
  - 3D pedestals with lit top faces and a gold glow for first place.
  - Serif numerals.
  - Glass app bar.
  - Skeleton loading.
  - The crown currently bobs forever. It will bob once and stop (the plan says no endless loops on core screens).
- **Functional issues:** none found.
- **Required tests:** existing podium, empty and your-rank tests kept. Add reduced motion (no bob) and the overflow matrix.

### Add a Place (`add_place_screen.dart`)
- **Current implementation:**
  - A long form with Material fields and a dropdown of districts.
  - Light OSM pin picker, photo upload and geocoding.
- **Missing redesign work:**
  - Form split into sections (Basics, Location, Details, Photo) with a kicker on each.
  - Dark map picker.
  - Photo drop tile.
  - Glass save bar.
- **Functional issues:** the map picker has no OSM attribution; this is fixed on the map-fix branch.
- **Required tests:** existing required-field tests kept, plus the overflow matrix.

### Moderation (admin, `moderation_screen.dart`)
- **Current implementation:** a list of reports showing only the review **id**, with Delete and Dismiss text buttons.
- **Functional issues:**
  - The admin can't see the review being judged; only its id is shown.
  - `resolve` failures are not caught.
  - The plan says restyle only, and the review text needs a new repository read, so for now the id is shown with a copy action and the reason. Showing the review text is noted as a follow-up.
- **Missing redesign work:**
  - Report cards with a reason chip and the note.
  - Delete confirmation.
  - Error snackbar.
  - Empty state.
- **Required tests:** delete is confirmed, a failure shows the error, empty state.

### Sheets, dialogs and viewers
- **Language sheet:** plain `ListTile`s. Becomes four glass rows with native script names and a check on the current choice.
- **Filters sheet:** a `SwitchListTile` and plain chips. Will use the same chip style as Search and a consistent Reset and Apply bar.
- **Report sheet (`ReviewTile`):** plain chips. Becomes a reason list with radio rows and a note field that stays above the keyboard.
- **Photo viewer:**
  - Uses a stock `AppBar`, and its `PageController` is created on every build, which leaks.
  - No count, and no swipe down to dismiss.
  - Becomes a black stage with an "n / N" counter, swipe-down to dismiss, and a glass close button.
- **ReviewTile:**
  - **The date is English-only** (`Jan 2, 2026` in si/ta). It will use `DateFormat` for the locale.
  - Becomes a card with an avatar, stars and a photo strip that use `CinematicImage`.
- **Delete-place and sign-out dialogs:** use the shared dialog style.

### Splash and native launch
- **Splash (Flutter):** recoloured in Phase 1, so it is already Nocturne.
- **Native launch screen:** Android 12+ `windowSplashScreenBackground`, `web/index.html` and the `flutter_native_splash` settings are still Ceylon Green `#0F6E56`. Launching the app flashes green before the dark splash. They will be regenerated with `#161826`.

## Map-fix branch

`fix/map-attribution-hero-safe-area` is merged into this branch. How the two came together:
- **Place Details:** the redesign's `SliverAppBar` already keeps the hero buttons below the status bar, so the redesign's version stays.
- **Attribution:** the interim `OsmCredit` is gone. Every OSM map (street map, Add Place, the Place Details mini map) shows the fix's `OsmAttribution`, linked to openstreetmap.org/copyright. It uses the compact `OsmAttribution.badge()` form, positioned by each screen, which wraps rather than spilling past the map at large text sizes. The island view draws Natural Earth outlines (public domain), so it needs no OSM credit.
- **Add-place button:** the redesign's glass button sits above the card carousel, clear of the nav bar, so the fix's FAB lift is not needed.
- **Tests:** the fix's safe-area and attribution tests now target the redesigned screens: they switch the map to Streets, find the glass add-place button, and check that the Add Place credit stays inside the map.
- **`url_launcher`:** both branches added the same dependency line.

## Note on the 3D island map

The plan includes a "floating island" diorama view built from Natural Earth geometry. It is built in this phase as a second map mode. The street map stays for real navigation. See the implementation notes when complete.
