# Progress

Where work stands, for any new session. Keep it short: replace what is out of date. Tasks: [TASK.md](TASK.md). Rules: [CLAUDE.md](CLAUDE.md). To resume, run `/continue`, or `/continue-task` if that opens the session picker.

**Updated:** 2027-01-02

## Resume here

- **Current task:** CR-103 (navigation, sign-in and location friction), IN_PROGRESS. Taken before CR-201 because CR-201 needs five testers, who would run into the Back problem. CR-150 is BLOCKED: the owner chooses the map provider.
- **Uncommitted work on `main`:** CR-150: `docs/MAP_PROVIDERS.md`, `PROJECT_MAP.md`, `AUDIT_LOG.md`, `TASK.md`, `PROGRESS.md`.
- **Milestone:** M0 Safe base. Of the roadmap tasks, only CR-100 is done.
- **On GitHub:** everything up to `44edeff`, which includes CR-20 and CR-26. Later commits (CR-100, CR-13, CR-30) are local until the owner approves a push.
- **Remaining on CR-20:** check on a phone that a second review of a place shows the "already reviewed" message, then mark it DONE.
- **Next action:** once the owner has chosen, build the provider switch in CR-150. Otherwise start CR-201, the first READY task.

## State

| Area | State |
|---|---|
| App | Places, reviews with photos, search, map, saved, leaderboard and three languages work |
| Public release | Not ready: see the P0 and P1 tasks in the queue |
| Reporting and moderation | Built, but not working in production (CR-04) |
| Password reset on phones | Open (CR-14); not fixed |
| Android build | Works; a run on a real device is still to do (CR-12) |
| iOS build | Works for iOS 15 and later; opens in the simulator. Signed-in screens and a real iPhone are not checked; CI does not build it yet (CR-27) |
| Licensed photo tables | Tested locally, not in production (CR-32) |
| Production database | Some access changes were made directly on 2027-01-01 and aren't in this repository (CR-05) |
| Deployment | None set up; what it needs is in [app/README.md](app/README.md#deployment) |

## Waiting for the owner

| Item | Needed |
|---|---|
| CR-01 to CR-03 | Apply the reviewed fix, or confirm that the changes made in production on 2027-01-01 cover it |
| CR-05 | Export the production schema with the owner's login |
| CR-12, CR-20, CR-31 | A check on a phone |
| CR-14 | Approve the link approach |
| CR-16 | Create the upload key |
| CR-17 | Decide what happens to reviews when an account is deleted |
| CR-18 | Approve correcting sample ratings |
| CR-150 | Choose the map provider, confirm its free-plan terms, and create the account |
| CR-204 | Keep dark only, or add light |

## Decisions

Architecture decisions are in [IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md). Working decisions:

- 2027-01-01: work on `main` only, without pull requests (CR-19).
- 2027-01-01: one review per person per place (CR-20).
- 2027-01-01: `TASK_BACKLOG.md` became `TASK.md`. Tasks keep their `CR-` IDs because commits, tests and docs use them (CR-26).
- 2027-01-01: CI doesn't check that generated translations are current, because the generator's output differs between Flutter versions (CR-26).
- 2027-01-02: audits and test runs are recorded in `AUDIT_LOG.md`, and issues found become tasks without asking (CR-30).

## Last verified

Audit and test results are in [AUDIT_LOG.md](AUDIT_LOG.md).

## Milestones reached

| Date | What | Commit |
|---|---|---|
| 2026-12-27 | Audit; six app bugs fixed with tests (CR-06 to CR-11); CI pinned, with a web build | `42d39b2`, `06dd3ff`, `8cd8cdb` |
| 2027-01-01 | Android builds again after the Gradle, AGP and Kotlin upgrade (CR-12) | `54acde6` |
| 2027-01-01 | Product vision, plan, project map and progress docs | `8a81cae` |
| 2027-01-01 | `main`-only workflow (CR-19) | `05bf8d3` |
| 2027-01-01 | Duplicate review message (CR-20) | `a2459ca` |
| 2027-01-01 | Task queue, commands and wider CI (CR-26) | `44edeff` |
| 2027-01-01 | Docs match the app on theme, fonts, branching and backend state (CR-100) | `docs: align the README and related docs with the app (CR-100)` |
| 2027-01-02 | iOS builds again, for iOS 15 and later (CR-13) | `689bdeb` |
| 2027-01-02 | Audit log with a first baseline (CR-30) | `docs: add the audit log and issue tracking rules (CR-30)` |
