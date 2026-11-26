---
name: to-tasks
description: Compiles one ready slice of an agreed plan into verifiable task briefs (S1/T-01) grounded in the current checkout. Use when a plan slice is next, or the user asks for tasks or a handoff for a slice. Not for planning the slices (use to-plan).
disable-model-invocation: true
argument-hint: "[plan path or slice ID] [steering]"
---

# Turn a plan slice into tasks

Prepare one slice for implementation so the implementer starts from verified context and a clear check. The brief is read next by the implementer, usually pstack. This skill never implements the tasks.

## Inputs

- The named plan or the plan agreed in the conversation.
- The requested slice, or the first unfinished slice in plan order whose dependencies are satisfied.
- Treat any text after the command as the source reference and the steering.

## Steps

1. Pick the slice. Check dependency status against available evidence. If the requested slice is blocked or no ready slice can be established, report the blocking dependency or missing evidence and stop. Done when one ready slice is selected.
2. Compare the slice with the current code and tests. If the plan conflicts with current code in a way that changes the agreed scope or behavior, surface the conflict before writing a brief. Done when the slice matches the code.
3. Break the slice into the smallest independently verifiable increments that still deliver useful behavior. A single task is enough when it has a coherent scope and check. Done when every task has a check.
4. For each task, write its ID, plan slice, source criterion, scope and constraints, blockers, acceptance check, and evidence to return. Include a literal command or reproduction when precision protects a public contract or a known regression. Otherwise give the observable outcome and let the implementer choose the mechanism. Done when every task carries these fields.

## Output

A task brief that starts with the artifact header (Status, Sources, Decision owners, Updated). Use task IDs such as `T-01` within the slice and `S1/T-01` across documents. Preserve existing IDs when revising. Use repository-relative paths and a revision or accessible source reference for any material a fresh checkout needs.

## Stop conditions

- The slice is blocked. Name the dependency that must land and stop.
- The plan conflicts with the code in a way that changes scope. Surface the conflict and stop.
- The brief is written. End with the brief and any remaining dependencies.

## Next step

- pstack: `/poteto-mode` in Cursor or `/pstack:poteto-mode` in Claude Code, with the brief.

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
