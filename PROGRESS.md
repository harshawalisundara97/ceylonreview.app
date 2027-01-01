# Progress

Current state only, not history. Tasks: [TASK_BACKLOG.md](TASK_BACKLOG.md). Order: [IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md).

**Updated:** 2027-01-01

## Now

- **Stage:** planning. No roadmap task (CR-100 onwards) has started.
- **Next milestone:** M0 Safe base.
- **Next task:** the owner-held security items (CR-01 to CR-03), then CR-05.

## State

| Area | State |
|---|---|
| App | Places, reviews with photos, search, map, saved, leaderboard and three languages work |
| Public release | Not ready: see the P0 and P1 items in the register |
| Reporting and moderation | Built, but not working in production (CR-04) |
| Password reset on phones | Open (CR-14); not fixed |
| Android build | Fixed on `main`; a run on a real device and a CI build job are still to do (CR-12) |
| iOS build | Not verified (CR-13) |
| Licensed photo tables | Tested locally, not in production |
| CR-06 to CR-11 | Fixed on `main` |

## Waiting for the owner

| Item | Needed |
|---|---|
| CR-01 to CR-03 | Apply the reviewed fix |
| CR-05 | Export the production schema with the owner's login |
| CR-14 | Approve the link approach |
| CR-17 | Decide what happens to reviews when an account is deleted |
| CR-18 | Approve correcting sample ratings |
| CR-19 | `main` only is decided; GitHub's protection must allow direct pushes |
| CR-20 | One review per person per place, or several |
| CR-204 | Keep dark only, or add light |

## Last verified

| Check | Result | When |
|---|---|---|
| Device audit, Galaxy S21 Ultra, Android 15 | Main flows passed; defects recorded privately by the owner | 2027-01-01 |
| Flutter tests and analysis (local, Flutter 3.50.1) | 223 passed; no errors or warnings, 62 info notices | 2027-01-01 |
| Migration and access tests, photo pipeline tests (local) | 55 checks and 19 tests passed | 2027-01-01 |
| Android debug build (arm64) | Built; not installed on a device | 2027-01-01 |
