---
name: technical-research
description: Investigates a technical question that informs a decision and writes a short, cited research note, running a small experiment when behavior must be observed. Use when a choice depends on library or API behavior, versions, limits, performance, or other facts nobody has checked. Not for choices a person must make (use design-interview).
argument-hint: "[question or change folder] [steering]"
---

# Technical research

Find the facts a decision depends on and record them with sources. The note is read next by whoever makes the decision, usually through `design-interview` or `to-adr`. This skill never makes the decision itself and never changes production code.

## Inputs

- The question and the decision it informs.
- The versions, environment, and constraints that could change the answer.
- Treat any text after the command as the source reference and the steering.

## Steps

1. State the decision the research will inform. Identify the versions, environment, or constraints that could change the answer. Check any existing research and relevant code before widening the search. Done when the decision and its versions are written down.
2. Use the sources that own the claim, such as the implementation and its tests, official documentation for the relevant version, specifications, or original studies. Cite consequential claims where they appear. Label observations, inferences, and open questions. Done when every claim has a citation or a label.
3. When choosing between options depends on runtime behavior, specify the smallest experiment that would distinguish them and define its pass/fail observation. Run it when the request and environment permit. Record the setup, command or procedure, result, and limits. Done when the experiment has a result, or the note states the uncertainty it leaves.

## Output

A concise note that starts with the artifact header (Status, Sources, Decision owners, Updated). It holds the question and constraints, findings and evidence, unresolved uncertainty, and a recommendation tied to the decision. Status is Draft until every question is answered or listed as unknown, then Final.

## Stop conditions

- Every question in scope has a cited answer or is listed as unknown.
- The question cannot be answered with the available sources. State what would answer it.

## Next step

- `design-interview` when the evidence leaves a trade-off that a person must decide.
- `to-adr` when the decision is settled and meets the ADR bar.
- `to-spec` when behavior is now agreed.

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
File for this skill: `research.md` (a second note in the same folder is `research-<topic>.md`)
