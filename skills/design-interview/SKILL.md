---
name: design-interview
description: Interviews the user in dependency-ordered rounds to settle future behavior, design choices, and domain vocabulary, and saves the agreed decisions. Use when a change has open decisions, the user says grill me or let us design this, or a request is too vague to act on. Not for explaining current code (use clarify) or writing the spec (use to-spec).
disable-model-invocation: true
argument-hint: "[topic or change folder] [steering]"
---

# Design interview

Settle the decisions a change needs before anyone writes a spec. The notes are read next by `to-spec` and `to-adr`. This skill never decides for the user and never writes code.

## Inputs

- The user's goal and constraints.
- The relevant code, glossary, tests, and ADRs.
- Treat any text after the command as the source reference and the steering.

## Steps

1. Read the relevant code, glossary, tests, and ADRs to establish current behavior and vocabulary. Surface any mismatch between that evidence and the proposed behavior. Done when current behavior is summarized with citations.
2. Ask questions in dependency order. In each round, ask only about choices whose prerequisites are settled. Explain what changes with each choice and recommend a default with a reason. Use a concrete scenario when a term, boundary, or failure case could mean different things to different readers. Wait for the user's answers before building on them. Done when no open choice has settled prerequisites.
3. Close with agreed decisions, vocabulary, and open questions with owners where known. Keep proposed defaults marked as proposals until accepted. Identify which settled decisions are ready for a spec or an ADR. Done when the user confirms the summary.

## Output

Interview notes that start with the artifact header (Status, Sources, Decision owners, Updated). Status is Draft until the user confirms shared understanding, then Agreed. Decisions use IDs `D-01` and open questions `Q-01`. Never renumber or reuse an ID.

## Stop conditions

- No open choice remains and the user confirms the summary.
- The user stops the interview. Save the open questions so a later run can resume.

## Next step

- `to-spec` for agreed behavior.
- `to-adr` for durable trade-offs.
- `new-initiative` when the scope needs Product and Engineering approval.
- pstack directly (`/poteto-mode` in Cursor, `/pstack:poteto-mode` in Claude Code) for a small settled fix.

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
File for this skill: `interview.md`
