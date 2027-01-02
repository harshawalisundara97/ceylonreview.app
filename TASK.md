# Task queue

The single list of work for this project: features, fixes, improvements and technical debt. The rules for working through it are in [CLAUDE.md](CLAUDE.md). What is happening now is in [PROGRESS.md](PROGRESS.md).

- **IDs** are `CR-` numbers. They are unique and never reused or renumbered, because commits, tests and other docs refer to them. **Next free ID: CR-33.** CR-33 to CR-99 are for anything new; CR-100 onwards belongs to the roadmap, one block of ten per phase.
- **Priority:** P0 critical, or blocks everything after it. P1 major, or needed for its milestone. P2 important. P3 minor or later. P4 optional.
- **Status** is recorded only in the queue below:

| Status | Meaning |
|---|---|
| BACKLOG | Waiting for another task to finish |
| READY | Can start now |
| IN_PROGRESS | Being worked on; never more than one |
| BLOCKED | Needs something from outside the code; the reason follows the status |
| DONE | Verified. The row moves to [Done](#done) |

## Queue

The next task is the first READY row from the top. Rows are ordered by [milestone](IMPLEMENTATION_PLAN.md), then priority, and a task never comes before one it depends on. When a task is done, change any BACKLOG row whose dependencies are now all DONE to READY. "Any" means housekeeping, for when its files are next changed.

| ID | Task | Priority | Milestone | Depends on | Status |
|---|---|---|---|---|---|
| CR-01 | Access-control hardening (CR-01 to CR-03) | P0 | M0 | — | BLOCKED: owner applies or confirms the fix |
| CR-05 | Put the production schema in version control | P1 | M0 | — | BLOCKED: owner exports the schema |
| CR-101 | Separate test backend | P0 | M0 | CR-05 | BACKLOG |
| CR-102 | Access-rule tests for every table | P0 | M0 | CR-01, CR-05 | BACKLOG |
| CR-04 | Make reporting and moderation work in production | P1 | M0 | CR-01, CR-05 | BACKLOG |
| CR-12 | Android: run on a real device, build in CI | P1 | M0 | — | BLOCKED: check on a phone |
| CR-14 | Password-reset link opens the app | P1 | M0 | — | BLOCKED: owner approves the link approach |
| CR-16 | Android release signing | P1 | M0 | — | BLOCKED: owner creates the upload key |
| CR-150 | Map and geocoding provider | P1 | M0 | — | BLOCKED: owner chooses the provider |
| CR-201 | Navigation for a bigger app | P1 | M0 | — | READY |
| CR-215 | Backup and recovery | P1 | M0 | CR-05, CR-101 | BACKLOG |
| CR-18 | Replace sample ratings with real ones | P2 | M0 | — | BLOCKED: owner approves changing production data |
| CR-20 | One review per person per place | P2 | M0 | — | BLOCKED: check on a phone |
| CR-103 | Fix navigation, sign-in and location friction | P2 | M0 | — | IN_PROGRESS |
| CR-32 | Put the licensed place photos live | P2 | M0 | CR-05 | BACKLOG |
| CR-31 | Investigate: sign-in screen ignored taps once | P3 | M0 | — | BLOCKED: check on a phone |
| CR-110 | Entity model | P0 | M1 | CR-101, CR-102 | BACKLOG |
| CR-115 | Review visibility enforced by the database | P0 | M1 | CR-102, CR-110 | BACKLOG |
| CR-130 | Media records and private storage | P0 | M1 | CR-102, CR-115 | BACKLOG |
| CR-116 | Visibility controls in the app | P0 | M1 | CR-115, CR-130 | BACKLOG |
| CR-190 | Report anything, block anyone | P0 | M1 | CR-04 | BACKLOG |
| CR-17 | Delete an account in the app | P1 | M1 | — | BLOCKED: owner decides what happens to reviews |
| CR-213 | Security review before launch | P0 | M1 | CR-04, CR-17, CR-102, CR-115, CR-130, CR-190 | BACKLOG |
| CR-113 | Richer review content | P1 | M1 | CR-110 | BACKLOG |
| CR-114 | Edit and delete your own review | P1 | M1 | CR-20, CR-102 | BACKLOG |
| CR-160 | Private memory storage | P1 | M1 | CR-101, CR-102 | BACKLOG |
| CR-161 | Quick capture | P1 | M1 | CR-160, CR-201 | BACKLOG |
| CR-162 | Reminders | P1 | M1 | CR-161 | BACKLOG |
| CR-192 | Rate limits and duplicate reviews | P1 | M1 | CR-20, CR-102 | BACKLOG |
| CR-194 | Policies and copyright complaints | P1 | M1 | CR-190 | BACKLOG |
| CR-200 | Review in seconds | P1 | M1 | CR-113, CR-116 | BACKLOG |
| CR-202 | Accessibility | P1 | M1 | — | READY |
| CR-203 | Sinhala and Tamil quality | P1 | M1 | — | READY |
| CR-211 | Crash reports and basic usage figures | P1 | M1 | CR-194 | BACKLOG |
| CR-214 | Store release | P1 | M1 | CR-12, CR-13, CR-14, CR-16, CR-17, CR-18, CR-190, CR-194, CR-211, CR-213 | BACKLOG |
| CR-15 | On-device integration test | P2 | M1 | CR-12 | BACKLOG |
| CR-22 | Keep a report after its review is deleted | P3 | M1 | CR-04 | BACKLOG |
| CR-191 | Moderation queue and audit log | P1 | M1 | CR-22, CR-190 | BACKLOG |
| CR-112 | App support for any entity | P1 | M2 | CR-110 | BACKLOG |
| CR-120 | Category tables | P1 | M2 | CR-101, CR-110 | BACKLOG |
| CR-111 | Product, service and experience details | P1 | M2 | CR-110, CR-120 | BACKLOG |
| CR-121 | App reads categories from the backend | P1 | M2 | CR-120 | BACKLOG |
| CR-122 | Category suggestions | P1 | M2 | CR-120 | BACKLOG |
| CR-118 | Add anything, without duplicates | P1 | M2 | CR-111, CR-112, CR-122 | BACKLOG |
| CR-123 | Category management for admins | P1 | M2 | CR-04, CR-121, CR-122 | BACKLOG |
| CR-131 | Better photo upload | P1 | M2 | CR-130 | BACKLOG |
| CR-140 | Full search on the server | P1 | M2 | CR-110, CR-120 | BACKLOG |
| CR-142 | Filters, sorting and result cards | P1 | M2 | CR-112, CR-140 | BACKLOG |
| CR-132 | Media gallery | P2 | M2 | CR-112, CR-130 | BACKLOG |
| CR-135 | Media clean-up | P2 | M2 | CR-130 | BACKLOG |
| CR-141 | Search suggestions and history | P2 | M2 | CR-140 | BACKLOG |
| CR-151 | Nearby search | P2 | M2 | CR-110, CR-150 | BACKLOG |
| CR-163 | Organise and search memories | P2 | M2 | CR-161 | BACKLOG |
| CR-164 | Memory photos and files | P2 | M2 | CR-130, CR-131, CR-161 | BACKLOG |
| CR-165 | Calendar view | P2 | M2 | CR-162 | BACKLOG |
| CR-166 | Memories offline | P2 | M2 | CR-161 | BACKLOG |
| CR-195 | Download my data | P2 | M2 | CR-17, CR-160 | BACKLOG |
| CR-210 | Performance budgets | P2 | M2 | CR-12, CR-112 | BACKLOG |
| CR-170 | Helpful votes | P1 | M3 | CR-102, CR-115 | BACKLOG |
| CR-171 | Quality-based points | P1 | M3 | CR-20, CR-170, CR-192 | BACKLOG |
| CR-117 | Share with selected people | P2 | M3 | CR-115, CR-116, CR-190 | BACKLOG |
| CR-152 | Map at scale | P2 | M3 | CR-151 | BACKLOG |
| CR-173 | Contributor profiles and badges | P2 | M3 | CR-171, CR-190 | BACKLOG |
| CR-193 | Fake review signals | P2 | M3 | CR-171, CR-191 | BACKLOG |
| CR-212 | Browse offline | P2 | M3 | CR-112, CR-166 | BACKLOG |
| CR-21 | Load less data for the leaderboard | P3 | M3 | — | READY |
| CR-172 | More leaderboards | P2 | M3 | CR-21, CR-120, CR-171 | BACKLOG |
| CR-133 | Video cost and technology test | P2 | M4 | CR-130 | BACKLOG |
| CR-180 | Business profiles | P2 | M4 | CR-112, CR-191 | BACKLOG |
| CR-181 | Claims and verification | P2 | M4 | CR-180 | BACKLOG |
| CR-182 | Listings and owner replies | P2 | M4 | CR-111, CR-181 | BACKLOG |
| CR-119 | Category-specific ratings | P3 | M4 | CR-111, CR-113 | BACKLOG |
| CR-134 | Video on reviews | P3 | M4 | CR-131, CR-133, CR-191 | BACKLOG |
| CR-143 | Similar places and products | P3 | M4 | CR-140 | BACKLOG |
| CR-144 | Compare products | P3 | M4 | CR-111, CR-119 | BACKLOG |
| CR-145 | Real trending | P3 | M4 | CR-140, CR-170 | BACKLOG |
| CR-167 | Location reminders | P3 | M4 | CR-162 | BACKLOG |
| CR-174 | Verified visits | P3 | M4 | CR-151, CR-171 | BACKLOG |
| CR-183 | Business insights | P3 | M4 | CR-181 | BACKLOG |
| CR-184 | Labelled promotions | P3 | M4 | CR-181, CR-183, CR-193, CR-194 | BACKLOG |
| CR-204 | Light theme | P3 | M4 | — | BLOCKED: owner decides: dark only, or add light |
| CR-205 | Tablet and wide layouts | P3 | M4 | CR-112 | BACKLOG |
| CR-27 | Build iOS in CI | P2 | Any | — | READY |
| CR-29 | Show "Ceylon Review" as the app name on iOS | P2 | Any | — | READY |
| CR-23 | macOS release can reach the backend | P3 | Any | — | READY |
| CR-24 | Clear lint notices and format the code | P3 | Any | — | READY |
| CR-28 | Remove the leftover CocoaPods setup | P3 | Any | — | READY |
| CR-25 | Split the two largest screens | P4 | Any | — | BACKLOG |

## Done

| ID | Task | Verified |
|---|---|---|
| CR-06 to CR-11 | Six app bugs, listed [below](#fixed-and-verified-2026-12-27) | 2026-12-27 |
| CR-19 | Move to a `main`-only workflow | 2027-01-01 |
| CR-26 | Task queue, progress file, commands and wider CI | 2027-01-01 |
| CR-100 | Align documentation and workflow | 2027-01-01 |
| CR-13 | iOS: raise the deployment target and build | 2027-01-02 |
| CR-30 | Audit log and automatic issue registration | 2027-01-02 |

---

# Task details

## Issue register

From [AUD-001](AUDIT_LOG.md#aud-001--code-and-backend-audit), 2026-12-27, at commit `dbebf29`. What has been checked since is in the [audit log](AUDIT_LOG.md). Don't re-audit a verified item without new evidence.

### Needs the owner

| ID | Sev | Module | Problem and evidence | Recommended solution | Tests | Done when |
|---|---|---|---|---|---|---|
| CR-01 to CR-03 | P0–P1 | Database | Access-control hardening. This repository is public, so the details stay with the owner until the fix is live. Some access changes were made directly in production on 2027-01-01; whether they cover all of CR-01 to CR-03 is for the owner to confirm. | Apply the reviewed migration the owner holds, before CR-04. | Included with the migration | The owner confirms the fix is live, and access tests cover it. |
| CR-04 | P1 | Moderation | Reporting a review can only fail in production: the `reports` table and `profiles.role` don't exist (API errors `PGRST205`, `42703`). No admin can exist either. | Apply CR-01 to CR-03 first, then the moderation migration the owner holds. Don't use the SQL in the 2026-07-22 plan as it stands. | Included with the migration | In production a user can report a review, and an admin can see and resolve it. |
| CR-05 | P1 | Database | The core schema, policies, triggers and cron job are not in version control, so production can't be rebuilt or reviewed. | Run `supabase db pull` with the owner's login, and commit it as the baseline before applying anything else. It must include the access changes made directly in production on 2027-01-01. | Run the baseline in `run_local.sh` | The full schema builds from an empty database using only this repository. |
| CR-12 | P1 | Android | Build fixed 2027-01-01: Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20, Java 17. Flutter 3.50.4 refused the old Gradle 8.9. Debug and release APKs (arm64) now build. The CI Android build passes (CR-26). Still open: a run on a real device. | Install the APK from the CI run, or a local build, on a phone. | CI Android build | The app installs and runs on a real Android phone; the CI Android build passes. |
| CR-13 | P1 | iOS | Fixed 2027-01-02: the deployment target is 15.0, the minimum in Flutter's own template (it was 12.0). Flutter's build also moved the plugins to Swift Package Manager and the app to the scene lifecycle. Not checked: signed-in screens, and a real iPhone. | Done. CI build moved to CR-27. | Simulator and unsigned release builds on a Mac | An iOS build completes and opens in the simulator. |
| CR-14 | P1 | Auth | The password-reset link can't open the mobile app. Neither `AndroidManifest.xml` nor `Info.plist` declares a link scheme, and `resetPasswordForEmail` sends no `redirectTo`, so the in-app reset screen is unreachable from the email on a phone. | Choose a scheme or domain, add it to both platforms and to Supabase's redirect allow-list, pass `redirectTo`. | Repository test, device check | On a phone, the link in the reset email opens the reset screen. |
| CR-16 | P1 | Release | Android release builds are signed with the debug key (`app/android/app/build.gradle`), so they can't be published. | Create an upload key; keep it out of the repo. | Signed build | A release build is signed with the upload key, and no key is in the repository. |
| CR-17 | P1 | Account | There is no way to delete an account in the app. Apple and Google both require it for apps with sign-up. Also, a user who added a place can't be deleted at all: the backend answers "Database error deleting user", because `places.added_by` still refers to them (AUD-003). | Product decision, then a server-side function and a Profile action. | Database and widget tests | A user can delete their account, including one who added a place, and its data is handled as decided. |
| CR-18 | P2 | Data | Sixteen of 21 seeded places showed sample ratings as if real (e.g. 4.7 from 3,100 reviews); recorded in `docs/redesign/phase-2/README.md`, not re-checked. | Recompute from real reviews. Changes production data, so needs approval. | Migration test | Every rating and count matches the real reviews. |
| CR-19 | P2 | Process | **Done 2027-01-01.** The owner chose `main` only. `CLAUDE.md` and `.claude/settings.json` match, and admins can push directly. The `Analyze & Test` check stays required for everyone else; force-push and deletion stay blocked. | None. | — | Direct pushes to `main` work for the owner. |

### Engineering

| ID | Sev | Module | Problem and evidence | Recommended solution | Done when |
|---|---|---|---|---|---|
| CR-15 | P2 | Tests | No on-device integration tests. Screens are tested as widgets with in-memory repositories. | Once CR-12 is done, one `integration_test` journey (sign in, review, save) against a local Supabase. | The journey passes on an emulator or phone. |
| CR-20 | P2 | Database | **Decided 2027-01-01:** one review per person per place. The owner's QA notes record the database rule as live. The app now says the place is already reviewed instead of blaming the connection. Still open: a check on a phone. | Include the rule in the CR-05 baseline. Editing and an earlier notice are in CR-114. | On a phone, a second review of a place shows the "already reviewed" message. |
| CR-21 | P3 | Leaderboard | Loads every profile and the whole snapshot history (366 rows on 2026-12-27), and does it twice when "my rank" is shown. | Filter snapshots to the latest date; derive my rank from the loaded list. | One query for the latest date only, and none repeated for my rank. |
| CR-22 | P3 | Moderation | Deleting a reported review also deletes its report (`on delete cascade`), so "actioned" is never recorded. | Keep the report with `on delete set null` if an audit trail is wanted. | A report marked "actioned" still exists after its review is deleted. |
| CR-23 | P3 | macOS | The release entitlements lack `com.apple.security.network.client`, so the sandboxed app can't reach the backend. | Add it and check on a Mac. | The macOS release build loads places. |
| CR-24 | P3 | Lints | 61 deprecation notices (`material.dart` moving to `material_ui`) and 33 files not in `dart format` style. Neither fails CI. | One mechanical change each, when no other work is in flight. | No deprecation notices; the CI format check can fail the build. |
| CR-25 | P4 | Maintainability | `place_detail_screen.dart` (1,174 lines) and `write_review_screen.dart` (1,018) are large but tested. | Split only when next changed. | Each screen is split into smaller files, with the tests unchanged and passing. |

### Fixed and verified (2026-12-27)

Each has a test that failed before the fix.

| ID | Sev | Problem | Test |
|---|---|---|---|
| CR-06 | P2 | Signing out offline left the app looking signed in, as did a session ended by the backend. Background token-refresh errors were uncaught. | `supabase_repositories_test`, `session_test` (the error handler itself has no test) |
| CR-07 | P2 | Distances were rounded to whole kilometres, so "2.3 km" showed as "2.0 km" and nearby places tied when sorted. | `regression_test` |
| CR-08 | P2 | "Open now" used the device's time zone instead of Sri Lanka's. | `regression_test` |
| CR-09 | P2 | Saving a place before the saved list loaded hid the earlier saves; a failed save could undo another one. | `regression_test` |
| CR-10 | P3 | A review deleted by a moderator stayed on the place page until restart. | `regression_test` |
| CR-11 | P3 | Leaving Add Place during a location search threw `setState() called after dispose()`. | `regression_test` |

Searching only for wildcard characters (`%`) also no longer sends a query.

### Verified, no action needed

- Repositories, providers and screens are cleanly separated, with one injection point (`repository_providers.dart`).
- No service-role key or other secret in the app; the publishable key is meant to be public.
- Reports, saved places and reviews are scoped to the signed-in user in the client code.
- Controllers, timers and subscriptions in the screens are disposed.
- The photo migrations, their rollbacks and their access rules pass locally. They are not applied to production.
- CI has no deployment step and read-only repository permission.

### Not investigated

Listed by area in the [audit log](AUDIT_LOG.md#coverage-now).

---

## New tasks (CR-26 onwards)

Ideas, added by `/idea`, one block each:

```
#### CR-nn · Title
**Priority · Size · Depends on:** IDs or none
- **Description:**
- **User benefit:**
- **Technical:**
- **Acceptance:**
- **Tests:**
```

Issues found while working are added the same way, without asking the owner, with these lines (rules in [CLAUDE.md](CLAUDE.md#8-audits-issues-and-tests)):

```
#### CR-nn · Title
**Priority · Size · Depends on:** IDs or none
- **Found in:** AUD-nnn. Severity: critical, high, medium or low
- **Evidence:** how it was seen, or the steps to repeat it
- **Expected / actual:**
- **Affected:** files or modules, if known
- **Technical:**
- **Acceptance:**
- **Tests:**
```

#### CR-26 · Task queue, progress file, commands and wider CI
**P1 · M · Depends on:** none
- **Description:** One queue, one progress file, `/idea` and `/continue`, so that any session or account can carry on the work.
- **User benefit:** None directly; no work is lost or repeated between sessions.
- **Technical:** Adds an Android build to CI, pins actions to commits, skips documentation-only pushes, and adds a weekly scan of the locked packages.
- **Acceptance:** The files and commands exist and agree with each other; `ci.yml` and `dependency-scan.yml` both pass on GitHub.
- **Tests:** The first GitHub run after the push.

#### CR-27 · Build iOS in CI
**P2 · S · Depends on:** none
- **Found in:** AUD-005. Severity: medium.
- **Evidence:** `ci.yml` has web and Android builds only.
- **Expected / actual:** Each platform that will be released is built on every push / a change can break iOS unnoticed.
- **Affected:** `.github/workflows/ci.yml`.
- **Technical:** An unsigned build job on a macOS runner, with actions pinned like the others. No signing secrets.
- **Acceptance:** The iOS job passes on GitHub.
- **Tests:** The job itself.

#### CR-28 · Remove the leftover CocoaPods setup
**P3 · S · Depends on:** none
- **Found in:** AUD-005. Severity: low.
- **Evidence:** Each iOS build prints Flutter's warning that the project still has CocoaPods integration.
- **Expected / actual:** One package system / every plugin now comes through Swift Package Manager, and CocoaPods supplies only an empty Flutter pod.
- **Affected:** `app/ios/`.
- **Technical:** Run `pod deintegrate`, then remove the Podfile, its lock file and the Pods includes in `Debug.xcconfig` and `Release.xcconfig`. Update the setup note in `app/README.md`.
- **Acceptance:** Simulator and release builds pass without the warning.
- **Tests:** Both builds, and opening the app in the simulator.

#### CR-29 · Show "Ceylon Review" as the app name on iOS
**P2 · S · Depends on:** none
- **Found in:** AUD-005. Severity: medium.
- **Evidence:** `CFBundleDisplayName` and `CFBundleName` in `app/ios/Runner/Info.plist`.
- **Expected / actual:** "Ceylon Review", as on Android / `ceylonreview.lk`.
- **Affected:** `app/ios/Runner/Info.plist`.
- **Acceptance:** The iOS home screen shows "Ceylon Review".
- **Tests:** Check in the simulator.

#### CR-30 · Audit log and automatic issue registration
**P1 · M · Depends on:** none
- **Description:** `AUDIT_LOG.md` records what was inspected and tested, so that no session repeats it, and every issue found becomes a task without the owner asking.
- **User benefit:** None directly; less repeated work and no lost findings.
- **Technical:** The log, a baseline from the existing records, rules in `CLAUDE.md` section 8, and an audit step in `/continue`.
- **Acceptance:** Every recorded finding has a task, every audit has a stated scope, unchecked areas are listed, and the files agree with each other.
- **Tests:** IDs, dependencies and links checked by script.

#### CR-31 · Investigate: sign-in screen ignored taps once
**P3 · S · Depends on:** none
- **Found in:** AUD-003. Severity: unknown, because it is **not confirmed**.
- **Evidence:** After a long background period and a USB reconnect, the sign-in screen ignored three taps. A restart fixed it. Shorter retests passed, and the test tools may have caused it.
- **Expected / actual:** Taps work after any time in the background / ignored once.
- **Affected:** Unknown; seen on the sign-in screen on Android 15.
- **Acceptance:** Either it is reproduced and the cause is recorded, or three tries by hand after 30 minutes in the background all pass and this is closed as not reproduced.
- **Tests:** By hand on a phone; a regression test if a cause is found.

#### CR-32 · Put the licensed place photos live
**P2 · M · Depends on:** CR-05
- **Found in:** AUD-001 and AUD-003. Severity: medium.
- **Evidence:** The production API returns `PGRST205` for `place_images`. Ella Rock Lookout's photo link points to a file that is no longer in storage.
- **Expected / actual:** Places show licensed photos with credits / the credits page is empty, and Ella Rock Lookout shows "Photo coming soon".
- **Affected:** `supabase/migrations/` and production data. The app already copes when the table is missing.
- **Technical:** Follow `docs/photos/PROPOSAL.md`. Ella Rock Lookout was added by a user, so replacing its photo needs its own approval.
- **Acceptance:** In production the chosen places show their licensed photo and credit, and no place has a broken link.
- **Tests:** `supabase/tests/run_local.sh` first; then the live app.

---

## Product roadmap tasks (CR-100 onwards)

Tasks for the expansion described in [PRODUCT_VISION.md](PRODUCT_VISION.md). Order, milestones and architecture decisions are in [IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md).

- **Size:** S up to a day, M a few days, L one to two weeks, XL longer and must be split before starting. Rough guides, not commitments.
- **Applies to every task, so not repeated:** new text in English, Sinhala and Tamil; loading, empty and error states; `flutter analyze` and `flutter test` pass; each database change has a migration, a rollback and access tests in `supabase/tests/`; nothing reaches production without the owner's approval.

### Phase 1: audit and foundation

CR-01 to CR-05 and CR-12 to CR-19 in the register above belong to this phase and come first.

#### CR-100 · Align documentation and workflow
**P1 · S · Depends on:** CR-19
- **Description:** Make the docs agree with each other and with the app.
- **User benefit:** None directly; fewer mistakes during later work.
- **Technical:** Update the root `README.md`, which described light mode, the old fonts and a Ranks tab, and linked to a different repository name (`ceylonreview.lk`).
- **Database:** None.
- **UI:** None.
- **Backend:** None.
- **Security:** Keep unfixed security details out of this public repository.
- **Acceptance:** No document contradicts another on theme, fonts, branching or backend state.
- **Automated tests:** None.
- **Device tests:** None.

#### CR-101 · Separate test backend
**P0 · M · Depends on:** CR-05
- **Description:** Give development and QA their own backend. Today every build talks to production.
- **User benefit:** Testing can never damage real reviews or memories.
- **Technical:** Read the URL and publishable key from `--dart-define`, replacing the constants in `supabase_config.dart`. Show a visible marker in non-production builds.
- **Database:** Rebuild the schema from the CR-05 baseline plus seed data.
- **UI:** Environment marker in test builds only.
- **Backend:** A second Supabase project, or the local Supabase stack. Check plan limits and cost first.
- **Security:** Test accounts only; never copy production personal data.
- **Acceptance:** A clean checkout runs the whole app against the test backend; release builds fail if no environment is given.
- **Automated tests:** Config parsing; the migration suite runs from an empty database.
- **Device tests:** Install the test build and confirm a posted review appears only in the test backend.

#### CR-102 · Access-rule tests for every table
**P0 · M · Depends on:** CR-01, CR-02, CR-03, CR-05
- **Description:** Extend the existing access tests, which cover only the photo tables, to every table and bucket.
- **User benefit:** Privacy promises are checked on every change.
- **Technical:** Replace the hand-written stub in `stub_supabase.sql` with the CR-05 baseline. Make `run_local.sh` work on macOS: its default PostgreSQL path doesn't exist there, and the system bash 3.2 stops on the empty `as_pg` array (`unbound variable`).
- **Database:** None.
- **UI:** None.
- **Backend:** Test allowed and refused reads and writes as guest, user, other user and admin.
- **Security:** Include column-level rights, not only row policies.
- **Acceptance:** CI fails if any table lacks an access test.
- **Automated tests:** This task is the tests.
- **Device tests:** None.

#### CR-103 · Fix navigation, sign-in and location friction
**P2 · S · Depends on:** none
- **Description:** Five small defects from the 2027-01-01 device audit: Search opens without the keyboard; Back on a secondary tab leaves the app; location is requested at launch with no explanation; the sign-in button says "Explore"; accounts without a name get no prompt for one.
- **User benefit:** The app behaves as people expect from the first minute.
- **Technical:** Handle Back in `AppShell`; make `locationProvider` ask only on a user action; check Search autofocus during the route animation.
- **Database:** None.
- **UI:** Button label, location explanation, display-name prompt.
- **Backend:** None.
- **Security:** Never derive a public name from private account data.
- **Acceptance:** Each of the five no longer reproduces on the audit device.
- **Automated tests:** One widget test per defect in `regression_test.dart`.
- **Device tests:** Repeat audit steps T09 and T26; fresh install shows no location prompt before a location action.

### Phase 2: universal entities and reviews

#### CR-110 · Entity model
**P0 · L · Depends on:** CR-101, CR-102
- **Description:** Introduce `entities` as the thing people review. A place becomes one kind of entity.
- **User benefit:** Makes products, services and experiences reviewable.
- **Technical:** Add first, switch the app, remove old columns later, so installed versions keep working. Keep the current text IDs, so every existing link still resolves.
- **Database:** `entities` (id, kind, name, description, category, status, created_by, rating, review_count) and `place_details` (location, district, hours, price level). Point reviews and favourites at entities and backfill.
- **UI:** None visible.
- **Backend:** Move the rating trigger to entities; keep a compatible `places` read path until old versions are gone.
- **Security:** Creators may edit descriptive fields only, never rating, count, status or owner.
- **Acceptance:** All existing places, reviews and favourites are unchanged after migration and after rollback.
- **Automated tests:** Row counts and checksums before and after; rollback; access tests.
- **Device tests:** The previous app build still browses places against the migrated test backend.

#### CR-111 · Product, service and experience details
**P1 · M · Depends on:** CR-110, CR-120
- **Description:** Store what matters for things that aren't places, such as brand, model or author.
- **User benefit:** A laptop shows laptop facts, not opening hours.
- **Technical:** Common fields as columns; category-specific fields as validated JSON described by the category.
- **Database:** `product_details` and `service_details`; an attribute definition per category.
- **UI:** Detail page sections chosen by kind.
- **Backend:** Reject attributes the category doesn't define.
- **Security:** Limit attribute size and number.
- **Acceptance:** One phone, one book and one service can be stored and shown without code specific to them.
- **Automated tests:** Attribute validation; detail page per kind.
- **Device tests:** Open each kind at 360 px width in all three languages.

#### CR-112 · App support for any entity
**P1 · L · Depends on:** CR-110
- **Description:** Replace place-only assumptions in models, repositories and screens.
- **User benefit:** One consistent experience for everything reviewable.
- **Technical:** Add an `Entity` model and repository; keep `Place` as the location-bearing form. Load lists in pages: `fetchAll()` currently downloads every place for Home, Profile and the review picker. Split the two large screens when touched (CR-25).
- **Database:** None.
- **UI:** Detail, card, search and saved screens handle entities without a location.
- **Backend:** Keyset pagination.
- **Security:** None new.
- **Acceptance:** No screen needs coordinates unless the entity is a place; Home loads at most one page per section.
- **Automated tests:** Repository tests over mocked HTTP; existing screen tests still pass.
- **Device tests:** Scroll a 1,000-entity test catalogue without stalls.

#### CR-113 · Richer review content
**P1 · M · Depends on:** CR-110
- **Description:** Add date of experience, price paid, pros and cons to reviews.
- **User benefit:** Readers can judge whether a review is recent and relevant.
- **Technical:** All optional. Store money as an integer amount plus currency.
- **Database:** New nullable columns on `reviews`, with length and range checks.
- **UI:** An "Add details" section, collapsed by default; shown on the review card.
- **Backend:** Refuse future dates.
- **Security:** Apply the same limits in the database as in the form.
- **Acceptance:** A basic review still needs only a rating and a sentence.
- **Automated tests:** Checks at limits; form and card tests.
- **Device tests:** Date picker and number keyboard on Android and iOS.

#### CR-114 · Edit and delete your own review
**P1 · M · Depends on:** CR-20, CR-102
- **Description:** Owners can change or remove their reviews. The app offers no such action today.
- **User benefit:** People stay in control of what they said.
- **Technical:** Reuse the write screen in edit mode. Deleting also removes its media.
- **Database:** `updated_at` on reviews; an edit-history table readable by moderators.
- **UI:** Menu on your own review; "Edited" label; delete confirmation. Choosing a place you've already reviewed offers "Edit your review" before any writing starts.
- **Backend:** Owner-only update and delete; ratings and points recalculate.
- **Security:** Author, entity and creation date can't be changed by an edit.
- **Acceptance:** Another user can't edit or delete the review through the API.
- **Automated tests:** Access tests; rating recalculation; edit flow; already-reviewed place opens the edit flow.
- **Device tests:** Edit and delete with photos attached; check the place rating updates.

#### CR-115 · Review visibility enforced by the database
**P0 · L · Depends on:** CR-102, CR-110
- **Description:** Add public and private visibility to reviews, enforced in the database.
- **User benefit:** A private note about a bad meal is really private.
- **Technical:** Replace the current "everyone can read reviews" policy; adding a second policy would not restrict it, because permissive policies combine with OR.
- **Database:** `visibility` column, default public for existing rows; partial index on public reviews.
- **UI:** None (CR-116).
- **Backend:** Ratings, counts, points, trending, leaderboards, search and reports use public reviews only.
- **Security:** No private review may leak through counts, rating changes, exports, error messages or media links.
- **Acceptance:** A private review changes nothing any other account or guest can observe.
- **Automated tests:** Read every endpoint as owner, other user, guest and admin; public-private-public round trip recalculates correctly.
- **Device tests:** Two phones, two accounts: the second never sees the private review.

#### CR-116 · Visibility controls in the app
**P0 · M · Depends on:** CR-115, CR-130
- **Description:** Let people choose and change who sees a review.
- **User benefit:** Clear, confident control.
- **Technical:** Carry visibility through the submit flow; refresh the affected lists on change. Changing the audience is its own action, separate from editing the text (CR-114).
- **Database:** None.
- **UI:** "Everyone" or "Only me" beside Post; lock badge on private reviews; a Private filter in Your reviews; a confirmation when going from private to public.
- **Backend:** None beyond CR-115.
- **Security:** If visibility can't be saved, the post fails; it never falls back to public.
- **Acceptance:** The chosen audience is visible before posting and on the posted review.
- **Automated tests:** Widget tests for both choices and the failure case.
- **Device tests:** Switch both ways, with photos; check in a second account.

#### CR-117 · Share with selected people
**P2 · L · Depends on:** CR-115, CR-116, CR-190
- **Description:** Share a review with named people only.
- **User benefit:** Recommend something to family without publishing it.
- **Technical:** People must accept a connection first. No lookup by email or phone.
- **Database:** `connections` and `review_audience`.
- **UI:** People picker; "Shared with 3" label; remove access.
- **Backend:** Visibility check includes the audience; blocking ends access.
- **Security:** Avoid recursive policies; access ends at once when removed; the audience list is visible to the owner only.
- **Acceptance:** Only listed people can read it, and removal takes effect on their next request.
- **Automated tests:** Access tests for listed, unlisted, removed and blocked users.
- **Device tests:** Three accounts: owner, listed, unlisted.

#### CR-118 · Add anything, without duplicates
**P1 · L · Depends on:** CR-111, CR-112, CR-122
- **Description:** Extend Add Place to products, services and experiences.
- **User benefit:** Review something even if nobody has added it yet.
- **Technical:** Generalise `add_place_controller.dart`; ask only for what the kind needs.
- **Database:** Normalised name and similarity index.
- **UI:** Choose kind, name, category; "Is it one of these?" before creating.
- **Backend:** Similar-name check, plus distance for places.
- **Security:** Creation rate limit; new entries can be reported.
- **Acceptance:** Adding an existing place under a small spelling change offers the existing one first.
- **Automated tests:** Duplicate matching in three scripts; flow per kind.
- **Device tests:** Add a product in under a minute on a phone.

#### CR-119 · Category-specific ratings
**P3 · M · Depends on:** CR-111, CR-113
- **Description:** Optional extra scores, such as battery for phones or cleanliness for hotels.
- **User benefit:** Better comparison within a category.
- **Technical:** Criteria belong to the category; the overall star rating stays required.
- **Database:** `rating_criteria` and `review_scores`.
- **UI:** Extra star rows under "Add details"; averages on the detail page.
- **Backend:** Averages from public reviews only.
- **Security:** Scores follow the review's visibility.
- **Acceptance:** Categories without criteria look exactly as before.
- **Automated tests:** Aggregation; criteria changes don't break old reviews.
- **Device tests:** Large text at 360 px.

### Phase 3: dynamic categories

#### CR-120 · Category tables
**P1 · L · Depends on:** CR-101, CR-110
- **Description:** Move categories from a fixed database enum to managed data.
- **User benefit:** New kinds of things get a proper home.
- **Technical:** Keep the six current names as IDs so nothing breaks.
- **Database:** `categories` (parent, names in three languages, icon, palette, status, merged_into) and `category_aliases`. At most two levels. Backfill from `place_category`.
- **UI:** None.
- **Backend:** Following `merged_into` always reaches one active category; cycles are refused.
- **Security:** Everyone reads active categories; only admins write.
- **Acceptance:** Every entity has exactly one active category after migration.
- **Automated tests:** Backfill, cycle prevention, merge resolution, rollback.
- **Device tests:** None.

#### CR-121 · App reads categories from the backend
**P1 · L · Depends on:** CR-120
- **Description:** Replace the `PlaceCategory` enum, used in 26 files, with loaded categories.
- **User benefit:** New categories appear without an app update.
- **Technical:** Cache the list and ship the current six as a fallback. Map unknown icons and palettes to a safe default; `values.byName` currently throws on an unknown category.
- **Database:** None.
- **UI:** Category rail for a longer list; subcategory chips; the themed cross-fade stays.
- **Backend:** None.
- **Security:** None.
- **Acceptance:** A category added in the test backend shows up, themed and named, without a rebuild.
- **Automated tests:** Unknown category, icon and palette; existing theme and overflow tests.
- **Device tests:** Browse offline after one online launch.

#### CR-122 · Category suggestions
**P1 · M · Depends on:** CR-120
- **Description:** Suggest an existing category from what someone types, and offer a proposal only when none fits.
- **User benefit:** No hunting through lists.
- **Technical:** Start with aliases and text similarity. Add a language model only if measured results are poor.
- **Database:** `category_proposals`; an entity awaiting one sits in the closest parent.
- **UI:** Top three suggestions, browse all, or "Suggest a category".
- **Backend:** One suggestion function; proposals matching an existing name or alias are refused with that match.
- **Security:** Limit proposals per user; proposals are never public.
- **Acceptance:** "Resturant", "restaurants" and the Sinhala and Tamil words all lead to Food.
- **Automated tests:** A fixed list of spellings and expected categories in three languages.
- **Device tests:** Suggest and propose using Sinhala and Tamil keyboards.

#### CR-123 · Category management for admins
**P1 · L · Depends on:** CR-04, CR-121, CR-122
- **Description:** Review proposals; merge, rename or deactivate categories.
- **User benefit:** Categories stay tidy and searchable.
- **Technical:** Reuse the Moderation screen's pattern. Merging moves entities and keeps the old name as an alias.
- **Database:** `category_changes` log.
- **UI:** Proposal queue and category editor, admins only.
- **Backend:** Each action is one transaction; a category in use can't be deleted.
- **Security:** Admin checked in the database; every action logged.
- **Acceptance:** After a merge, search, browse and old links all lead to the surviving category.
- **Automated tests:** Merge with entities and children; refused for non-admins.
- **Device tests:** Approve a proposal and see it in another account.

### Phase 4: photos and video

#### CR-130 · Media records and private storage
**P0 · L · Depends on:** CR-102, CR-115
- **Description:** Give each file a record, and keep private files out of the public bucket.
- **User benefit:** Photos on private reviews and memories are private too.
- **Technical:** Today `place-photos` is public, so anyone holding a link can open the file. Private files need their own bucket and short-lived signed links.
- **Database:** `media` (owner, parent, kind, size, state), replacing `reviews.photo_urls` after a backfill.
- **UI:** None.
- **Backend:** Changing visibility moves the files; storage rules follow the parent's visibility.
- **Security:** Signed links expire; file type and size are limited by the bucket. Copies already cached from a public link can't be recalled, and the app must say so.
- **Acceptance:** After a review becomes private, its old public link stops working once caches expire.
- **Automated tests:** Storage access tests for each visibility; interrupted move recovers.
- **Device tests:** Open a private photo's link in a signed-out browser: refused.

#### CR-131 · Better photo upload
**P1 · M · Depends on:** CR-130
- **Description:** Choose several photos at once, see progress, retry failures. Today it is one at a time, three at most, with a spinner.
- **User benefit:** Sharing photos works on a slow connection.
- **Technical:** Upload in parallel with a small limit; make a thumbnail; verify that location data is removed.
- **Database:** None beyond CR-130.
- **UI:** Multi-select, reorder, per-photo progress and retry.
- **Backend:** Raise the limit from three to ten; enforce it in the database.
- **Security:** Strip embedded location and device data before upload.
- **Acceptance:** Losing the connection midway keeps the text and finished photos.
- **Automated tests:** Partial failure and retry; metadata removal on a sample file.
- **Device tests:** Ten photos on throttled mobile data; permission denied; HEIC photos on iPhone.

#### CR-132 · Media gallery
**P2 · M · Depends on:** CR-130, CR-112
- **Description:** One gallery per entity from all public reviews.
- **User benefit:** See what a place or product really looks like.
- **Technical:** Extend the existing photo collage and viewer; load in pages; decode at display size.
- **Database:** Index on media by entity.
- **UI:** Grid, full-screen viewer, link to the source review, report action.
- **Backend:** Public media only.
- **Security:** Private and hidden media never appear.
- **Acceptance:** 200 photos scroll smoothly; each opens its review.
- **Automated tests:** Paging, hidden media excluded.
- **Device tests:** Memory and scrolling in a profile build.

#### CR-133 · Video cost and technology test
**P2 · S · Depends on:** CR-130
- **Description:** Decide whether and how to offer video, using measurements.
- **User benefit:** Avoids a feature that is slow or has to be withdrawn.
- **Technical:** Compare compressing on the phone with Supabase Storage against a dedicated video service. Measure size, time, battery and playback start.
- **Database:** None.
- **UI:** Throwaway prototype.
- **Backend:** Test backend only.
- **Security:** None.
- **Acceptance:** A written decision with measured file sizes and monthly cost at 100, 1,000 and 10,000 active users.
- **Automated tests:** None.
- **Device tests:** One low-end Android phone, the Galaxy S21 Ultra and one iPhone.

#### CR-134 · Video on reviews
**P3 · XL · Depends on:** CR-131, CR-133, CR-191
- **Description:** Short video clips on reviews. Split into smaller tasks after CR-133.
- **User benefit:** Shows atmosphere that photos can't.
- **Technical:** Proposed limits: one clip, 30 seconds, 720p. No autoplay on mobile data.
- **Database:** Duration and poster image on `media`.
- **UI:** Trim, preview, progress, poster, player.
- **Backend:** Remote on/off switch; per-user quota.
- **Security:** Held for review until moderation capacity is proven.
- **Acceptance:** Limits are enforced on the server; the switch turns video off without an app update.
- **Automated tests:** Limits, quota, switch.
- **Device tests:** Record, upload in the background and play on the CR-133 devices.

#### CR-135 · Media clean-up
**P2 · M · Depends on:** CR-130
- **Description:** Remove files nobody references.
- **User benefit:** Deleted means deleted.
- **Technical:** A scheduled job; files go through the storage API because deleting only the database row leaves the file.
- **Database:** Deletion queue.
- **UI:** None.
- **Backend:** Grace period for unfinished uploads; retries; a report of what was removed.
- **Security:** Runs with server rights, never from the app.
- **Acceptance:** Deleting a review or account leaves no files after the grace period.
- **Automated tests:** Orphan, in-progress and referenced files.
- **Device tests:** None.

### Phase 5: search and discovery

#### CR-140 · Full search on the server
**P1 · L · Depends on:** CR-110, CR-120
- **Description:** Search names, categories, brands and descriptions. Today it matches only name and district.
- **User benefit:** Find almost anything, even misspelled.
- **Technical:** PostgreSQL full-text search plus similarity. No separate search service until measurements show a need.
- **Database:** Search column and indexes; the `simple` configuration, which suits Sinhala and Tamil because it does no English word-stemming.
- **UI:** None (CR-142).
- **Backend:** One ranked, paged search function that runs with the caller's rights.
- **Security:** Private and hidden content excluded; query length limited.
- **Acceptance:** The agreed list of test queries finds the expected result in the top three; p95 under 300 ms on 100,000 test entities.
- **Automated tests:** Query list in three languages; access; speed check.
- **Device tests:** Search on mobile data.

#### CR-141 · Search suggestions and history
**P2 · M · Depends on:** CR-140
- **Description:** Suggest as you type; remember recent searches across restarts.
- **User benefit:** Fewer taps.
- **Technical:** Recent searches are deliberately in memory only today; this changes that, stored on the device only.
- **Database:** None.
- **UI:** Suggestions grouped by entity and category; clear history.
- **Backend:** Lightweight prefix search.
- **Security:** History stays on the device and clears on sign-out.
- **Acceptance:** Suggestions appear within 300 ms of pausing; clearing works.
- **Automated tests:** Debounce, ordering, clearing on sign-out.
- **Device tests:** Sinhala and Tamil keyboards.

#### CR-142 · Filters, sorting and result cards
**P1 · M · Depends on:** CR-112, CR-140
- **Description:** Filter and sort everywhere by category, rating, price, distance and recency.
- **User benefit:** Narrow thousands of results quickly.
- **Technical:** Move filtering from the phone to the server. Fixes the audit finding that Home filters have no visible effect.
- **Database:** Supporting indexes.
- **UI:** Cards show name, category, rating, count, photo, place or price, and one helpful review.
- **Backend:** Filters as search parameters.
- **Security:** None new.
- **Acceptance:** Every filter visibly changes the results, and the count is right.
- **Automated tests:** Each filter and combination; existing filter tests.
- **Device tests:** Filter sheet in Tamil at 1.3 text size.

#### CR-143 · Similar places and products
**P3 · M · Depends on:** CR-140
- **Description:** Suggest related entities on the detail page.
- **User benefit:** Discover alternatives.
- **Technical:** Same category, then shared attributes, price and distance. No machine learning.
- **Database:** None.
- **UI:** A horizontal row on the detail page.
- **Backend:** One query with a limit.
- **Security:** Public data only; promoted items don't appear here.
- **Acceptance:** Never shows itself or an inactive item; hides when empty.
- **Automated tests:** Ranking and exclusions.
- **Device tests:** None beyond a smoke check.

#### CR-144 · Compare products
**P3 · M · Depends on:** CR-111, CR-119
- **Description:** Compare up to three items of the same category.
- **User benefit:** Decide between two phones on one screen.
- **Technical:** Built from category attributes and criteria.
- **Database:** None.
- **UI:** Comparison tray and table that fits a phone.
- **Backend:** Batch fetch.
- **Security:** Public data only.
- **Acceptance:** Missing values show as unknown, never as zero.
- **Automated tests:** Mixed and missing attributes; overflow tests.
- **Device tests:** Three items at 360 px and in landscape.

#### CR-145 · Real trending
**P3 · M · Depends on:** CR-140, CR-170
- **Description:** Calculate trending items and searches. "Trending This Week" is a hand-set flag today.
- **User benefit:** Shows what people actually care about now.
- **Technical:** Recent activity with time decay, refreshed on a schedule.
- **Database:** Daily totals, no per-person search log.
- **UI:** Trending searches on the empty search screen.
- **Backend:** Scheduled job; minimum number of different people before anything shows.
- **Security:** Only searches made by many people appear, so nobody's query is exposed.
- **Acceptance:** One person repeating an action can't make something trend.
- **Automated tests:** Threshold, decay, abuse case.
- **Device tests:** None.

### Phase 6: map and nearby

#### CR-150 · Map and geocoding provider
**P1 · S · Depends on:** none
- **Description:** Choose services that permit the expected traffic. The app uses OpenStreetMap's public tile and geocoding servers.
- **User benefit:** Maps don't suddenly stop.
- **Technical:** The geocoding policy forbids autocomplete, caps use at one request a second, discourages app traffic, and asks that apps can switch service without an update. Compare providers on terms, price and Sri Lanka coverage.
- **Progress:** Providers compared 2027-01-02 in [docs/MAP_PROVIDERS.md](docs/MAP_PROVIDERS.md); Geoapify is recommended. Not built yet: the remote setting, the search proxy, and replacing the personal contact address. The app searches only on request, so it doesn't break the autocomplete rule.
- **Database:** One public-read settings table, which needs approval to apply.
- **UI:** Attribution per provider.
- **Backend:** Remote setting for the provider; a caching proxy for geocoding.
- **Security:** Keep paid keys on the server; replace the personal contact address in the request header with a role address.
- **Acceptance:** A written decision; the provider can be changed without an app update.
- **Automated tests:** Setting fallback; attribution present.
- **Device tests:** Island and street views; address search.

#### CR-151 · Nearby search
**P2 · M · Depends on:** CR-110, CR-150
- **Description:** Find the nearest places on the server. Distance is now worked out on the phone over the full list.
- **User benefit:** "Near me" stays fast as the catalogue grows.
- **Technical:** PostGIS with a spatial index.
- **Database:** Location column and index on `place_details`.
- **UI:** Radius choice; clear state when location is off.
- **Backend:** Nearby function combined with the CR-140 filters.
- **Security:** Don't store or log the person's position.
- **Acceptance:** Order matches true distance; p95 under 300 ms on 100,000 places.
- **Automated tests:** Known distances; location never written.
- **Device tests:** Location allowed, approximate, denied and off.

#### CR-152 · Map at scale
**P2 · M · Depends on:** CR-151
- **Description:** Group pins and load only the visible area.
- **User benefit:** A readable map in busy cities.
- **Technical:** Load on map idle; cluster on the phone.
- **Database:** None.
- **UI:** Cluster pins, "Search this area", list synced to the map.
- **Backend:** Bounding-box query with a limit.
- **Security:** None new.
- **Acceptance:** 5,000 places in view stay responsive.
- **Automated tests:** Clustering; bounding-box edges.
- **Device tests:** Pan and zoom in a profile build on a mid-range phone.

### Phase 7: personal memory and reminders

#### CR-160 · Private memory storage
**P1 · M · Depends on:** CR-101, CR-102
- **Description:** A separate, owner-only store for personal memories.
- **User benefit:** A safe place for things you don't want to forget.
- **Technical:** Kept apart from reviews, so no review query can ever return a memory. A memory may link to an entity.
- **Database:** `memories` (owner, text, kind, linked entity, dates) and `memory_reminders`.
- **UI:** None.
- **Backend:** Owner-only rules with no admin exception.
- **Security:** No sharing path at all. Other users and in-app admins can't read memories, but whoever runs the database technically can; the privacy text must say so.
- **Acceptance:** Every non-owner request, including admin, returns nothing.
- **Automated tests:** Access tests for all roles; account deletion removes everything.
- **Device tests:** None.

#### CR-161 · Quick capture
**P1 · L · Depends on:** CR-160, CR-201
- **Description:** Save a memory in a few seconds, then find it again.
- **User benefit:** Write it down before it's gone.
- **Technical:** One text field is enough; everything else is optional. Save on the phone first, then sync.
- **Database:** None.
- **UI:** Capture sheet, list, detail, edit, delete with undo.
- **Backend:** Client-made IDs so a retry can't create duplicates.
- **Security:** Lock icon and "Only you" label; hide the content in the app switcher.
- **Acceptance:** From app open to saved in three taps plus typing.
- **Automated tests:** Create, edit, delete, undo, retry without duplicates.
- **Device tests:** One-handed capture; app killed while saving.

#### CR-162 · Reminders
**P1 · L · Depends on:** CR-161
- **Description:** One-off and repeating reminders.
- **User benefit:** Birthdays and promises arrive on time.
- **Technical:** Scheduled on the phone, so they work offline and never pass through a push service. Needs a local-notification package. iOS keeps only 64 pending, so schedule the nearest and top up. Reschedule after restart, update and time-zone change.
- **Database:** Repeat rule and time zone on `memory_reminders`.
- **UI:** Date and time, repeat, snooze, done; a plain explanation before asking permission; a visible warning if notifications are off.
- **Backend:** Sync only.
- **Security:** Lock-screen text hidden by default.
- **Acceptance:** In a 7-day test on each device, every reminder fires within a minute, or the app has warned that the phone prevents it.
- **Automated tests:** Repeat rules, 29 February, month ends, time zones, the 64 limit.
- **Device tests:** Galaxy S21 Ultra and an iPhone: restart, battery saver, app closed, permission denied then allowed.

#### CR-163 · Organise and search memories
**P2 · M · Depends on:** CR-161
- **Description:** Tags, people, collections and search.
- **User benefit:** "What did she say she wanted?" has an answer.
- **Technical:** People are private labels, not accounts or phone contacts.
- **Database:** `memory_tags`, `memory_people`, `memory_collections`.
- **UI:** Chips, a page per person, search field.
- **Backend:** Owner-only search, separate from public search.
- **Security:** No contact-book access; names never matched to users.
- **Acceptance:** A memory is findable by word, tag or person.
- **Automated tests:** Search in three scripts; access.
- **Device tests:** 1,000 memories on a mid-range phone.

#### CR-164 · Memory photos and files
**P2 · M · Depends on:** CR-130, CR-131, CR-161
- **Description:** Attach photos and small files.
- **User benefit:** Remember the exact product or receipt.
- **Technical:** Reuse the upload pipeline and private bucket.
- **Database:** Memory as a parent type for `media`.
- **UI:** Attach, preview, remove.
- **Backend:** Per-user storage quota.
- **Security:** Private bucket always, signed links only.
- **Acceptance:** No attachment is reachable without the owner's session.
- **Automated tests:** Storage access; quota.
- **Device tests:** Attach from camera and gallery; view offline after first load.

#### CR-165 · Calendar view
**P2 · M · Depends on:** CR-162
- **Description:** See memories and reminders by month and day.
- **User benefit:** The month ahead at a glance.
- **Technical:** In-app only; no access to the phone's calendar.
- **Database:** None.
- **UI:** Month grid with markers, day list, add from a day.
- **Backend:** Date-range query.
- **Security:** None new.
- **Acceptance:** Repeating reminders appear on every correct day.
- **Automated tests:** Repeat expansion; month boundaries; three locales.
- **Device tests:** Large text and TalkBack.

#### CR-166 · Memories offline
**P2 · L · Depends on:** CR-161
- **Description:** Read, add and edit without a connection.
- **User benefit:** Works in a shop basement or on a hill.
- **Technical:** Local database with a sync queue; the latest edit wins and the older version is kept.
- **Database:** Update time and deletion marker.
- **UI:** Small "not synced yet" marker.
- **Backend:** Fetch changes since last sync.
- **Security:** Encrypt the local database, clear it on sign-out, exclude it from phone backup.
- **Acceptance:** A day offline on two devices syncs without losing text.
- **Automated tests:** Conflict, deletion, interrupted sync, sign-out wipe.
- **Device tests:** Airplane mode across two devices.

#### CR-167 · Location reminders
**P3 · L · Depends on:** CR-162
- **Description:** Remind me when I'm near a place.
- **User benefit:** "Buy this when you pass the shop."
- **Technical:** Needs background location, which both stores review closely, and iOS limits an app to 20 watched areas.
- **Database:** Area on `memory_reminders`.
- **UI:** Explain before asking; off by default.
- **Backend:** None; positions stay on the phone.
- **Security:** Never upload background positions.
- **Acceptance:** Fires within about 200 m in a field test, and the rest of the app works if refused.
- **Automated tests:** Area selection when over the limit.
- **Device tests:** Real walks on both platforms; battery use over a day.

### Phase 8: community and leaderboards

#### CR-170 · Helpful votes
**P1 · M · Depends on:** CR-102, CR-115
- **Description:** Mark someone's public review as helpful.
- **User benefit:** The best reviews rise.
- **Technical:** Optimistic update like favourites.
- **Database:** `review_votes`, one per person per review.
- **UI:** Helpful button with count; sort reviews by helpful or newest.
- **Backend:** Count kept by trigger.
- **Security:** No voting on your own review; who voted is not public.
- **Acceptance:** A second vote by the same person never counts.
- **Automated tests:** Self-vote, duplicate, vote on private review: all refused.
- **Device tests:** Vote, restart, check it is kept.

#### CR-171 · Quality-based points
**P1 · L · Depends on:** CR-20, CR-170, CR-192
- **Description:** Replace "10 points per review" with points for usefulness.
- **User benefit:** Recognition goes to helpful people, not frequent posters.
- **Technical:** Proposed: a small amount per qualifying review with a daily cap, more for helpful votes, diminishing for repeats. Agree the numbers before building.
- **Database:** `point_events` ledger; profile points become a total of it.
- **UI:** "How points work" page.
- **Backend:** Reversed when a review is removed or made private.
- **Security:** Only the server writes points; mutual voting rings are discounted.
- **Acceptance:** 50 thin reviews score less than 5 helpful ones in the agreed test case.
- **Automated tests:** Scoring scenarios; reversal; total equals ledger.
- **Device tests:** Post and check points and rank.

#### CR-172 · More leaderboards
**P2 · L · Depends on:** CR-21, CR-120, CR-171
- **Description:** Weekly, monthly, all-time, by category and by district.
- **User benefit:** New contributors have a fair chance.
- **Technical:** Calculate on the server; page the list. Weeks follow Sri Lanka time.
- **Database:** Period totals from `point_events`.
- **UI:** Period and scope switch on the existing screen.
- **Backend:** Scheduled refresh; hide a board with too few people.
- **Security:** People can opt out of rankings.
- **Acceptance:** Totals match the ledger at week and month boundaries.
- **Automated tests:** Boundaries, ties, opt-out.
- **Device tests:** Switch boards in three languages.

#### CR-173 · Contributor profiles and badges
**P2 · M · Depends on:** CR-171, CR-190
- **Description:** A public page per contributor with badges.
- **User benefit:** Know whose opinion you're reading.
- **Technical:** Author names come from the profile, replacing the copy stored on each review.
- **Database:** `public_profiles` view; `badges`.
- **UI:** Profile page from a review or leaderboard row; avatar and short bio.
- **Backend:** Badges awarded by rule.
- **Security:** Only chosen fields are public; never email or private counts.
- **Acceptance:** A name change shows everywhere; private reviews aren't counted.
- **Automated tests:** View exposes exactly the allowed fields.
- **Device tests:** Open from review and leaderboard; block from the profile.

#### CR-174 · Verified visits
**P3 · M · Depends on:** CR-151, CR-171
- **Description:** Optional "Visited" mark when someone reviews at the location.
- **User benefit:** Extra trust in a review.
- **Technical:** Location can be faked, so call it a signal, not proof. Purchase checks need partner data and are out of scope.
- **Database:** Mark only, no coordinates.
- **UI:** Opt-in check when reviewing; badge with an explanation.
- **Backend:** One-time distance check.
- **Security:** Position discarded after the check.
- **Acceptance:** Refusing has no downside and is not shown.
- **Automated tests:** Distance limits; no coordinates stored.
- **Device tests:** At a real place and away from it.

### Phase 9: business profiles and monetisation

#### CR-180 · Business profiles
**P2 · L · Depends on:** CR-112, CR-191
- **Description:** A page for a business, linked to the places and services it runs.
- **User benefit:** Find the camping guide from the campsite's page.
- **Technical:** A business is an account-owned record, not a review target; people review its places and services.
- **Database:** `businesses`, `business_entities`, `business_members`.
- **UI:** Business page; "Run by" and "Related services" on entity pages.
- **Backend:** Draft, active, suspended states.
- **Security:** Members can't change ratings, reviews or ranking.
- **Acceptance:** A guide with no premises can have a page and be found from a campsite.
- **Automated tests:** Access per role; no write path to ratings.
- **Device tests:** Create and view a page in two accounts.

#### CR-181 · Claims and verification
**P2 · L · Depends on:** CR-180
- **Description:** Prove you run a business before managing its page.
- **User benefit:** No impostors.
- **Technical:** Manual review first.
- **Database:** `business_claims` with evidence kept private.
- **UI:** Claim form, status, admin queue.
- **Backend:** One verified owner; dispute and transfer path.
- **Security:** Evidence readable by reviewers only and deleted after a set period.
- **Acceptance:** An unverified claimant can change nothing.
- **Automated tests:** State changes; competing claims; evidence access.
- **Device tests:** Submit a claim with a photo; approve from an admin account.

#### CR-182 · Listings and owner replies
**P2 · M · Depends on:** CR-111, CR-181
- **Description:** Verified owners list services and reply to reviews.
- **User benefit:** Current information, and both sides heard.
- **Technical:** One public reply per review.
- **Database:** `review_replies`; listings are entities.
- **UI:** Reply under the review, labelled as the owner.
- **Backend:** Owners may report a review but can't hide or delete it.
- **Security:** Replies are moderated like reviews; private reviews are never shown to owners.
- **Acceptance:** Owners can't review their own business.
- **Automated tests:** Self-review refused; reply access.
- **Device tests:** Reply and see it from a customer account.

#### CR-183 · Business insights
**P3 · M · Depends on:** CR-181
- **Description:** Views, saves, direction taps and rating trend.
- **User benefit:** Owners learn what to improve.
- **Technical:** Daily totals only.
- **Database:** `entity_daily_stats`.
- **UI:** Simple charts for 7, 30 and 90 days.
- **Backend:** Hide figures below a minimum number of people.
- **Security:** No visitor identities; private reviews and memories are never counted, even in totals.
- **Acceptance:** No figure can be traced to one person.
- **Automated tests:** Threshold; access limited to members.
- **Device tests:** View with large text.

#### CR-184 · Labelled promotions
**P3 · XL · Depends on:** CR-181, CR-183, CR-193, CR-194
- **Description:** Paid visibility, always labelled. Split before starting.
- **User benefit:** Local businesses get noticed, and users always know what's paid.
- **Technical:** Start with manual invoicing to test demand before building payments. Check store payment rules and advertising law, including alcohol, first.
- **Database:** `campaigns` and daily totals.
- **UI:** "Promoted" label in three languages, separate slots, "Why am I seeing this?"
- **Backend:** Promotion never affects rating, review order or organic rank.
- **Security:** No targeting from memories, private reviews or precise location.
- **Acceptance:** Organic results are identical with promotions on and off.
- **Automated tests:** That comparison; label always present.
- **Device tests:** Label readable at 360 px and by TalkBack.

### Phase 10: trust, safety and moderation

CR-04 (reporting doesn't work in production), CR-17 (account deletion) and CR-22 (report history) in the register belong here and aren't repeated.

#### CR-190 · Report anything, block anyone
**P0 · M · Depends on:** CR-04
- **Description:** Extend reporting from reviews to entities, photos, profiles and businesses; add blocking.
- **User benefit:** Get away from abuse at once.
- **Technical:** Apps with user content are expected by the stores to offer both.
- **Database:** Report target type; `blocks`.
- **UI:** Report and block in every content menu; manage blocked people in settings.
- **Backend:** Blocked people's content is filtered in the database.
- **Security:** The blocked person isn't told; one open report per person per item.
- **Acceptance:** After blocking, neither person sees the other's content while signed in.
- **Automated tests:** Each target; block in both directions.
- **Device tests:** Two accounts: report, block, unblock.

#### CR-191 · Moderation queue and audit log
**P1 · L · Depends on:** CR-22, CR-190
- **Description:** A full work queue for moderators, with every decision recorded.
- **User benefit:** Reports are handled fairly and consistently.
- **Technical:** Today's screen shows only the review's ID and can only delete or dismiss.
- **Database:** `moderation_actions` (append-only); hidden state on content; moderator role.
- **UI:** Reported content in context, filters, hide, restore, warn, suspend; notice and appeal for the author.
- **Backend:** Hide first, delete later; each action and its log entry in one transaction.
- **Security:** Moderators can't edit the log or see memories and private reviews.
- **Acceptance:** Every action can be traced and undone.
- **Automated tests:** Role access; log can't be changed; hidden content disappears everywhere.
- **Device tests:** Handle one report of each type.

#### CR-192 · Rate limits and duplicate reviews
**P1 · M · Depends on:** CR-20, CR-102
- **Description:** Limit how fast people can post, vote, report and propose.
- **User benefit:** Less spam.
- **Technical:** Enforced in the database, since the app can be bypassed. Stricter for new accounts.
- **Database:** Limits table; the one-review rule from CR-20.
- **UI:** Friendly "try again later" message.
- **Backend:** Check before insert.
- **Security:** Review sign-up and sign-in limits; consider a bot check at sign-up.
- **Acceptance:** A script can't exceed the limits through the API.
- **Automated tests:** At and over each limit; window reset.
- **Device tests:** Hit one limit and read the message in each language.

#### CR-193 · Fake review signals
**P2 · L · Depends on:** CR-171, CR-191
- **Description:** Flag suspicious patterns for a person to check.
- **User benefit:** Ratings you can believe.
- **Technical:** Simple rules first: bursts, copied text, new-account clusters, mutual voting.
- **Database:** `risk_flags`.
- **UI:** Flags in the moderation queue.
- **Backend:** Scheduled checks; flags never delete anything by themselves.
- **Security:** Rules aren't published; flags visible to moderators only.
- **Acceptance:** Seeded fake patterns are flagged, and the false-alarm rate is measured.
- **Automated tests:** Seeded patterns and normal busy behaviour.
- **Device tests:** None.

#### CR-194 · Policies and copyright complaints
**P1 · M · Depends on:** CR-190
- **Description:** Terms, privacy policy, content rules and a complaints route.
- **User benefit:** Clear rules and a way to object.
- **Technical:** Needs legal review in Sri Lanka, covering data protection, defamation in reviews, and alcohol content.
- **Database:** Accepted version and date per user; complaint type on reports.
- **UI:** Links at sign-up and in settings; complaint form usable without an account.
- **Backend:** Complaint enters the moderation queue.
- **Security:** Complainant details visible to moderators only.
- **Acceptance:** Policies are live in three languages and linked from both store listings.
- **Automated tests:** Acceptance recorded; re-prompt on a new version.
- **Device tests:** Open every link; submit a complaint signed out.

#### CR-195 · Download my data
**P2 · M · Depends on:** CR-17, CR-160
- **Description:** Export your reviews, memories and media.
- **User benefit:** Your data is yours.
- **Technical:** Prepared on the server, delivered as a short-lived download in the app.
- **Database:** Export requests.
- **UI:** Request and download in settings.
- **Backend:** Job with a per-person limit.
- **Security:** Ask for sign-in again; link expires; contains nobody else's private data.
- **Acceptance:** The file contains everything the account owns.
- **Automated tests:** Completeness; access; expiry.
- **Device tests:** Save and open the file on both platforms.

### Phase 11: experience, accessibility and languages

#### CR-200 · Review in seconds
**P1 · M · Depends on:** CR-113, CR-116
- **Description:** One screen for a basic review. Today it takes three steps and at least 10 characters.
- **User benefit:** Review before you leave the table.
- **Technical:** Stars, one line, Post; photos and details optional on the same screen. Keep drafts on the phone.
- **Database:** Allow shorter text for private reviews; keep 10 characters for public ones.
- **UI:** Single screen; audience visible; draft restored.
- **Backend:** Client-made ID so a retry can't post twice.
- **Security:** Drafts clear on sign-out.
- **Acceptance:** Five first-time users each post a basic review in under 20 seconds.
- **Automated tests:** Flow, draft, double tap, retry.
- **Device tests:** Timed run on a phone; app killed midway.

#### CR-201 · Navigation for a bigger app
**P1 · S · Depends on:** none
- **Description:** Decide where memories, products and communities live.
- **User benefit:** Simple even with more features.
- **Technical:** Proposal: keep five tabs. The centre button offers "Review" or "Remember"; Saved becomes "My space" (saved, private reviews, memories).
- **Database:** None.
- **UI:** Clickable prototype first, then changes in `app_shell.dart`.
- **Backend:** None.
- **Security:** Private areas look clearly different from public ones.
- **Acceptance:** Five people can each find saving, private reviews and memories without help.
- **Automated tests:** Shell tests in three languages.
- **Device tests:** One-handed reach; Back behaviour (CR-103).

#### CR-202 · Accessibility
**P1 · M · Depends on:** none
- **Description:** Full check with screen readers, large text and contrast tools. Screen readers haven't been tested yet.
- **User benefit:** Everyone can use it.
- **Technical:** Build on the existing labels, reduced-motion support and contrast tests.
- **Database:** None.
- **UI:** Fix labels, order, tap areas and text up to 200%.
- **Backend:** None.
- **Security:** None.
- **Acceptance:** Browse, search, review and remember can be completed with TalkBack and VoiceOver.
- **Automated tests:** Flutter accessibility guidelines on every screen; 2.0 text scale in the overflow tests.
- **Device tests:** TalkBack on Android, VoiceOver on iPhone.

#### CR-203 · Sinhala and Tamil quality
**P1 · M · Depends on:** none
- **Description:** Native-speaker review of the app's text; translated names for categories and popular entities.
- **User benefit:** Reads naturally, not like a translation.
- **Technical:** Recent strings were not reviewed by a native speaker. Error messages from sign-in are still English only.
- **Database:** Optional translated names on entities.
- **UI:** Corrected strings; localised errors; optional language tag on reviews.
- **Backend:** Search matches translated names.
- **Security:** None.
- **Acceptance:** One native reviewer per language signs off every screen.
- **Automated tests:** Same keys in all languages; no hard-coded text.
- **Device tests:** Full walk-through in each language.

#### CR-204 · Light theme
**P3 · L · Depends on:** none
- **Description:** Add a light theme. The December 2026 redesign chose dark only, so this needs the owner's confirmation first.
- **User benefit:** Easier to read in sunlight.
- **Technical:** Colours are fixed constants in `AppColors`, so they must first move behind theme tokens.
- **Database:** None.
- **UI:** Light palette for every category; system, light or dark setting.
- **Backend:** None.
- **Security:** None.
- **Acceptance:** Every screen meets contrast rules in both themes.
- **Automated tests:** Contrast and component tests in both themes.
- **Device tests:** Outdoor readability; switching while running.

#### CR-205 · Tablet and wide layouts
**P3 · M · Depends on:** CR-112
- **Description:** Use the space on tablets and web.
- **User benefit:** Comfortable on any screen.
- **Technical:** Breakpoints on the existing components; side navigation when wide.
- **Database:** None.
- **UI:** Two-pane search and map; limited text width.
- **Backend:** None.
- **Security:** None.
- **Acceptance:** No stretched or cut-off layout from 320 to 1,280 px.
- **Automated tests:** Add 768 and 1,280 px to the overflow tests.
- **Device tests:** One tablet, both orientations.

### Phase 12: performance, security and release

CR-12 to CR-16 in the register (Android and iOS builds, signing, integration tests) belong here too, but are scheduled early.

#### CR-210 · Performance budgets
**P2 · M · Depends on:** CR-12, CR-112
- **Description:** Measure, set limits, and keep to them.
- **User benefit:** Smooth on ordinary phones.
- **Technical:** Profile builds; review the blur, parallax and glow effects on low-end devices.
- **Database:** Check slow queries on a large test catalogue.
- **UI:** Simplify effects where the budget is missed.
- **Backend:** Indexes as needed.
- **Security:** None.
- **Acceptance:** Agreed start time, frame time, memory and app size are met on a low-end Android phone.
- **Automated tests:** App size check in CI.
- **Device tests:** Recorded profiles of Home, Search, Map and gallery.

#### CR-211 · Crash reports and basic usage figures
**P1 · M · Depends on:** CR-194
- **Description:** Know when the app breaks and whether features are used.
- **User benefit:** Problems get fixed sooner.
- **Technical:** Choose one crash tool and a short list of events.
- **Database:** None.
- **UI:** Opt-out in settings.
- **Backend:** None.
- **Security:** Never send review text, memory text, search text, email or position.
- **Acceptance:** A test crash arrives readable; the event list contains nothing personal.
- **Automated tests:** Data-removal filter; opt-out respected.
- **Device tests:** Test crash on both platforms.

#### CR-212 · Browse offline
**P2 · L · Depends on:** CR-112, CR-166
- **Description:** Show recent and saved entities without a connection, and queue reviews.
- **User benefit:** Useful in the hills and on trains.
- **Technical:** Reuse the local database from CR-166.
- **Database:** None.
- **UI:** Offline banner; "waiting to post" state.
- **Backend:** Duplicate-safe posting from CR-200.
- **Security:** Cached private content follows CR-166.
- **Acceptance:** Saved items open in airplane mode; a queued review posts once.
- **Automated tests:** Cache age, queue, duplicates.
- **Device tests:** Airplane mode, then reconnect.

#### CR-213 · Security review before launch
**P0 · M · Depends on:** CR-04, CR-17, CR-102, CR-115, CR-130, CR-190
- **Description:** An independent check of access, storage, accounts and secrets.
- **User benefit:** Private things stay private.
- **Technical:** Try every endpoint as guest, user and other user; check Supabase's security advisor; password rules; session data in phone backups.
- **Database:** Fixes as found.
- **UI:** None.
- **Backend:** Fixes as found.
- **Security:** Report privately; only fixed items go in this repository.
- **Acceptance:** No open P0 or P1 finding.
- **Automated tests:** Each finding gets a regression test.
- **Device tests:** Check backup and logs for personal data.

#### CR-214 · Store release
**P1 · M · Depends on:** CR-12, CR-13, CR-14, CR-16, CR-17, CR-18, CR-190, CR-194, CR-211, CR-213
- **Description:** Everything both stores need for a first public release.
- **User benefit:** Anyone can install it.
- **Technical:** Version policy, minimum supported version check, staged rollout.
- **Database:** Minimum version setting.
- **UI:** "Please update" screen; store screenshots from real data.
- **Backend:** Demo account for store review.
- **Security:** Privacy forms match what the app really collects.
- **Acceptance:** Both apps approved for closed testing, then released in stages.
- **Automated tests:** Signed builds and the CR-15 journey in CI.
- **Device tests:** Full regression on the store-delivered builds.

#### CR-215 · Backup and recovery
**P1 · S · Depends on:** CR-05, CR-101
- **Description:** Prove that data can be restored, including stored files.
- **User benefit:** Memories aren't lost.
- **Technical:** Check what the current plan backs up; database backups don't include stored files.
- **Database:** None.
- **UI:** None.
- **Backend:** Scheduled backup, written restore steps.
- **Security:** Backups encrypted and access limited; deleted accounts also expire from backups.
- **Acceptance:** A restore into the test backend works, with its time recorded.
- **Automated tests:** Row counts after restore.
- **Device tests:** Test build works against the restored backend.
