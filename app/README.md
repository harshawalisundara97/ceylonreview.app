# Ceylon Review

Sri Lanka's all-in-one place review app — discover, rate and review restaurants, hotels, beaches, waterfalls, temples, forests, shopping stores and services across the island.

## Features

- **7 core screens** — Home, Category browse, Place detail, Write review, Profile, Map, and Login
- **6 themed categories** — Food, Nature, Beach, Hotels, Temples, Shopping, each with its own colour palette that re-skins the UI with an animated cross-fade
- **Star ratings & reviews** — interactive star picker, review tiles with author avatars, one-decimal rating display (e.g. `4.7`)
- **Interactive map** — browse places on a map of Sri Lanka with category-coloured pins
- **Dark "Nocturne Cinema" design** — dark-only theme (design system v2): indigo-charcoal surfaces, a soft violet accent, and per-category light that re-skins the app with a 360 ms cross-fade. Spec: [docs/superpowers/specs/2026-12-05-premium-immersive-redesign-design.md](../docs/superpowers/specs/2026-12-05-premium-immersive-redesign-design.md)
- **Real Sri Lankan places** — the database is seeded with Ministry of Crab, Mirissa Beach, Temple of the Tooth, Sinharaja Forest, Heritance Kandalama, Odel and more, each with a real, freely-licensed photo (sourced from Wikimedia Commons) instead of a placeholder
- **Cloud backend (Supabase)** — real email/password sign-up & sign-in with persisted sessions, places and reviews stored in PostgreSQL, live ratings recomputed by a database trigger on every new review, and Row Level Security guarding writes
- **Search & discovery filters** — filter by price level and "open now", sort by rating/price/distance, and see live distance ("2.3 km") from your current location on place cards
- **Favorites** — bookmark places from any card or the detail screen; saved places appear in the Saved tab
- **Add a Place** — signed-in users add missing places with full details, a camera/gallery photo, and a map-pinned location (or their current position); community places are public instantly and badged "COMMUNITY"
- **Leaderboard** — every review earns 10 points; reachable from the Profile ("You") tab, showing an animated podium for the top 3 and a live, all-time ranked list for everyone, with daily rank-change indicators
- **3 languages** — English, Sinhala (සිංහල), Tamil (தமிழ்) — switchable in-app, persisted
- **Content moderation** — users can report reviews (spam/inappropriate/fake/other); admins can delete any review or place and resolve reports from a dedicated Moderation screen. **Not working in production yet:** its database migration was never applied (CR-04 in [TASK.md](../TASK.md))

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | [Flutter](https://flutter.dev) (Material 3) |
| Language | Dart |
| State management | [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) 3.x |
| Backend | [Supabase](https://supabase.com) — Auth (email/password), PostgreSQL, Row Level Security |
| Backend SDK | [supabase_flutter](https://pub.dev/packages/supabase_flutter) |
| Maps | [flutter_map](https://pub.dev/packages/flutter_map) + [latlong2](https://pub.dev/packages/latlong2) |
| Location | [geolocator](https://pub.dev/packages/geolocator) — device position for "near me" distance sorting |
| Photos & ids | [image_picker](https://pub.dev/packages/image_picker), [uuid](https://pub.dev/packages/uuid) |
| Typography | Bundled fonts (`assets/fonts/`, SIL OFL, licences registered in-app): Fraunces (headings) + Inter (UI/body), with Noto Sans/Serif Sinhala and Tamil fallbacks |
| Images | [cached_network_image](https://pub.dev/packages/cached_network_image) — disk-cached, decoded at display size |
| Linting | flutter_lints |
| Platforms | Android, iOS, Web, macOS, Linux, Windows |
| Localization | [flutter_localizations](https://api.flutter.dev/flutter/flutter_localizations/flutter_localizations-library.html) + [intl](https://pub.dev/packages/intl) (gen-l10n), [shared_preferences](https://pub.dev/packages/shared_preferences) for persisted locale |

## Architecture

Clean-architecture-style layering:

```
lib/
├── core/              # Theme (colours, typography, spacing) + Supabase config
├── domain/            # Models (Place, Review, User, Category) + repository interfaces
├── data/supabase/     # Supabase-backed repositories (auth, places, reviews)
├── data/sample/       # In-memory sample repositories & seed data (offline stand-in)
├── application/       # Riverpod providers (auth, places, reviews, category theme, filters, location)
└── presentation/      # Screens, app shell (bottom nav), shared widgets
```

The UI depends only on domain repository interfaces; the Supabase implementations are injected via Riverpod providers (`lib/application/repository_providers.dart`), with the in-memory sample repositories still available for tests and offline work.

### Backend (Supabase)

- **Auth** — email/password sign-up & sign-in; sessions persist on-device and are restored on app start. New accounts require email confirmation.
- **Database** — PostgreSQL tables `places`, `reviews`, and `profiles` (auto-created on signup by a trigger). A trigger recomputes each place's average rating and review count whenever reviews change.
- **Security** — Row Level Security: anyone can read places/reviews; only signed-in users can post reviews, and only as themselves.

Full architecture report and schema: [docs/BACKEND_PLAN.md](../docs/BACKEND_PLAN.md).

## Getting Started

```bash
cd app
flutter pub get
flutter run
```

Use `flutter devices` to list available targets and `flutter run -d <device-id>` to pick one.

The iOS app needs iOS 15 or later, and building it needs a Mac with Xcode and CocoaPods. To check a build without signing, run `flutter build ios --simulator` or `flutter build ios --release --no-codesign`.

### Design-system gallery (developer only)

`lib/main_gallery.dart` is a separate entry point that renders the design-system v2 components with live data from the same Supabase repositories (no sign-in). It is not part of the shipped app.

```bash
flutter run -t lib/main_gallery.dart
```

On web, URL parameters pick a section and state: `?page=type|colour|featured|cards|rating|controls&cat=beach&locale=si&reduced=1`.

The same entry point also previews every app screen, for review captures: `?screen=<name>` (with the same `cat`, `locale` and `reduced` parameters, e.g. `?screen=category&cat=temples&locale=ta`). Add `&user=1` to preview signed-in screens as a preview user whose own actions stay in memory. The screen names and flags are in `lib/presentation/dev/screen_preview.dart` and `docs/redesign/phase-2/README.md`.

## Testing

CI also runs the pipeline and database tests, which need PostgreSQL 15+ binaries and Pillow but no credentials:

```bash
python3 -m unittest discover -s tools/place_images -p 'test_*.py'
supabase/tests/run_local.sh
```

Every fixed bug gets a test in `app/test/regression_test.dart` that fails without the fix, labelled with its id from [TASK.md](../TASK.md). There are no on-device integration tests yet (CR-15).

Tests live in `app/test/ceylon_review_test.dart` (features and business logic), `app/test/design_system_test.dart` (theme, shared UI components, and the en/si/ta × width × text-scale overflow matrix) and `app/test/discover_screens_test.dart` (the redesigned Home, Category and Search screens and their helpers). Run them with:

```bash
cd app
flutter analyze
flutter test
```

With Flutter 3.50 or later, `flutter pub get` (and every command that runs it) rewrites `app/analysis_options.yaml` to add build and platform excludes. Don't commit that change; restore the file afterwards with `git checkout -- app/analysis_options.yaml`.

Test groups, by area:

| Group | Covers |
|---|---|
| `sriLankaDistricts` | The 25-district list used by the Add Place dropdown |
| `SamplePlacesRepository` | In-memory places repository (fetch, search, category filter) |
| `SampleReviewsRepository` | In-memory reviews repository (add, fetch by place/user) |
| `SampleFavoritesRepository` | In-memory favorites toggle/fetch |
| `SampleLeaderboardRepository` | In-memory leaderboard ranking |
| `Leaderboard providers` | Riverpod providers for rank/points derivation |
| `SamplePhotoStorageRepository` | In-memory photo upload/delete |
| `myFavoriteIdsProvider` | Derived favorites-id-set provider, incl. signed-out case |
| `Place formatting` | Rating/review-count label formatting |
| `Place addedBy` | Community-added place attribution |
| `AddPlaceController` | Add Place form submission, validation, rollback on failure |
| `ReviewSubmitter` | Review submission incl. photo upload + rollback |
| `LeaderboardEntry` | Leaderboard entry model/points math |
| `Widgets` | Screen/widget tests: Home, Category, Map, Place Detail, Add Place, Write Review, Leaderboard, Profile, Login, ReviewTile, PhotoViewer, filters sheet |
| `Localization` | Sinhala/Tamil string resolution smoke test |
| `localeProvider` | Persisted locale restore/clear |
| `LanguagePicker` | Language picker selection updates the locale |
| `Locale end-to-end` | Login screen renders correctly in Sinhala and Tamil |
| `SampleReportsRepository` | Report submit/fetchOpen/resolve |
| `ReportSubmitter`/`ReportResolver` | Report submission and resolution business logic |
| `isAdminProvider` | Admin-role check, empty when signed out |
| `AppTheme (dark-only)` *(design_system_test)* | Tokens, lerp, typography, contrast ratios, page transitions |
| `Font licences` *(design_system_test)* | Every bundled font's OFL licence is registered |
| `RatingSummary` *(design_system_test)* | Star distribution computed from real review rows |
| `Components` *(design_system_test)* | RatingBlock, DepthCard, Reveal, PerspectiveCarousel, CinematicImage, CategoryGlow, FloatingNavBar, UserAvatar, DepthTransition, incl. reduced-motion behaviour |
| `Overflow matrix` *(design_system_test)* | PlaceCard, CinematicPlaceCard, CategoryPillRow, FloatingNavBar, SectionHeader + RatingBlock, category switch — en/si/ta × 320/390/430 px × text scale 1.0/1.3 |
| `Discover helpers` *(discover_screens_test)* | `applyPlaceFilters` (price, open now, rating/price/distance sort), distance and count formatting, localized sort labels, search-match highlighting, the Category feature/pair rhythm, recent searches |
| `Home` *(discover_screens_test)* | Greeting and sections, ranked top five, Near you with and without location, mood tile → Category, Show all, search bar → Search, filter sheet, reduced motion |
| `Category` *(discover_screens_test)* | Hero counts, rail switching and active-pill reveal, sort chips (Price only where priced), Nearest without location, feature/pair layout, hero text fade, empty filters + reset |
| `PlaceCard meta row` *(discover_screens_test)* | Compact count and distance, and the count giving way on narrow cards |
| `Search` *(discover_screens_test)* | Popular chips, recent searches, debounced typing with highlighting, inline filters + reset, no results (Add Place only when signed in), search failure |
| `Overflow matrix (Discover screens)` *(discover_screens_test)* | Home, Category and Search — en/si/ta × 320/390/430 px × text scale 1.0/1.3 |
| `supabase_repositories_test` | The Supabase repositories against a mocked HTTP layer: row mapping, query filters, ownership scoping, signed-out refusals, offline sign-out |
| `session_test` | The app shell follows a session the backend ends |
| `regression_test` | One group per fixed bug (distance, opening hours, saved places, moderation refresh, second review of a place, Add Place search) |

When adding a feature or fixing a bug, add or update the relevant group above — this table should stay in sync with the actual `group(...)` blocks in the test files.

## Continuous Integration

Work goes straight to `main`, so CI runs after a push and its result must be checked each time (GitHub, Actions tab). A failure on `main` is fixed before anything else.

| Workflow | Runs on | Jobs |
|---|---|---|
| `ci.yml` | Pushes to `main` that change more than documentation, Dependabot's pull requests, or by hand | **Analyze & Test** (required check): locked dependencies, `flutter analyze --no-fatal-infos`, `flutter test`. Formatting is reported but not enforced yet (CR-24) |
| | | **Release build (web)** |
| | | **Debug build (Android)**: keeps the arm64 APK for 7 days, to install on a phone |
| | | **Photo pipeline & migration tests**, on a temporary PostgreSQL |
| `dependency-scan.yml` | Weekly, when `pubspec.lock` changes on `main`, or by hand | Checks the locked packages against the OSV vulnerability database |

The Flutter version is pinned in `ci.yml` (`FLUTTER_VERSION`), and actions are pinned to commits that Dependabot updates. The workflows have read-only access and use no secrets. iOS builds are not covered yet (CR-27).

## Deployment

Nothing deploys from CI, and no deployment target or secret is set up. What each target still needs before a workflow can be added (every release also needs the owner's approval):

| Target | Needed first |
|---|---|
| Google Play | A Play Console account, an upload key (CR-16) and a Play service account, with the key and account stored as GitHub Secrets |
| App Store / TestFlight | An Apple Developer account, a signing certificate and an App Store Connect API key, stored as GitHub Secrets |
| Web | A hosting choice and its access token. The CI web build is ready to publish |
| Database | The production schema in version control (CR-05) and a separate test backend (CR-101). Until then, the owner applies changes by hand |

Recovery: a bad web release is undone by publishing the previous build. Store releases can't be recalled, so they roll out in stages and are fixed by a newer version. Each database migration has an undo script in `supabase/rollback/`. Store release is CR-214; backups are CR-215.
