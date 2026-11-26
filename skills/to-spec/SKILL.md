---
name: to-spec
description: Turns agreed decisions from an interview, an approved Design, or a brief into a spec with observable behavior and stable, testable acceptance criteria (AC-01). Use when behavior is agreed and needs a written contract, or the user asks to write the spec. Not for open decisions (use design-interview) or implementation order (use to-plan).
disable-model-invocation: true
argument-hint: "[source path or topic] [steering]"
---

# Write a spec

Record agreed behavior as a contract that callers, reviewers, and `to-plan` can rely on. This skill never settles open decisions and never plans the implementation.

## Inputs

- The named source (interview notes, an approved Design, or a brief), or the agreement reached in the conversation.
- Existing contracts, relevant tests, and ADRs.
- Treat any text after the command as the source reference and the steering.

## Steps

1. Read the source, existing contracts, relevant tests, and ADRs to establish the baseline. Resolve a missing named source or a material disagreement about the contract before drafting. Done when the source and baseline are known.
2. Write the problem and intended outcome, scope, observable behavior, applicable public interfaces and compatibility promises, and acceptance criteria. Describe what callers or operators can observe, including relevant failures and boundaries. Use the established project vocabulary. Done when every agreed decision appears in the spec.
3. Give each acceptance criterion a stable ID such as `AC-01` and a concrete input or situation with an expected result. Preserve IDs when revising and assign fresh IDs to new criteria. Cite the source of the agreement. Done when every criterion has an ID and a pass/fail example.

## Output

A spec that starts with the artifact header (Status, Sources, Decision owners, Updated). Status is Draft until the user agrees, then Agreed, and later Superseded. Never renumber or reuse an AC ID.

## Stop conditions

- The spec is written and the reply states its path.
- The source is missing or contradicts itself. List the gaps and stop.

## Next step

- `critique` on the spec, then `to-plan`.
- `to-adr` for any architectural decision the spec surfaced.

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
File for this skill: `spec.md` (in a multi-milestone initiative, `spec-<milestone>.md`)
