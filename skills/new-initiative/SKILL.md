---
name: new-initiative
description: Takes a cross-team initiative through Project, Discovery, and Design documents, one stage per run, with readiness criteria, an approval log, and an approval gate that only a listed decision maker can pass. Use when the user starts a larger initiative that needs Product and Engineering alignment, or wants to advance, revise, or record approval for an initiative stage. Not for a single change with settled scope (use design-interview and to-spec).
disable-model-invocation: true
argument-hint: "[initiative folder or name] [milestone] [steering]"
---

# New initiative

Take a larger initiative from outcome to system direction, one approved stage at a time: Project for why and what, Discovery for the options for one milestone, and Design for the chosen direction. Each stage document is read next by its decision makers, and the approved Design is the source for `to-spec`. Approval belongs to people. This skill never approves a stage, and writing, formatting, or reviewing a document never counts as approval.

## Inputs

- The initiative's name or change folder, and any existing stage documents.
- The Product owner, the Engineering owner, and the approvers for each stage. One person may hold several roles.
- The milestone, when there is more than one.
- Treat any text after the command as the source reference and the steering.

## Rules

- **One stage per run.** An explicit revision targets the document that owns the requested change, including an Approved document. For ordinary progression, work on the first stage awaiting work. A later stage needs every earlier stage Approved.
- **Each stage stays at its own level.**

  | Stage | Holds | Must not hold |
  | --- | --- | --- |
  | Project | Problem, users, outcomes and measures, scope and exclusions, requirements, milestones | Any technical approach |
  | Discovery | Options and trade-offs for one milestone, including the status quo | APIs, schemas, or task lists |
  | Design | The chosen direction's components, interactions, failure handling, and success measures | Slices, acceptance criteria, or tasks, which belong to `to-spec` and `to-plan` |

- **Readiness before review.** A stage becomes Awaiting approval only when it is ready:
  - Project: scope, exclusions, milestones, and measurable outcomes are specific enough to choose one milestone for Discovery, and each stage has named approvers.
  - Discovery: the options include the status quo and at least one credible alternative, all compared on the same criteria. Evidence gaps are closed with `technical-research` or listed. The proposed direction says what it gives up.
  - Design: every component and interaction of the chosen direction is described, each dependency has failure handling, success has a measure, and every open question has an owner.
- **Critique before approval.** Use a fresh read-only reviewer for `critique` when available. The version presented for approval must cover any substantive changes agreed during alignment.
- **What counts as approval.** Only an explicit approval from a decision maker listed for that stage, given in this conversation or in a linked written record. Record it in the approval log with their verbatim words or the link. An ambiguous reply such as "looks good?" is feedback, not approval. When the person replying is not a listed decision maker, record their input as feedback and ask for the decision maker's approval.
- **Revisions keep history.** When you revise a document, keep the approved content and record each change in the revisions table. Never rewrite what was approved without a record.
- **Downstream invalidation.** When an Approved stage changes in substance (scope, outcomes, options, the chosen direction, or anything else a decision maker approved), set it back to Draft. Mark every later stage that relied on it **Needs re-approval**, and list them in the reply. Typo and formatting fixes are not changes in substance.
- **State-heavy designs.** A design with three or more lifecycle states, retries, or concurrent actors includes a transition table that names the invariants and any dead ends. pstack's `statechart` skill can help, and is optional.
- **Evidence.** Cite current-state claims and option evidence: code as `path:line` at a named revision, other repositories by a permalink pinned to a commit, documentation by URL plus version. Label each claim **Code shows**, **Documented**, **Authors stated**, **Inferred**, or **Not verified**.
- **Stay small when it is small.** If the work shows that the initiative is really one code change, stop and recommend `design-interview` plus `to-spec`, or pstack directly.
- **No index file.** The document headers are the source of truth, and every reply computes the stage table from them.

## Steps

1. Find the initiative's folder and read the header of each stage document. Identify the decision makers. Ask which milestone to work on when more than one is plausible. Done when the milestone and the decision makers are known.
2. Select the stage. For an explicit revision, locate the named stage or the document that owns the change, check its prerequisites, and go to step 4. For ordinary progression, select the first stage that is not Approved. If a requested later stage is blocked, report the missing approval and stop. If all are Approved, point to the approved Design for `to-spec` and stop. Done when one stage is selected or the next action is reported.
3. If the stage is Awaiting approval, ask its listed decision makers for a decision, and record the reply in the approval log. On an approval, set the stage to Approved and stop. On feedback, continue with step 4. Done when the reply is recorded.
4. Draft or revise the stage from its template: [PROJECT.md](references/PROJECT.md), [DISCOVERY.md](references/DISCOVERY.md), or [DESIGN.md](references/DESIGN.md). Keep the headings in order, fill every placeholder, and write "None" for empty sections. When revising an Approved stage, preserve the approval log, record the change, apply the downstream invalidation rule, report the resulting statuses, and stop. A typo or formatting correction keeps its approval. Done when the stage is filled or the approved-stage revision is recorded.
5. Check readiness. If an item fails, keep the stage Draft, list the missing items, and stop. Done when every readiness item passes, or the gaps are reported.
6. Run `critique`, resolve its findings, and use one `design-interview` round for open decisions. If alignment changes the draft in substance, apply the agreed edits and run `critique` again on that revision. Recheck readiness after the edits. If a finding or readiness gap remains unresolved, keep the stage Draft, report the gap, and stop. Done when the revised draft passes review and readiness, or the gaps are reported.
7. Set the status to Awaiting approval and name the approvers in the reply. Done when the header shows the new status.

## Output

`project.md`, `discovery-<milestone>.md`, or `design-<milestone>.md`, filled from its template. Each starts with the artifact header. Statuses: Draft → Awaiting approval → Approved, or Needs re-approval. Every reply ends with the stage table:

| Stage | File | Status | Approvers | Next action |
| --- | --- | --- | --- | --- |
| {Project, Discovery, or Design} | {path} | {status} | {names or roles} | {what happens next, and who acts} |

## Stop conditions

- **Awaiting approval.** The stage is ready. Ask its decision makers to approve, and stop. Do not start the next stage.
- **Approved.** Record the approval and stop. The next stage starts in a later run.
- **Feedback from a non-approver.** Record it as feedback, ask the listed decision maker for a decision, and stop.
- **Not ready.** List the readiness gaps. The stage stays Draft.
- **Re-approval needed.** List every stage now marked Needs re-approval.
- **Too small.** Recommend `design-interview` plus `to-spec`, or pstack directly.

## Next step

- After Design approval, `to-spec` with the Design document as its source. It writes into the same change folder, as `spec-<milestone>.md` when the initiative has more than one milestone.
- `to-adr` for each Design decision that meets the ADR bar.
- `technical-research` for a Discovery evidence gap.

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
