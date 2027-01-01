# Implementation plan

How the app gets from today to the [product vision](PRODUCT_VISION.md). Task details are only in [TASK_BACKLOG.md](TASK_BACKLOG.md); current state is only in [PROGRESS.md](PROGRESS.md).

## Milestones

Phases group tasks by subject. Milestones set the order, because some later-phase work (reporting, blocking, policies) must exist before the first public release.

| Milestone | Result | Tasks |
|---|---|---|
| **M0 Safe base** | Production is secure, reproducible and separate from testing; both apps build | CR-01 to CR-05, CR-12, CR-13, CR-14, CR-16, CR-18, CR-19, CR-20, CR-100, CR-101, CR-102, CR-103, CR-150, CR-201, CR-215 |
| **M1 Private by choice** | First public release: place reviews with public or private visibility, plus memories and reminders | CR-15, CR-17, CR-22, CR-110, CR-113, CR-114, CR-115, CR-116, CR-130, CR-160, CR-161, CR-162, CR-190, CR-191, CR-192, CR-194, CR-200, CR-202, CR-203, CR-211, CR-213, CR-214 |
| **M2 Anything** | Products, services, managed categories, real search, better photos | CR-111, CR-112, CR-118, CR-120, CR-121, CR-122, CR-123, CR-131, CR-132, CR-135, CR-140, CR-141, CR-142, CR-151, CR-163, CR-164, CR-165, CR-166, CR-195, CR-210 |
| **M3 Community** | Helpful votes, fair rankings, contributor profiles, sharing with selected people | CR-21, CR-117, CR-152, CR-170, CR-171, CR-172, CR-173, CR-193, CR-212 |
| **M4 Business and extras** | Business pages, video, comparison, promotions | CR-119, CR-133, CR-134, CR-143, CR-144, CR-145, CR-167, CR-174, CR-180, CR-181, CR-182, CR-183, CR-184, CR-204, CR-205 |

CR-23, CR-24 and CR-25 are housekeeping, done when their files are next touched.

**Why this order.** M1 ships what Google Maps doesn't offer, on the catalogue that already exists. Opening up to "anything" first would spread few users across many empty categories. CR-110 is still in M1, because changing the core data model is cheapest while there is almost no user data.

**Gate between milestones:** all its tasks meet their acceptance criteria, CI passes, device tests are recorded, and the owner approves.

## Critical path to the first release

CR-05 → CR-101 and CR-102 → CR-110 → CR-115 → CR-130 → CR-116 → CR-213 → CR-214

Can run alongside: memories (CR-160 → CR-161 → CR-162), safety (CR-04 → CR-190 → CR-191, CR-194), and platform work (CR-12, CR-13, CR-14, CR-16).

## Architecture decisions (proposed)

| # | Decision | Why | Rejected |
|---|---|---|---|
| A1 | Keep Flutter, Riverpod, Supabase and the repository pattern | It is cleanly layered with one injection point | Rewrite or custom server: cost without benefit |
| A2 | New `entities` table; places, products and services add a details table each; text IDs kept | One review, favourite, media and search model for everything | A nullable location on `places`: misleading and breaks installed apps. A reviews table per type: duplicates every rule |
| A3 | Categories become data: two levels, aliases, approval queue | Growth without chaos | Fixed enum: needs an app release each time. Free tags: duplicates |
| A4 | Visibility is a column on reviews, enforced by row rules and used by every total | One source of truth | Separate private table: moving between them risks loss |
| A5 | Memories are separate tables, never joined to public queries | A mistake in review rules can't expose a memory | Memories as private reviews: one bug would expose both |
| A6 | Private files in a private bucket with short-lived links | Public bucket links work for anyone | Unguessable links: not access control |
| A7 | Search inside PostgreSQL | Enough for the foreseeable size, and obeys the same access rules | Separate search service: cost, sync, second permission system |
| A8 | Reminders scheduled on the phone | Work offline; private text never passes through a push service | Server push: needed later only for community notices |
| A9 | Points from a ledger written only by the server | Can be audited and reversed | Recalculated count: rewards volume |
| A10 | Database changes add first, remove later | Installed apps keep working | One-step changes |

## What exists, and what it needs

| Vision area | Already there | Needs improvement | Missing |
|---|---|---|---|
| Reviews | Star rating, text, up to 3 photos, date posted | Only places; no edit or delete by the owner in the app | Products, services, pros and cons, price, experience date |
| Categories | Six themed categories in three languages | Fixed in database and app | Subcategories, suggestions, management |
| Visibility | None: every review is public | | Private, selected people |
| Media | Resize and compress, viewer, licensed place photos (code ready, database part not in production) | One at a time, public bucket, no progress | Video, private files |
| Search | Name and district, price and open-now filters, sort | Filters run on the phone; recents lost on restart; trending set by hand | Suggestions, similar, compare |
| Maps | Island and street views, distance sort, directions | Public map services; whole list downloaded | Server-side nearby, clustering |
| Memory | None | | All of it |
| Community | All-time leaderboard, daily rank change, points | 10 points per review whatever its quality | Helpful votes, periods, badges, profiles |
| Business | None | | All of it |
| Safety | Report and admin screens built | Not working in production (CR-04) | Blocking, audit log, limits, policies |
| Experience | Three languages, polished dark design, reduced motion, overflow tests | Translations unreviewed, screen readers untested | Light theme, offline use, tablet layouts |

## Overlaps to avoid

- **Private reviews and memories:** a private review rates an entity; a memory is a note, possibly linked to one.
- **Saved places and memory collections:** Saved stays a simple bookmark. Collections hold memories only.
- **Two photo systems:** `place_images` keeps licensed editorial photos with credits; `media` holds user uploads.
- **Reporting:** one `reports` table for every content type, not one per feature.
- **Business page and entity:** people review the entity; the business page lists what it runs.
- **Recent, popular and trending searches:** on the device, hand-picked today, and calculated (CR-145) respectively.

## Technical risks

| Risk | Effect | Response |
|---|---|---|
| Production structure isn't in version control | A migration could fail or break access | CR-05 before any change |
| Adding a private rule beside the current public one | Private reviews stay public | Replace the rule; test every role (CR-115) |
| Totals reveal private activity | A rating moves when someone posts privately | Public-only totals (CR-115) |
| Old public file links | A photo stays reachable after going private | Move the file; explain caching honestly (CR-130) |
| Testing against production | Real data damaged | CR-101 |
| Reminders blocked by battery savers or permissions | Trust lost | Warn in the app; 7-day device test (CR-162) |
| Public map services' usage rules | Maps blocked | CR-150 |
| Video cost | Unplanned bills | Measure first (CR-133), remote switch |
| Few users across many categories | Feels empty | Milestone order; seed real content |
| Defamation, privacy and alcohol rules | Legal exposure | Legal review (CR-194) before release |
| Moderation workload | Harmful content stays up | Hide-first tools (CR-191), limits (CR-192), no video until ready |
| Small team, 69 tasks | Nothing finishes | One milestone at a time |

## Storage and cost

Published Supabase figures, seen 2027-01-01 and to be re-checked before any decision. Free: 1 GB storage, 5 GB monthly transfer plus 5 GB cached, 50 MB per file. Pro: $25 a month with 100 GB storage and 250 GB transfer, then about $0.021 per GB stored and $0.09 per GB transferred ($0.03 cached).

Estimates only, assuming 0.4 MB per photo and 10 MB per 30-second 720p clip. Neither size has been measured.

| | Free plan | Pro plan (included) |
|---|---|---|
| Photos stored | about 2,500 | about 250,000 |
| Full photo views a month, uncached | about 12,500 | about 625,000 |
| Clips stored | about 100 | about 10,000 |
| Clip plays a month, uncached | about 500 | about 25,000 |

Photos suit the current design. Video would exhaust the free plan quickly, so it waits for measured figures (CR-133).

## Phone differences

| Area | Android | iOS |
|---|---|---|
| Notifications | Permission since Android 13; exact timing needs its own permission; maker battery savers can delay | Permission once; 64 pending at most |
| Background location | Separate permission, store declaration | "Always" permission, 20 areas at most |
| Photos | System picker | HEIC files, limited-library access |
| Links into the app | Link declaration (CR-14) | Link declaration (CR-14) |
| Builds | CR-12, CR-16 | CR-13 |

## How each task is done

1. Confirm its dependencies are finished and its details still match the code.
2. Write a short design for anything L or larger; split anything XL.
3. Write the tests, then the change.
4. Apply database changes to the test backend, including the rollback.
5. Run automated tests, then the task's device tests, and record the results.
6. Ask the owner before any commit, push, production change or release.
7. Update the task in `TASK_BACKLOG.md` and the state in `PROGRESS.md`.
