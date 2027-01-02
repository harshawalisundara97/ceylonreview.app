---
description: Add an idea to the task queue in TASK.md without starting it
argument-hint: <your idea>
disable-model-invocation: true
---

Add this idea to the queue. Don't implement it:

<idea>
$ARGUMENTS
</idea>

If the idea is empty, ask for it and stop.

1. Read `TASK.md` and the task rules in `CLAUDE.md`. Look at the code only as far as needed to understand the idea and describe it correctly.
2. Look for it in `TASK.md`, including the Done table and the register:
   - **Already covered:** change nothing, and say which task covers it.
   - **Needed to complete an existing task:** add it to that task's details and acceptance, keeping its ID. If that task is IN_PROGRESS, add it only if the task can't be complete without it. If that task is DONE, create a new task.
   - **Otherwise:** create a new task. Use one task per independent idea, and include the related work it needs to be delivered properly.
3. For a new task:
   - Take the ID from "Next free ID" and raise that number by one.
   - Judge the priority (P0 to P4), milestone, size and dependencies from the existing tasks.
   - Add its details under "New tasks", in the format shown there, with acceptance criteria that can be checked.
   - Add one row to the queue at the end of its priority group within its milestone, but after every task it depends on. Its status is READY if all dependencies are DONE and nothing is needed from the owner, BLOCKED with a reason if the owner must act first, otherwise BACKLOG.
4. Check that the ID appears once in the queue and that every dependency exists.

Edit only `TASK.md`. An idea is not an audit finding, so `AUDIT_LOG.md` stays as it is. Never change the IN_PROGRESS task's status, `PROGRESS.md` or any code, and don't commit. This repository is public: if the idea describes an unfixed security problem, record it without the details and tell the owner.

Reply with only: task ID, title, one-line description, priority, queue position (row number in the queue, and how many READY tasks come before it), and whether it is new, merged or already covered. If a task was being worked on in this conversation, then go back to it.
