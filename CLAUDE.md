# Project instructions

Ceylon Review is a Flutter app (`app/`) with a Supabase backend, for reviewing places in Sri Lanka. This file holds the working rules. It must be enough, with the files below, for a new session on any Claude account: never rely on earlier conversations or on account memory.

| File | Holds |
|---|---|
| [TASK.md](TASK.md) | Every task, its status and the queue order |
| [PROGRESS.md](PROGRESS.md) | Where work stands now, and the next action |
| [AUDIT_LOG.md](AUDIT_LOG.md) | What has been audited and tested, the results, and what is unchecked |
| [PROJECT_MAP.md](PROJECT_MAP.md) | Where things are |
| [IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md) | Milestones, architecture decisions, risks |
| [PRODUCT_VISION.md](PRODUCT_VISION.md) | What the product should become |
| [app/README.md](app/README.md) | Features, setup, tests, CI and deployment |
| [docs/BACKEND_PLAN.md](docs/BACKEND_PLAN.md) | Backend design and observed production state |

One fact, one place: link instead of copying.

## 1. Git: `main` only
- All work happens directly on `main`. Never create or switch branches, use worktrees, or open pull requests. (Owner's decision, 2027-01-01.)
- If the checkout is not on `main`, or GitHub refuses a push to `main`, stop and explain. Don't work around it.
- Dependabot still opens its own pull requests; the owner decides on those.
- Never commit, push, deploy, release or change production without the owner's explicit approval for that step. The owner may also commit and push from VS Code.
- Never force-push or rewrite history. Never discard, reset, clean or overwrite uncommitted work.
- Keep each commit to one purpose, and name the task ID.

## 2. Task queue
- Work on one task at a time, in the order of the queue in `TASK.md`. At most one task is IN_PROGRESS.
- The next task is the first READY row. Never start a BLOCKED or BACKLOG task. Skip a READY task only for a stated reason.
- **Starting:** set the task to IN_PROGRESS in `TASK.md` and record it in `PROGRESS.md`, then check that its details still match the code.
- **Scope:** improvements the task needs in order to be complete belong to that task. Anything independent goes into `TASK.md` as a new task and is not started.
- A task or idea in the queue is a plan, not permission to build it out of turn.
- **Blocked:** set BLOCKED with the reason, record it in `PROGRESS.md`, and take the next READY task.
- **Finishing:** do section 4, review the diff, update the docs, then set DONE. Never mark unfinished or unverified work DONE.
- **After finishing:** give the checkpoint (section 6) and go on to the next READY task without waiting to be asked. Pause instead if the owner said to stop, nothing is READY, or the next task changes files that hold uncommitted work from the last one, because the two could no longer be committed separately.
- `/idea <text>` adds to the queue without starting anything. `/continue` resumes work from these files; where Claude Code opens its own session picker instead, use `/continue-task`, which does the same.

## 3. Code
- Keep the layers: screens use providers, providers use the interfaces in `domain/repositories/`, and only `repository_providers.dart` picks the implementation.
- Follow the existing Flutter, Riverpod and Supabase patterns and names. No new dependency, refactor or rewrite without a clear need.
- Validate input, and handle loading, empty and error states.
- New text goes into all three `.arb` files (English, Sinhala, Tamil). Never edit `l10n/generated/` by hand.
- Every database change has a migration, a rollback and access tests in `supabase/`. Add first and remove later, so installed apps keep working.
- **This repository is public.** Never commit secrets, private keys or personal data, and keep details of unfixed security problems out of it. The Supabase publishable key is meant to be public.
- Record significant architecture decisions in `IMPLEMENTATION_PLAN.md`.

## 4. Checks before a task is DONE, and before asking to commit or push
There is no pull request to catch mistakes, so these come first:
1. Check that tests exist for what was touched, and for related features that lack them. Write what is missing. A fixed bug gets a test in `app/test/regression_test.dart` that fails without the fix.
2. In `app/`, run `flutter analyze --no-fatal-infos` and `flutter test`, and show the results. For database changes, also run `supabase/tests/run_local.sh`. Skip a suite only if its last result in `AUDIT_LOG.md` still counts (section 8), and say so.
3. If features or the tech stack changed, update `app/README.md` and the Flutter section of the root `README.md`.
4. Fetch, and confirm local `main` isn't behind `origin/main`.
5. Only then ask for approval to commit, and separately to push.

Never claim a check passed without running it. If something can't be run, say so.

## 5. CI and deployment
- `.github/workflows/ci.yml` checks every push to `main` that changes more than documentation. `dependency-scan.yml` checks the locked packages weekly. Details: [app/README.md](app/README.md#continuous-integration).
- After a push, check its GitHub Actions run and report the result. If it fails, fixing `main` comes before any other work.
- Workflows never need branches or pull requests, use read-only permissions, and pin actions to a commit.
- Nothing deploys. Never add a live deployment, release or production change without the owner's approval.

## 6. Progress and handoff
Update `PROGRESS.md` when a task changes status, a milestone is reached, a blocker appears or clears, a technical decision is made, or the session nears its limit. Before a session ends:
1. Stop starting new work, and finish the current step if that is safe.
2. Bring `TASK.md`, `PROGRESS.md` and `AUDIT_LOG.md` up to date: done, remaining, files changed, decisions, check results and the exact next action.
3. Make sure no decision exists only in the conversation.
4. Give the **checkpoint**: recommended commit message, files changed, task status, whether checks passed, whether it is safe to commit, and remaining risks.

## 7. Repeated manual steps
If the same manual step happens twice in a session, write it into the most relevant existing doc and say so in one line. This doesn't apply to one-off debugging or anything CI already covers.

## 8. Audits, issues and tests
[AUDIT_LOG.md](AUDIT_LOG.md) is the record of every audit, review and test run. Correctness and security come before saving effort.

**Before auditing or testing**
- Read the log, then the commits and uncommitted changes since the last relevant entry. Check only what those changes can affect, including the places where changed modules meet.
- Skip an area that passed and whose files, dependencies, settings and environment are unchanged. A new session is not a reason to repeat an audit.
- Recheck, and record why, after: a security problem or critical fix; a change to sign-in, access rules, the database schema, an API contract, dependencies or deployment settings; a failed test, regression or production incident; a major architecture change.
- While working, run the tests for what changed. Run the full suites before a commit that changes code, and before any milestone, release or deployment.
- An old result is evidence only for the source and tools it ran on. Never use it for changed code.

**Every issue found becomes a task, without asking the owner.** This covers audits, tests, builds, CI, reviews and documentation checks, and low priorities too:
1. Confirm it from evidence. If it can't be confirmed yet, register an investigation and say so.
2. Look for it in `TASK.md` and `AUDIT_LOG.md`. Same root cause: add to that task. Different root causes: separate tasks.
3. If it belongs to the current task, or affects its correctness or security, handle it there. Otherwise add a task in the issue format in `TASK.md`, place it in the queue, and carry on.
4. Record it in `AUDIT_LOG.md` with its task ID.
5. Unfixed security problem: this repository is public, so record only the task, without details, and tell the owner.

**Recording**
- An audit entry has: ID, date, category, scope (files and source state), checks, findings with task IDs, fixes and how they were verified, what remains, commit, and status. Update the coverage and test tables in the same change.
- Never call an area audited when only part of it was inspected. List what was not.
- A fix is verified by running its test or repeating the original steps. Until then the task isn't DONE and the log says UNVERIFIED.
- Never delete history. Keep entries short, and link to evidence instead of copying it.
