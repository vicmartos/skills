---
name: to-plan
description: Turns a spec or agreed brief into an implementation plan with ordered, independently verifiable slices (S1), dependencies, and verification. Use when a spec is agreed and the work needs sequencing, or the user asks for an implementation plan. Not for task briefs for one slice (use to-tasks).
disable-model-invocation: true
argument-hint: "[spec path or topic] [steering]"
---

# Write an implementation plan

Order the work into slices that a reviewer can verify one at a time. The plan is read next by `critique` and `to-tasks`. This skill never starts the implementation.

## Inputs

- The named spec or brief. When no spec is named or available, the agreed outcome and constraints from the conversation.
- The affected code paths, existing contracts, tests, and relevant ADRs.
- Treat any text after the command as the source reference and the steering.

## Steps

1. Use the named spec or brief. If a named spec cannot be located, resolve that input before drafting. When no spec is available, restate the agreed outcome and constraints, cite the brief or conversation, and list assumptions that affect the plan. Done when the source is fixed.
2. Inspect the affected code paths, existing contracts, tests, and relevant ADRs. Order the work into slices that each leave a result a reviewer can verify. Prefer increments that demonstrate the behavior end to end. Give prerequisite work its own slice, with a check for what it establishes. Done when every slice has an observable result.
3. For each slice, write a stable ID such as `S1`, a deliverable, the criteria it covers, its dependencies, the interfaces or data boundaries affected, and the verification with its expected result. Put rollout, migration, and compatibility work in the slice where it applies. Done when every acceptance criterion is covered and the dependencies give a workable order.

## Output

A plan that starts with the artifact header (Status, Sources, Decision owners, Updated). Status is Draft until the user agrees, then Agreed. Preserve slice IDs when updating a plan.

## Stop conditions

- The plan is written. Hand it back for review and stop.
- A named spec cannot be found. Ask for it and stop.

## Next step

- `critique` on the plan.
- `to-tasks` for the first ready slice.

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
File for this skill: `plan.md` (in a multi-milestone initiative, `plan-<milestone>.md`)
