# Audit log

What has been inspected and tested, what was found, and what is still unchecked. Read this before any audit or test run, and don't repeat work that is still valid. The rules are in [CLAUDE.md](CLAUDE.md#8-audits-issues-and-tests); findings are fixed through [TASK.md](TASK.md).

**Next free audit ID: AUD-007.** Entries are never deleted; when something changes, add to the entry or write a new one.

**This repository is public.** Unfixed security findings appear here only as a task ID. The owner keeps the details.

## Coverage now

The project as a whole has **not** been fully audited. This table is the baseline: each area, and how far it has been checked.

| State | Meaning |
|---|---|
| PASSED | The listed checks were run and passed |
| OPEN | Checked; an issue is unresolved |
| FIXED | An issue was found, fixed and verified |
| UNVERIFIED | A fix exists, but it has not been checked |
| NOT INSPECTED | Nobody has checked it |

| Area | State | What was checked | Audit | Recheck when this changes |
|---|---|---|---|---|
| App structure (layers, injection point, disposal) | PASSED | Code review | AUD-001 | `app/lib/` structure |
| App logic and screens, as widgets | PASSED | 230 automated tests with in-memory or mocked data | AUD-001, T-01 | `app/lib/`, `app/test/`, `pubspec.lock` |
| Secrets in the app | PASSED | Code review | AUD-001 | `app/lib/core/`, build files, workflows |
| Client-side user scoping (reviews, saved, reports) | PASSED | Code review and mocked requests | AUD-001 | `app/lib/data/supabase/` |
| Production access rules | UNVERIFIED | The owner's private record says fixed; not in version control, so it can't be confirmed here (CR-01 to CR-03, CR-05) | AUD-003 | Any production database change |
| Reporting and moderation | OPEN | Fails in production (CR-04) | AUD-001, AUD-003 | CR-04 |
| Password reset on phones | OPEN | The link can't open the app (CR-14) | AUD-001, AUD-003 | CR-14 |
| Photo migrations, rollbacks and access rules | PASSED, local only | 55 database checks; not in production (CR-32) | AUD-001, T-02 | `supabase/` |
| Photo pipeline | PASSED | 19 tests | AUD-001, T-03 | `tools/place_images/` |
| Core database schema | OPEN | Not in version control (CR-05) | AUD-001 | CR-05 |
| Android build | FIXED | Local and CI debug builds; release APK (arm64) | AUD-002, T-04 | `app/android/`, Flutter version, `pubspec.lock` |
| Android on a phone, current code | NOT INSPECTED | The device audit's installed build may predate the 2026-12-27 fixes (CR-12, CR-20) | AUD-003 | |
| iOS build and sign-in screen | FIXED | Simulator and unsigned release builds | AUD-005, T-05 | `app/ios/`, Flutter version, `pubspec.lock` |
| iOS signed-in screens, real iPhone, iOS 15 itself | NOT INSPECTED | | AUD-005 | |
| Web | PASSED, build only | CI release build; not opened in a browser by these audits | AUD-002, T-06 | `app/web/`, `app/lib/` |
| macOS | OPEN | Code review only: a release can't reach the backend (CR-23) | AUD-001 | `app/macos/` |
| Windows and Linux | NOT INSPECTED | | | |
| CI workflows | PASSED | Permissions, pinning, first runs | AUD-002, T-06 | `.github/` |
| Known vulnerabilities in packages | PASSED | OSV database | AUD-002, T-07 | `pubspec.lock`; also scanned weekly |
| Documentation against the app | FIXED | Theme, fonts, branching, backend state, links | AUD-004 | Features, theme, backend state |
| Writing data in production (review, place, photo, save) | NOT INSPECTED | Needs a test backend (CR-101) | AUD-003 | |
| Location allowed, offline, sign-out, wrong password, photo picking, on a phone | NOT INSPECTED | | AUD-003 | |
| Use of public map services | OPEN | Code compared with OpenStreetMap's two policies: the service can't be changed without an app update (CR-150) | AUD-006 | Map or search code; the policies |
| Accessibility | NOT INSPECTED | Contrast and overflow have tests; screen readers and large text on a phone don't (CR-202) | AUD-003 | |
| Visual quality on a phone | NOT INSPECTED | Layout was checked from element positions, not by eye | AUD-003 | |
| Performance | NOT INSPECTED | One cold-start and one memory reading only (CR-210) | AUD-003 | |

### Recommended next audits

1. **CR-12 and CR-20:** the current build on a phone. Cover the phone rows above that write nothing, and CR-31.
2. **After CR-05:** confirm the production access rules from the exported schema, then close CR-01 to CR-03.
3. **After CR-101:** every flow that writes data, on the test backend, on Android and iOS.
4. **CR-202:** screen readers and large text.
5. **CR-213:** security review before launch.

## Test results

The latest result for each suite. A result counts only while the files it covers and its tools are unchanged. Otherwise run the suite again and replace the row. A failure gets a task, and the audit entry keeps it.

| ID | Suite and command | Date | Source | Passed | Failed | Skipped | Notes |
|---|---|---|---|---|---|---|---|
| T-01 | In `app/`: `flutter analyze --no-fatal-infos`, `flutter test` | 2027-01-02 | `689bdeb`; Flutter 3.50.1 | 230 | 0 | 0 | No errors or warnings; 62 info notices (CR-24) |
| T-02 | `supabase/tests/run_local.sh` | 2027-01-01 | Same `supabase/` as `44edeff` | 55 | 0 | 0 | Ran on a copy patched for macOS; the script itself fails there (CR-102). It passes as written in CI |
| T-03 | `python3 -m unittest discover -s tools/place_images -p 'test_*.py'` | 2027-01-01 | Same `tools/` as `44edeff` | 19 | 0 | 0 | |
| T-04 | Android debug build, arm64, from a clean copy | 2027-01-01 | Same `app/android/` as `44edeff` | Built | — | — | Not installed on a phone (CR-12) |
| T-05 | `flutter build ios --simulator --debug`, and `flutter build ios --release --no-codesign` | 2027-01-02 | `689bdeb`; Xcode 27.2 | Both built | — | — | iPhone SE simulator, iOS 26.0: the sign-in screen opens, and the chosen language survives a restart (CR-13) |
| T-06 | GitHub Actions, `ci.yml` | 2027-01-01 | `44edeff`; Flutter 3.50.4 | 4 jobs, 230 tests | 0 | 0 | The format check is not enforced yet (CR-24). Commits after `44edeff` have not run in CI |
| T-07 | GitHub Actions, `dependency-scan.yml` | 2027-01-01 | `44edeff` | 156 packages | 0 | 0 | No known vulnerabilities |

## Audits

Statuses: COMPLETED, PARTIALLY_COMPLETED, BLOCKED, NEEDS_REVIEW. The status is about the stated scope, not the whole project. AUD-001 to AUD-004 were written up on 2027-01-02 from the repository and the owner's notes, so their scope is only as exact as those records.

### AUD-001 · Code and backend audit
**2026-12-27 · General · PARTIALLY_COMPLETED**
- **Scope:** the Flutter app, database, CI and platform project files, at `dbebf29`. No file-by-file list was kept.
- **Checks:** code review; automated tests; anonymous requests to production that read no data.
- **Passed:** see "Verified, no action needed" in [TASK.md](TASK.md#verified-no-action-needed).
- **Found:** the [issue register](TASK.md#issue-register), CR-01 to CR-25.
- **Fixed and verified:** CR-06 to CR-11, each with a test that failed before the fix (`42d39b2`); CR-19 (`05bf8d3`).
- **Remaining:** the tasks in that range that are still in the queue.
- **Not inspected:** production policies and grants, Supabase's security advisor, real-device performance, screen readers, Windows and Linux.

### AUD-002 · Builds, CI and packages
**2027-01-01 · CI/CD and dependencies · COMPLETED**
- **Scope:** `.github/workflows/`, the Android build and `pubspec.lock`, at `44edeff`.
- **Checks:** T-02 to T-04, T-06 and T-07; workflow permissions and action pinning; `/idea` and `/continue` tried in a throwaway copy, and both worked.
- **Found:** `run_local.sh` fails on macOS (added to CR-102). The Android build failure was fixed in `54acde6` (CR-12).
- **Fixed and verified:** CR-26, by the first GitHub runs.
- **Remaining:** CR-12 (a run on a phone), CR-24, CR-102.

### AUD-003 · Device audit
**2027-01-01 · Mobile testing and production access · PARTIALLY_COMPLETED**
- **Scope:** the app on a Samsung Galaxy S21 Ultra with Android 15, and the production access rules. The checkout was at `dbebf29`; which code the installed app contained is unknown.
- **Checks:** 27 scripted checks: 22 passed, 5 failed. The evidence is in the owner's private report, which must not be committed.
- **Passed:** launch, form validation, sign-in and staying signed in, home, search, category, map, directions, saved, profile, leaderboard and credits (empty states only), three languages, landscape, background and resume. No crash was found.
- **Blocked:** anything that writes to production, and the moderation screen.
- **Not inspected:** see the phone rows in [Coverage now](#coverage-now).
- **Found:**

| Finding | Task | State |
|---|---|---|
| Production access rules | CR-01 to CR-03 | UNVERIFIED: recorded privately as fixed |
| Repeated reviews of one place | CR-20 | UNVERIFIED on a phone |
| Password reset link | CR-14 | OPEN |
| Reporting fails in production | CR-04 | OPEN |
| Sample ratings look real | CR-18 | OPEN |
| A user who added a place can't be deleted | CR-17 | OPEN |
| Search keyboard, Back button, location prompt, "Explore" label, missing name | CR-103 | OPEN |
| Home filters have no visible effect | CR-142 | OPEN |
| No way to delete your own review | CR-114 | OPEN |
| Session data in phone backups, to be checked | CR-213 | OPEN |
| Sign-in screen ignored taps once (unconfirmed) | CR-31 | OPEN |
| Ella Rock Lookout's photo is missing | CR-32 | OPEN |
| Licensed-photo tables are absent from production | CR-32 | OPEN |

### AUD-004 · Documentation
**2027-01-01 · Documentation · COMPLETED**
- **Scope:** `README.md`, `SKILL.md`, `CEYLON_REVIEW_SHOWCASE.md`, `app/README.md`, `PROJECT_MAP.md` and `docs/BACKEND_PLAN.md`, compared with the app's theme and features. Other files in `docs/` are records of past work and were not checked.
- **Found and fixed:** wrong theme, fonts, repository link, folder list, pull-request steps and moderation status (CR-100, `b3d713e`).
- **Verified:** file links resolve; the colours listed in the README exist in `app_colors.dart`.
- **Remaining:** none.

### AUD-005 · iOS build
**2027-01-02 · Platform build · PARTIALLY_COMPLETED**
- **Scope:** `app/ios/`, at `689bdeb`.
- **Checks:** T-01 and T-05; the minimum iOS version in both built apps; `Info.plist` compared before and after.
- **Fixed and verified:** the deployment target, now 15.0 (CR-13).
- **Found:** no iOS build in CI (CR-27), leftover CocoaPods setup (CR-28), wrong app name on iOS (CR-29).
- **Not inspected:** signed-in screens, a real iPhone, and any iOS version other than 26.0.

### AUD-006 · Use of public map services
**2027-01-02 · External services · COMPLETED**
- **Scope:** the tile layer, its credit and the address search in `app/lib/`, at `1e048d9`, against OpenStreetMap's tile and Nominatim policies as published that day.
- **Checks:** app identification, credit, tile caching, autocomplete, request limits, ability to switch. Read from the code; the requests themselves were not captured.
- **Passed:** identification, credit, tile caching, no autocomplete.
- **Found:** both service addresses are fixed in the app, the search limit isn't enforced across users, and the search header holds a personal contact address. All are in CR-150.
- **Remaining:** CR-150.
