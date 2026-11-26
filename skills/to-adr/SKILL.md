---
name: to-adr
description: Screens the settled decisions in a source and writes an Architecture Decision Record for each one that is costly to reverse, a real trade-off, and surprising without context, numbered in the project's ADR directory. Use when an agreed decision should outlive the change, or the user asks for an ADR. Not for decisions that are still open (use design-interview).
disable-model-invocation: true
argument-hint: "[source path or decision] [steering]"
---

# Record an architectural decision

Preserve a settled trade-off so that a future maintainer understands why the system is the way it is. ADRs are the only long-lived output of this collection, and they outlive the change folder that produced them. This skill never records an open decision and never invents context.

## Inputs

- The source: interview notes, a Discovery or Design document, a spec, a plan, an external proposal (RFC), or a decision agreed in this conversation.
- The existing ADRs, the ADR index if there is one, and the project's ADR conventions.
- Treat any text after the command as the source reference and the steering.

## Rules

- **Three tests.** Write an ADR only when the decision passes all three:
  1. It is costly to reverse.
  2. It is a real trade-off: the team chose between credible options with materially different consequences.
  3. It would surprise a future maintainer without context.
- **What usually qualifies:** the architectural shape of a system, integration patterns between systems, technology choices with lock-in, ownership boundaries between teams or modules, deliberate deviations from the obvious path, constraints the code cannot show (legal, contractual, vendor), and rejected options that someone would propose again.
- **Settled only.** A decision is settled when the source records agreement: who agreed, and where. Otherwise it is open.
- **No invention.** Write "Not stated in the source" for context, options, or consequences that the source does not give. A short ADR is fine. One paragraph per section is enough when the context is simple.
- **Evidence.** When the context depends on code or documentation, cite it: code as `path:line` at a commit, documentation by URL plus version.
- **Numbering.** Scan the ADR directory for both `NNNN-slug.md` and `ADR-NNNN.md`. Take the highest number plus one, zero-padded to four digits. Never reuse a number, even after a gap. A number on an unmerged branch is provisional: if another branch merges the same number first, renumber before you merge.
- **Status.** Accepted only when the source shows agreement, otherwise Proposed. Later statuses are `Superseded by NNNN` and Deprecated.
- **Supersession.** The new ADR says "Supersedes NNNN". The old ADR gets a one-line status change only. Never rewrite its content.
- **Index.** Update the ADR directory's `README.md` or `index.md` if one exists. Do not create an index when the project has none.
- **Pinned sources.** Link the source of agreement by commit permalink, or by `<sha>:<path>` when the repository has no remote, because the change folder may be deleted later.
- **Project conventions win.** If the existing ADRs use another template or status vocabulary, follow it.

## Steps

1. Find the ADR directory with the rules under "Where to save", and read the existing ADRs and the index. Done when you know the directory, the highest number, and the conventions.
2. List every settled decision in the source. Test each one, and check whether an existing ADR already records the same choice. Done when each decision has a verdict: qualifies, fails a named test, open, or already recorded in a named ADR.
3. If nothing qualifies, stop with the screening list. Done when the reply holds the list, or at least one decision qualifies.
4. Pin the source of agreement. If the source file is not committed yet, ask the user to commit it first. If they decline, link its path and mark it "uncommitted on {YYYY-MM-DD}". Done when each ADR has a source link.
5. Write one ADR per qualifying decision from [ADR.md](references/ADR.md). Keep the headings and their order. Replace every `{placeholder}`. Write "Not stated in the source" or "None" instead of deleting a section. Done when each ADR has a number, a status, and a source of agreement.
6. Apply any supersession to the old ADR's status line, and update the index if one exists. Done when the old ADR and the index point to the new number.

## Output

One ADR per qualifying decision, filled from [ADR.md](references/ADR.md). The reply also holds the screening list:

| Decision | Source | Verdict |
| --- | --- | --- |
| {decision} | {document and ID} | {Qualifies: NNNN · Fails test 1: {why} · Open: {what is unsettled} · Already recorded: NNNN} |

## Stop conditions

- **Open.** The decision is still open. Write no ADR. Say what remains unsettled, and recommend `design-interview`.
- **Nothing qualifies.** Reply with the screening list. Write no ADR.
- **Already recorded.** Point to the existing ADR. If the decision has changed, offer to write a superseding ADR.
- **Written.** Reply with the screening list, the path and status of each new ADR, and a note if the numbers are provisional because the branch is unmerged.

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
