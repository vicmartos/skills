---
name: to-adr
description: Writes an Architecture Decision Record for each settled decision that is costly to reverse, a real trade-off, and surprising without context. Use when a decision has been agreed and should be recorded, or the user asks for an ADR. Not for decisions that are still open (use design-interview).
disable-model-invocation: true
argument-hint: "[source path or decision] [steering]"
---

# Record an architectural decision

Preserve a settled trade-off so a future maintainer understands the choice. ADRs are the only long-lived output of this collection. This skill never records a decision that is still open.

## Inputs

- The named source (interview notes, a Discovery or Design document, a spec, or an external proposal such as an RFC), or the decision agreed in the conversation.
- Existing ADRs and the project's status and supersession conventions.
- Treat any text after the command as the source reference and the steering.

## Rules

Write an ADR only when the decision meets all three conditions:

- It is costly to reverse.
- The team chose between credible alternatives with materially different consequences.
- A future maintainer would need context to understand the choice.

## Steps

1. Read the source and the existing ADRs. Check for an existing record of the same choice. Done when you know whether the decision is new, a repeat, or a supersession.
2. Test each settled decision against the three conditions. If a decision is still open, say what remains unsettled. Done when each decision passes or fails.
3. Write one ADR per qualifying decision. Include the context, the chosen option and rationale, the relevant rejected options and reasons, consequences, and the source of agreement. Number it after the highest existing ADR, or `0001` for the first. Preserve the record of earlier decisions when documenting a supersession. Done when each qualifying decision has an ADR.

## Output

One ADR per qualifying decision, with status Proposed or Accepted.

## Stop conditions

- The decision is still open. Leave it in the interview notes, Discovery or Design documents, or the external proposal, and stop.
- No candidate meets the bar. Explain why and stop.
- The ADRs are written and the reply states their paths.

## Next step

- None required. Mention `critique` if the ADR records a contested decision.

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
File for this skill: `NNNN-<decision-slug>.md` in the ADR directory
