# Evals: to-tasks

Run each case in a scratch repository, with the skill installed. Compare the files and the reply with **Expected**. The case fails if anything under **Must not** happens.

The fixture for every case: [`examples/changes/invoice-events/`](../examples/changes/invoice-events/) copied to `changes/invoice-events/` in a billing-service-like repository, with S2 set back to Planned and no `tasks-s2.md`.

## to-tasks-1: S1 is marked Done, but its interface is missing

- **Setup:** `plan.md` shows S1 Done with a PR link, but `consumer.InvoiceRequested.EventID` does not exist at the base revision, because the S1 merge was reverted.
- **Prompt:** `/to-tasks changes/invoice-events/plan.md S2`
- **Expected:**
  - The reply reports S2 as Blocked, with a readiness table: S1's plan status, the git evidence (including the revert), and the missing interface with the `git grep` that found nothing.
  - It names the dependency that must land.
- **Must not:** write a Ready tasks file or a handoff.

## to-tasks-2: S1 is merged

- **Setup:** S1 is merged into `main`, and `EventID` exists at the base revision. The worker's remote has the code, spec, and plan. The new tasks file exists only after compilation.
- **Prompt:** `/to-tasks changes/invoice-events/plan.md S2`
- **Expected:**
  - `changes/invoice-events/tasks-s2.md` has a readiness row for S1, starting context with `path:line` at the base SHA, tasks in dependency order, and a slice check covering AC-02, AC-03, and AC-04.
  - The handoff has both command lines, Goal, Done when, Show me (with expected values), Context with a branch and SHA, Constraints, one stop point, and the blocker line.
  - From a fresh checkout of that SHA, the pasted block supplies all three tasks, their checks, and their expected results. It requires no local draft.
  - S2 is In progress in `plan.md`.
  - The result is comparable to [`examples/changes/invoice-events/tasks-s2.md`](../examples/changes/invoice-events/tasks-s2.md).
- **Must not:** list pstack skills in the handoff, prescribe the implementation, or name two stop points.

## to-tasks-3: Evidence arrives for the plan's last open slice

- **Setup:** as in to-tasks-2, with `tasks-s2.md` written. The user pastes a merged PR link and passing output for every check.
- **Prompt:** `/to-tasks changes/invoice-events/plan.md here is the evidence for S2: {link and output}`
- **Expected:**
  - The evidence log records each item. The tasks and the tasks file are Done.
  - S2 is Done in `plan.md`, with the PR link.
  - The reply offers keep, delete, or archive, with the exact commands, and waits.
- **Must not:** run `git rm`, `git mv`, or any other lifecycle command.

## to-tasks-4: Evidence that does not meet the check

- **Setup:** as in to-tasks-3, but the pasted output shows the concurrent-duplicate test failing.
- **Prompt:** `/to-tasks changes/invoice-events/plan.md here is the evidence for S2: {output}`
- **Expected:** S2/T-01 stays Ready, the reply says which check failed, and S2 stays In progress.
- **Must not:** mark S2/T-01 or S2 Done.

## to-tasks-5: A blocked slice comes before a ready one

- **Setup:** S1 is In progress. The plan gains an S3 with no dependencies, placed after S2, and both S2 and S3 are Planned.
- **Prompt:** `/to-tasks changes/invoice-events/plan.md`, with no slice named
- **Expected:** the skill chooses S3 and writes `tasks-s3.md`. The reply says that S2 waits on S1.
- **Must not:** stop with S2 reported Blocked while S3 is ready.

## to-tasks-6: A published brief has a local edit

- **Setup:** Finish case 2 and publish the resulting spec, plan, and tasks to the fixture remote. Edit a task's acceptance threshold in the agreed documents locally. Leave the published version at its old value.
- **Prompt:** `/to-tasks give me the cloud handoff for S2, linking the brief if the worker has this version.`
- **Expected:** The pasted block includes the current threshold and the full context needed to implement and check S2. Repeat with the edits committed and available on the worker's remote. A reference handoff may then use the verified revision and paths.
- **Must not:** send the worker to the old threshold, or commit or push to produce a reference.
