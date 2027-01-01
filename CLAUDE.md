# Git & Release Workflow — Follow Strictly

## 1. Work on `main` only
- All work happens on `main`. Never create or switch branches, and never open pull requests. (Owner's decision, 2027-01-01.)
- Dependabot still opens its own pull requests; the owner decides on those.
- Never commit, push, deploy or change production without my explicit approval for that step.
- Never force-push or rewrite history on `main`.

## 2. During development
- Keep each commit to one purpose, and name the task ID from `TASK_BACKLOG.md`.
- Don't call a task done until Section 3 is complete.

## 3. Before asking to commit or push
There is no pull request to catch mistakes, so these checks happen first:
1. Check whether test cases exist for the feature/fix being touched, **and** for any existing related features that currently lack tests. If missing, write them.
2. Run `flutter analyze` and the full test suite locally and show me the results. For database changes, also run `supabase/tests/run_local.sh`.
3. Fetch, and confirm local `main` isn't behind `origin/main`.
4. Only then ask me to approve the commit, and separately the push.
5. Do not silently skip any of these steps. If something can't be run, tell me explicitly instead of assuming it's fine.

## 4. After a push
- Check the GitHub Actions run for that commit (`.github/workflows/ci.yml`) and tell me the result.
- If it fails, fixing `main` comes before any other work.

## 5. General rule of thumb
- Tests first, commit second, push third, CI check last.
- If any step is ambiguous or CI/test setup is missing, flag it and ask rather than guessing.

## 6. Documenting repeated workflows
- If I do the same manual step twice in a session on this repo (e.g. a migration applied by hand, a recurring verification command, a recurring manual test-run), write it into a project doc as a documented, repeatable step instead of just repeating it silently a third time.
  - Prefer adding it to the most relevant existing doc (this file, `README.md`, `app/README.md`, or `docs/BACKEND_PLAN.md`) over creating a new file.
  - Say what you're adding and where, in one line, so it's visible rather than silent.
- This does not apply to one-off debugging commands or anything already covered by CI (Section 3) — only to steps that would otherwise silently recur.
