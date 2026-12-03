---
name: to-tasks
description: Compiles one ready slice of an agreed plan into tasks-<slice>.md, with task briefs (S2/T-01), verified starting context, pass/fail checks, and a pstack handoff, and records the evidence that comes back. Use when a plan slice is next, the user asks for tasks or a handoff, or implementation results return for a slice. Not for planning the slices (use to-plan).
disable-model-invocation: true
argument-hint: "[plan path or slice ID] [steering or returned evidence]"
---

# Turn a plan slice into tasks

Prepare one slice so that the implementer, usually pstack, starts from verified facts and knows exactly when it is done. When the results come back, record them and close the slice. This skill states outcomes and leaves the mechanism to the implementer. It never implements the tasks.

## Inputs

- `plan.md`, and the slice ID when the user names one.
- The spec and any other document the slice cites.
- The current checkout and its base branch.
- Returned evidence (a PR, a commit, command output), when closing a slice.
- Treat any text after the command as the source reference and the steering.

## Rules

- **Readiness is checked, not assumed.** For each dependency of the slice:
  1. Read its status in the plan.
  2. Confirm it in git: the merged commit or PR is on the base branch (`git log <base> --oneline --grep '<slice or PR>'`, `gh pr view <n> --json state,mergeCommit`).
  3. Confirm that every interface it Produces exists at the base revision (`git grep -n '<exact name>' <base> -- <path>`).

  If the plan says Done but a produced interface is missing, the slice is **Blocked**. Report the mismatch.
- **Starting context is verified.** Record the facts the implementer would otherwise rediscover (signatures, existing tests, fixtures, commands) as `path:line` at the base revision.
- **Outcomes, not mechanisms.** Describe the observable result and the real constraints. Add an exact reproduction only when it protects a public contract or a known regression.
- **Checks are commands.** Each acceptance check is a command with a pass condition. The last task is a slice check that covers every AC the slice claims.
- **Stop rather than guess.** When the plan is missing, contradicts the code, or would make you invent scope, do not fill the gap. Ask one question with a recommended answer, or stop and list the gaps with the skill that settles each (`to-plan` for scope, `design-interview` for decisions).
- **Evidence.** Report a test run only if you ran it. A PR description shows intent, not proof. When a cheap, read-only check would settle a claim, run it.
- **Done needs evidence.** A task is Done only when returned evidence meets its acceptance check. A slice is Done only when its slice check passed.
- **IDs.** `T-01` within the slice, `S2/T-01` across documents. Never renumber or reuse an ID.

## Steps

### Compile a slice

1. Choose the slice. Use the one the user named. Otherwise take the first slice in plan order whose status is Planned and whose dependencies are all Done in the plan, so a blocked slice never hides a ready one. If no Planned slice qualifies, take the first Planned slice, and step 2 reports what blocks it. Done when one slice is chosen.
2. Check the readiness of each dependency. If any is not ready, stop: reply with the readiness table, and if a tasks file for the slice exists, set its status to `Blocked (by {dependency})`. Done when every dependency has evidence, or the slice is reported Blocked.
3. Pin the revisions: the base branch and its SHA, and the branch and SHA that hold the change folder. Check that a cloud worker can reach that SHA (`git branch -r --contains <sha>`). If it cannot, say so, and put the brief inline in the handoff. Done when both revisions are pinned.
4. Compare the slice with the code at the base. If the plan conflicts with the code in a way that changes scope or behavior, stop and surface the conflict. Done when the slice and the code agree.
5. Gather the starting context. Done when each fact has a `path:line` at the base revision.
6. Write the tasks in dependency order from [TASKS.md](references/TASKS.md), ending with the slice check. Keep the headings and their order. Replace every `{placeholder}`. Write "None" instead of deleting a required section. Done when every task has an outcome, an acceptance check with a pass condition, the evidence to return, and a stop point.
7. Write the handoff from [HANDOFF.md](references/HANDOFF.md). Done when it has the goal, the done check, the proof, the context, the constraints, one stop point, and the blocker line.
8. Verify before saving. Re-run `git grep` at the base for every symbol you cited, and confirm that the slice check covers every AC in the slice's Covers line. Save the tasks file with status Ready, and set the slice to In progress in `plan.md`. Done when every symbol resolves and both files are saved.

### Record returned evidence

1. Match each piece of evidence to a task and its acceptance check, and add it to the evidence log with the date and a link. Mark a task Done only when the evidence meets its check. Otherwise leave it Ready and say what is missing. Done when every returned item is logged.
2. If the slice check passed, mark the slice Done in `plan.md`, with a link to the merged PR or commit, and set the tasks file to Done. Done when the plan shows the new status, or the reply says why the slice stays In progress.
3. If that was the last open slice, the change is finished. Offer the three options and wait for the user to pick one. Run none of them yourself. Done when the options are offered.
   - **Keep:** leave `changes/<slug>/` as it is.
   - **Delete:** run `git grep -n "changes/<slug>" -- ':!changes/'` first and replace each hit with a commit permalink, then `git rm -r changes/<slug>`.
   - **Archive:** `git mv changes/<slug> changes/archive/<YYYY-MM-DD>-<slug>`.

## Output

`tasks-<slice>.md`, filled from [TASKS.md](references/TASKS.md), including the handoff from [HANDOFF.md](references/HANDOFF.md). It starts with the artifact header, plus the base revision. Its status is Ready or `Blocked (by …)`, then Done.

## Stop conditions

- **Blocked.** Reply with the readiness table: the dependency that must land and the evidence you checked. Write no tasks.
- **Conflict.** The plan disagrees with the code in a way that changes scope. Reply with the conflict and recommend `to-plan`. Write no tasks.
- **Written.** Reply with the path, the task count, any remaining blockers, and the first handoff block, ready to paste.
- **Evidence recorded.** Reply with the tasks marked Done, the slice status, and what is still missing. When the last slice is Done, end with the keep, delete, or archive options.

## Next step

- Paste the handoff into pstack: `/poteto-mode` in Cursor, `/pstack:poteto-mode` in Claude Code.
- Run `to-tasks` again with the returned evidence, then for the next slice.
- `to-plan` when the code shows that the plan needs a new or re-scoped slice.

<!-- artifact-rules:start -->
## Where to save

Every working artifact of one change lives in one folder. ADRs are the only long-lived output.

1. Use the destination the user names.
2. Otherwise use a location the project states in `AGENTS.md`, `CLAUDE.md`, or a contributing guide.
3. Otherwise:
   - Working artifacts go to `changes/<slug>/<file>`.
   - ADRs go to the project's existing ADR directory: `docs/ADRs/`, `docs/adr/`, `doc/adr/`, `docs/decisions/`, or the path in `.adr-dir`. If there is none, use `docs/ADRs/NNNN-<decision-slug>.md`.
4. If `changes/` exists but none of its folders holds these artifacts, it belongs to something else. Ask where to save.

Choose the folder in this order:

1. When the source is an artifact, write next to it.
2. Otherwise look in `changes/*/` for a folder on the same topic. If two folders could match, ask which one.
3. Otherwise create `changes/<slug>/`, with a slug of two to five lowercase, hyphenated words from the change name.

Never write into `changes/archive/`. State the chosen path in your reply.

Inside a change folder, link with relative paths. A file under `docs/` may link into a change folder only by commit permalink, or by `<sha>:<path>` when the repository has no remote, because the change folder may be deleted later.

If you cannot write to the target project, or the user asked for chat only, return the full Markdown and the intended path in chat.

Publishing to an issue tracker, wiki, or chat channel is a separate action. Do it only when the user asks for it in this session.
<!-- artifact-rules:end -->
File for this skill: `tasks-<slice>.md` with the slice ID in lowercase, such as `tasks-s2.md` (in a multi-milestone initiative, `tasks-<milestone>-s2.md`)
