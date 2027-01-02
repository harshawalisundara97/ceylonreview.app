---
description: Resume the project from TASK.md, PROGRESS.md and AUDIT_LOG.md, on any account or machine
argument-hint: "[optional note]"
disable-model-invocation: true
---

Resume work on this project using only the repository. Ignore anything you think you remember from earlier sessions. Note from the owner, if any: $ARGUMENTS

**Restore**
1. Read `CLAUDE.md`, `AUDIT_LOG.md`, `TASK.md` and `PROGRESS.md` completely, then any other doc the current task needs.
2. Inspect the branch, `git status`, the diff of uncommitted changes and the last 10 commits. Fetch, and compare with `origin/main`.
   - Not on `main`: stop and explain. Don't switch.
   - Behind `origin/main`: say so and ask before pulling. Never discard, stash or overwrite uncommitted work.
3. Find the current task: the IN_PROGRESS row in `TASK.md`. If there is none, take the first READY row. If `PROGRESS.md` and `TASK.md` disagree, trust the code and git, then correct the files.
4. Compare the changes since the last relevant entry in `AUDIT_LOG.md` with its coverage table. Note which results no longer count and which findings are open. Recheck only those areas, when the current task touches them or section 8 of `CLAUDE.md` requires it. Don't repeat a full audit.
5. Verify what is really done. Read the task's code and tests, and run the relevant tests, unless their last result in `AUDIT_LOG.md` still counts. Notes and existing code are not proof.
   - If the task turns out to be complete, finish the checks in `CLAUDE.md` section 4, mark it DONE and take the next one.

**Report** in a few lines: previous task, current task and status, work already done, work remaining, open findings that affect it, next step.

**Continue** without asking the owner to repeat anything:
- Pick up at the first unfinished step. Don't restart, repeat or duplicate finished work.
- Keep the task's scope and earlier technical decisions, unless there is a demonstrated reason to change them. Record that reason.
- Register any issue you find as section 8 of `CLAUDE.md` describes, without asking.
- Follow the task rules in `CLAUDE.md`, including moving on to the next task and keeping `TASK.md` and `PROGRESS.md` current.
- Ask only when the owner's approval or decision is needed. Commits, pushes and production changes always need it.
