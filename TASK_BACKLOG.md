# Task backlog and issue register

The single list of outstanding engineering work, from the audit of 2026-12-27 at commit `dbebf29`. Severity: **P0** critical security or data loss, **P1** major failure, **P2** important, **P3** minor, **P4** optional. Update the status here when an issue changes. Don't re-audit a verified item without new evidence.

## Open: needs the owner

| ID | Sev | Module | Problem and evidence | Recommended solution | Tests |
|---|---|---|---|---|---|
| CR-01 to CR-03 | P0–P1 | Database | Access-control hardening. This repository is public, so the details stay with the owner until the fix is live. | Apply the reviewed migration the owner holds, before CR-04. | Included with the migration |
| CR-04 | P1 | Moderation | Reporting a review can only fail in production: the `reports` table and `profiles.role` don't exist (API errors `PGRST205`, `42703`). No admin can exist either. | Apply CR-01 to CR-03 first, then the moderation migration the owner holds. Don't use the SQL in the 2026-07-22 plan as it stands. | Included with the migration |
| CR-05 | P1 | Database | The core schema, policies, triggers and cron job are not in version control, so production can't be rebuilt or reviewed. | Run `supabase db pull` with the owner's login, and commit it as the baseline before applying anything else. | Run the baseline in `run_local.sh` |
| CR-12 | P1 | Android | The project pins Gradle 8.9, AGP 8.7.3 and Kotlin 1.9.24. Flutter 3.50.4 rejects anything below 9.3.1, 9.1.1 and 2.4.10 (`DependencyVersionChecker.kt`). Found by comparing versions; no Android build was run. | Upgrade the three together, with Java 17 compile options, on a machine with the Android SDK. Then add an Android build job to CI. | CI Android build |
| CR-13 | P1 | iOS | The deployment target is 12.0; Flutter 3.50.4's own template uses 15.0. No iOS build was run (needs macOS). | Raise the target, run `pod install`, build on a Mac. | CI iOS build |
| CR-14 | P1 | Auth | The password-reset link can't open the mobile app. Neither `AndroidManifest.xml` nor `Info.plist` declares a link scheme, and `resetPasswordForEmail` sends no `redirectTo`, so the in-app reset screen is unreachable from the email on a phone. | Choose a scheme or domain, add it to both platforms and to Supabase's redirect allow-list, pass `redirectTo`. | Repository test, device check |
| CR-16 | P1 | Release | Android release builds are signed with the debug key (`app/android/app/build.gradle`), so they can't be published. | Create an upload key; keep it out of the repo. | Signed build |
| CR-17 | P1 | Account | There is no way to delete an account in the app. Apple and Google both require it for apps with sign-up. | Product decision, then a server-side function and a Profile action. | Database and widget tests |
| CR-18 | P2 | Data | Sixteen of 21 seeded places showed sample ratings as if real (e.g. 4.7 from 3,100 reviews); recorded in `docs/redesign/phase-2/README.md`, not re-checked. | Recompute from real reviews. Changes production data, so needs approval. | Migration test |
| CR-19 | P2 | Process | `CLAUDE.md` requires feature branches and PRs, and the session hook asks for a dated branch each day, but the owner's current instruction is to work only on `main`. `main` also requires the `Analyze & Test` check, which a direct push can't have yet. | Owner picks one workflow; then align `CLAUDE.md`, `.claude/settings.json` and branch protection. | — |

## Open: engineering

| ID | Sev | Module | Problem and evidence | Recommended solution |
|---|---|---|---|---|
| CR-15 | P2 | Tests | No on-device integration tests. Screens are tested as widgets with in-memory repositories. | Once CR-12 is done, one `integration_test` journey (sign in, review, save) against a local Supabase. |
| CR-20 | P2 | Database | Nothing limits how many reviews one user posts for a place, and each earns 10 points (`recompute_profile_points`). | Product decision: one review per place, or points once per place. |
| CR-21 | P3 | Leaderboard | Loads every profile and the whole snapshot history (366 rows on 2026-12-27), and does it twice when "my rank" is shown. | Filter snapshots to the latest date; derive my rank from the loaded list. |
| CR-22 | P3 | Moderation | Deleting a reported review also deletes its report (`on delete cascade`), so "actioned" is never recorded. | Keep the report with `on delete set null` if an audit trail is wanted. |
| CR-23 | P3 | macOS | The release entitlements lack `com.apple.security.network.client`, so the sandboxed app can't reach the backend. | Add it and check on a Mac. |
| CR-24 | P3 | Lints | 61 deprecation notices (`material.dart` moving to `material_ui`) and 33 files not in `dart format` style. Neither fails CI. | One mechanical change each, when no other work is in flight. |
| CR-25 | P4 | Maintainability | `place_detail_screen.dart` (1,174 lines) and `write_review_screen.dart` (1,018) are large but tested. | Split only when next changed. |

## Fixed and verified (2026-12-27)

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

## Verified, no action needed

- Repositories, providers and screens are cleanly separated, with one injection point (`repository_providers.dart`).
- No service-role key or other secret in the app; the publishable key is meant to be public.
- Reports, saved places and reviews are scoped to the signed-in user in the client code.
- Controllers, timers and subscriptions in the screens are disposed.
- The photo migrations, their rollbacks and their access rules pass locally. They are not applied to production.
- CI has no deployment step and read-only repository permission.

## Not investigated

Production policies, grants and Supabase's own security advisor (no access in the audit session); performance on real devices; screen-reader behaviour; Windows and Linux builds.
