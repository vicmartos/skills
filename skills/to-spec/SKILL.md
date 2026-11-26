---
name: to-spec
description: Turns agreed decisions from interview notes, an approved Design, or a brief into spec.md, a contract of observable behavior with stable, testable acceptance criteria (AC-01). Use when behavior is agreed and needs a written contract, or the user asks to write or revise the spec. Not for open decisions (use design-interview) or implementation order (use to-plan).
disable-model-invocation: true
argument-hint: "[source path or topic] [steering]"
---

# Write a spec

Write down agreed behavior as a contract: what callers and operators can observe, and the acceptance criteria that prove it. `critique` reviews the spec next, and `to-plan` slices it. This skill synthesizes what was agreed. It never interviews, never settles an open decision, and never chooses an implementation.

## Inputs

- The source: interview notes (`interview.md`), an approved Design (`design-<milestone>.md`), a brief, or decisions agreed in this conversation.
- The baseline: the code, tests, existing specs, and ADRs that the behavior touches.
- The project glossary, if there is one (`GLOSSARY.md`, `CONTEXT.md`, or `docs/glossary.md`).
- An existing `spec.md` for the same change, when revising.
- Treat any text after the command as the source reference and the steering.

## Rules

- **Stop rather than guess.** When the source is missing, contradicts itself, or would make you invent behavior, do not fill the gap. If one question would unblock you, ask it with a recommended answer. Otherwise stop, list each gap with the decision it blocks, and name the skill that settles it (`design-interview` for decisions, `technical-research` for facts). When three or more gaps affect the contract, recommend `design-interview` before any drafting.
- **Behavior, not mechanism.** Describe what is observable at a boundary: an API, a CLI, an event consumer, a UI. Function names, tables, and libraries belong in the plan, unless the source agreed them as a public contract.
- **Criteria follow [CRITERIA.md](references/CRITERIA.md).** Use Given/When/Then bullets in each `AC-NN` block. When the project already keeps executable `.feature` files, follow that convention instead.
- **Evidence.** Cite code as `path:line`, at a named revision when it is not the working tree. Label each baseline claim **Code shows**, **Tests cover**, **Documented**, **Inferred**, or **Not verified**. Report a test run only if you ran it. When a cheap, read-only check would settle a claim, run it instead of asking.
- **Vocabulary.** Use the glossary's terms. A source term that conflicts with the glossary is a gap.
- **IDs freeze once the spec is Agreed.** After that, a change adds a new AC or marks the old one modified, with a date. Never renumber or reuse an ID.
- **User stories are optional.** Write at most seven, and only when they clarify who acts.

## Steps

1. Read the source in full. If the user named a source you cannot find, ask for it. When the source is this conversation, quote each decision you rely on. Done when every decision you will use has an ID (`D-01`) or a quote.
2. Read the baseline: the code paths, tests, existing specs, and ADRs that the behavior touches. Done when you can describe today's behavior with a citation for each claim.
3. Find the gaps. Compare the source with the template sections and with the six coverage lenses in [CRITERIA.md](references/CRITERIA.md). Apply the stop rule. Done when no gap remains, or you have asked one question, or you have stopped with the gap list.
4. Draft the spec from [SPEC.md](references/SPEC.md). Keep the headings and their order. Replace every `{placeholder}`. Write "None" instead of deleting a required section. When `spec.md` already exists, revise it in place and keep its IDs. Done when every section has content or says None.
5. Write the acceptance criteria. Walk the six lenses for each behavior rule, and give each lens an AC or a line "Not applicable: {reason}". Name the boundary that proves each AC. Prefer the project's existing test seams, the highest seam that works, and as few seams as possible. Confirm an unusual seam with the user. Done when every rule has six lens entries and every AC names its boundary, lens, and source.
6. Self-check, and fix what fails. Done when every answer is yes:
   - Can every AC be observed, and can it fail?
   - Does every source decision map to an AC or to Out of scope?
   - Do the terms match the glossary?
   - Is the spec free of implementation detail that the source did not agree as a contract?
   - Do existing IDs keep their numbers?
7. Save with status Draft and reply. When the user explicitly agrees, set the status to Agreed and update the date. Done when the reply states the path, the status, the AC count, and the open questions.

## Output

`spec.md`, filled from [SPEC.md](references/SPEC.md), with criteria written to [CRITERIA.md](references/CRITERIA.md). It starts with the artifact header. The status moves Draft → Agreed → Superseded. Only the user's explicit agreement makes it Agreed. A spec becomes Superseded when a later spec replaces it; link the replacement in its header.

## Stop conditions

- **Written.** Reply with the path, status Draft, the AC count, the open questions with owners, and a recommendation to run `critique`.
- **Source not found.** Ask for the source. Write nothing.
- **One blocking gap.** Ask the question with a recommended answer. Write nothing until it is answered.
- **Several gaps.** Reply with a table of gap, decision it blocks, and skill that settles it. Write nothing. With three or more contract gaps, recommend `design-interview`.
- **Agreed.** The user agrees explicitly. Set the status to Agreed and stop.

## Next step

- `critique` on the spec, then `to-plan`.
- `to-adr` for an architectural decision that the spec surfaced.
- `design-interview` or `technical-research` when gaps stopped the run.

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
