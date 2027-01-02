# Project map

Where things are. Update only when the structure changes. Features and setup: [app/README.md](app/README.md).

## Repository

| Path | Contents |
|---|---|
| `app/` | The Flutter app |
| `supabase/migrations/`, `supabase/rollback/` | Database changes and how to undo them (curated photos only; the core schema is missing, CR-05) |
| `supabase/tests/` | Migration and access tests on a temporary PostgreSQL: `run_local.sh` |
| `tools/place_images/` | Pipeline for licensed place photos |
| `docs/BACKEND_PLAN.md` | Backend design and observed production state |
| `docs/MAP_PROVIDERS.md` | Map and address-search providers compared (CR-150) |
| `docs/superpowers/specs/`, `docs/superpowers/plans/` | Past feature designs and plans (history; check the code before relying on them) |
| `docs/redesign/`, `docs/photos/`, `docs/portfolio/`, `docs/design_handoff_ceylonreview_mobile/` | Redesign, photo sourcing, showcase and design handoff. Records of past work: their branches, pull requests and statuses are as they were then |
| `tokens/`, `ui_kits/`, `styles.css`, `_ds_*`, `SKILL.md` | First web design (version 1), not followed by the app; explained in [README.md](README.md#web-design-reference-version-1) |
| `.github/workflows/ci.yml` | Checks, tests, web and Android builds; nothing deploys |
| `.github/workflows/dependency-scan.yml` | Weekly check of the locked packages for known vulnerabilities |
| `.claude/commands/` | `/idea` (add to the queue), `/continue` and `/continue-task` (resume work) |
| `CLAUDE.md`, `TASK.md`, `PROGRESS.md`, `AUDIT_LOG.md` | Working rules, task queue, current state, audit and test history |

## App layers (`app/lib/`)

| Folder | Role | Start with |
|---|---|---|
| `domain/models/` | Plain data | `place.dart`, `review.dart`, `category.dart` |
| `domain/repositories/` | Interfaces | |
| `data/supabase/` | Live implementations | |
| `data/sample/` | In-memory versions for tests | |
| `data/geocoding/` | Address search | |
| `application/` | State and actions | `repository_providers.dart` (the one injection point), `reviews_provider.dart` |
| `core/` | Theme, backend settings, districts, map outline | `supabase_config.dart`, `theme/` |
| `presentation/shell/` | Five-tab frame: Home, Map, Review, Saved, You | `app_shell.dart` |
| `presentation/screens/` | One folder per screen | |
| `presentation/widgets/`, `widgets/ui/` | Shared parts and the design system | |
| `presentation/dev/` | Gallery and previews, not shipped | |
| `l10n/` | English, Sinhala and Tamil text; `generated/` is never edited by hand | `app_en.arb` |

Dependencies point inwards: screens use providers, providers use interfaces, and only `repository_providers.dart` picks the implementation.

## Backend

| Table | Purpose | In version control |
|---|---|---|
| `profiles` | One per account, with points | No |
| `places` | Places with rating and count | No |
| `reviews` | Reviews with photo links | No |
| `favorites` | Saved places | No |
| `leaderboard_snapshots` | Daily ranks | No |
| `reports` | Review reports | No, and absent from production (CR-04) |
| `place_images`, `place_image_history` | Licensed photos and credits | Yes, absent from production |

File buckets: `place-photos` (user uploads, public) and `place-images` (licensed photos, not in production).

Production state was last recorded in `docs/BACKEND_PLAN.md` on 2026-12-27.

## Where new work will go

| Feature | App | Database |
|---|---|---|
| Entities | `domain/models/entity.dart` and matching repository | `entities`, `place_details`, `product_details`, `service_details` |
| Categories | replaces the enum in `category.dart` | `categories`, `category_aliases`, `category_proposals` |
| Memories | `screens/memories/`, own repository | `memories`, `memory_reminders` |
| Media | extends the photo storage repository | `media`, private bucket |
| Businesses | `screens/business/` | `businesses`, `business_claims` |

These are proposals and don't exist yet.
