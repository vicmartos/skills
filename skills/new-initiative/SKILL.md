---
name: new-initiative
description: Aligns Product and Engineering on a larger initiative through Project, Discovery, and Design documents, one stage per run, each with an explicit approval gate. Use when the user starts a cross-team initiative, needs a project brief, or wants to advance an initiative to its next stage. Not for a single change with settled scope (use design-interview and to-spec).
disable-model-invocation: true
argument-hint: "[initiative folder or name] [milestone] [steering]"
---

# New initiative

Take a larger initiative from outcome to system direction, one approved stage at a time. Each stage document is read next by its decision makers, and the approved Design is the input to `to-spec`. This skill never approves a stage on anyone's behalf.

## Inputs

- The initiative and any existing stage documents.
- Who owns the Product and Engineering decisions. One person may own both.
- The milestone to work on, when there is more than one.
- Treat any text after the command as the source reference and the steering.

## Rules

| Stage | What to write |
| --- | --- |
| Project | User outcome, success measures, scope, exclusions, milestones, and decision makers. |
| Discovery | One milestone's constraints, credible options, evidence and trade-offs, and the proposed direction. |
| Design | The selected direction, components and interactions, important failure cases, and how success will be measured. |

- Work on one stage per invocation.
- Change the status to Approved only when an authorized decision maker explicitly approves that stage.

## Steps

1. Locate the initiative and any existing stage documents. Identify the decision makers. Ask which milestone to work on when there is more than one plausible choice. Done when the stage and milestone are known.
2. Use the first stage without recorded approval for the selected milestone. A named later stage requires approval of its predecessors. Done when exactly one stage is selected.
3. Draft or revise that stage. Mark it Awaiting approval when it is ready for review. Done when the document is saved with its status.
4. If the stage is already awaiting approval, ask for a decision or revise it using the feedback supplied. Record who approved it and any conditions. Done when the approval or the feedback is recorded.

## Output

Each stage document starts with the artifact header (Status, Sources, Decision owners, Updated). Statuses are Draft, Awaiting approval, Approved, and Needs re-approval.

## Stop conditions

- The stage is marked Awaiting approval. End the invocation there.
- The stage is approved. Record the approval and end the invocation. A later invocation advances to the next stage.

## Next step

- After Design approval, `to-spec` with the Design document as its source.
- `to-adr` for each Design decision that meets the ADR bar.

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
File for this skill: `project.md`, `discovery-<milestone>.md`, or `design-<milestone>.md`, with a lowercase hyphenated milestone slug
