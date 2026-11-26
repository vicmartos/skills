---
name: to-plan
description: Turns an agreed spec or brief into plan.md, a set of ordered vertical slices (S1) with statuses, a coverage matrix, dependencies, and pass/fail verification. Use when a spec is agreed and the work needs sequencing, or the user asks for an implementation plan. Not for a one- or two-file fix with an obvious approach (hand it to pstack) or for task briefs (use to-tasks).
disable-model-invocation: true
argument-hint: "[spec path or topic] [steering]"
---

# Write an implementation plan

Order the work into slices that can each be built, demonstrated, and reviewed on their own. `critique` reviews the plan next, and `to-tasks` turns one slice at a time into task briefs. This skill hands back the plan and stops. It never starts the implementation.

## Inputs

- The source: `spec.md`, or an agreed brief when there is no spec.
- The affected code paths, existing contracts, tests, and ADRs.
- An existing `plan.md` for the same change, when revising.
- Treat any text after the command as the source reference and the steering.

## Rules

- **Skip small work.** When the change touches one or two files and the approach is obvious, write no plan. Say so, and give a direct pstack handoff instead (format below).
- **Stop rather than guess.** When the source is missing, contradicts itself, or would make you invent behavior, do not fill the gap. If one question would unblock you, ask it with a recommended answer. Otherwise stop, list each gap with the decision it blocks, and name the skill that settles it (`design-interview` for decisions, `technical-research` for facts).
- **Settle facts yourself.** Answer technical unknowns with a throwaway prototype or `technical-research` before you write slices. Ask the user only about product or preference choices.
- **Slice shape.**
  - Slices are vertical. Each one goes through every layer it touches.
  - A finished slice can be demonstrated on its own.
  - A slice fits in one implementation session or one PR.
  - Prefactoring comes first: make the change easy, then make the easy change.
  - Do the riskiest unknown early.
  - Build the test harness in the first slice that needs it.
  - A wide mechanical change uses expand, then migrate in batches, then contract, instead of one vertical slice.
- **Consumes and Produces.** Name the exact interface (type, endpoint, event, column, flag) that one slice gives another. A later slice consumes only what an earlier slice produces or what already exists.
- **Verification proves the claim.** Every check has a command or procedure and a pass condition. Tests alone do not verify a change to how people interact with the system: add a live check that drives the real surface. When the plan claims a speedup, name the metric and its baseline.
- **Coverage.** Every AC maps to at least one slice, and every slice covers at least one AC. A prerequisite slice that covers none has its own check for what it establishes.
- **Evidence.** Cite each existing interface, test, or command that a slice relies on as `path:line`, at a named revision when it is not the working tree. Report a run only if you ran it. When a cheap, read-only check would settle a claim, run it instead of asking.
- **Status.** New slices start Planned. Only `to-tasks` moves a slice to In progress or Done, and Done always links evidence: a merged PR or a commit.
- **IDs.** Define each `S<n>` once, in its heading. Never renumber or reuse one. Position sets the order: a slice inserted between S2 and S3 takes the next unused number. After the plan is Agreed, record every slice added, removed, or re-scoped in the change log.

Direct pstack handoff, for the skip rule:

```text
Cursor:      /poteto-mode {one-line instruction} in {repo}.
Claude Code: /pstack:poteto-mode {one-line instruction} in {repo}.

Goal: {one sentence}
Done when: {pass/fail check}
Show me: {changed paths, the exact command and its result, anything unmet}
Context: {repo}, branch {branch} at {sha}. {verified facts, with path:line}
Constraints: {real constraints}. Stop after the fix for review.
```

## Steps

1. Read the source and its status. If the user named a spec you cannot find, ask for it. If the spec is still Draft, say so in the reply: you can draft the plan, but it cannot be Agreed before the spec is. Done when the source's ACs are listed.
2. Apply the skip rule. Done when you have decided to plan, or replied with a direct handoff.
3. Read the baseline: the affected code paths, contracts, tests, and ADRs. Settle open technical questions. Done when every question that shapes a slice is answered, or is listed with an owner.
4. Design the slices with the slice-shape rules. Done when each slice has an outcome that a reviewer can demonstrate, and the order respects every dependency.
5. Write `plan.md` from [PLAN.md](references/PLAN.md). Keep the headings and their order. Replace every `{placeholder}`. Write "None" instead of deleting a required section. When `plan.md` already exists, revise it in place and keep its IDs and statuses. Done when every section has content or says None.
6. Self-check, and fix what fails. Done when every answer is yes:
   - Does every AC appear in the coverage matrix, and does every slice cover an AC or carry its own check?
   - Does every slice have at least one check with a pass condition?
   - Does everything a slice Consumes appear in an earlier slice's Produces, or exist today?
   - Does every slice depend only on earlier slices?
   - Does migration and compatibility work sit in the slice that needs it?
7. Review the plan with the user. Ask: is each slice the right size, are the dependencies real, and should any slice be merged or split? Revise until the user agrees, then set the status to Agreed. Done when the user agrees or asks to stop.

## Output

`plan.md`, filled from [PLAN.md](references/PLAN.md). It starts with the artifact header, whose source is the spec at a named revision. The plan's status moves Draft → Agreed. Each slice's status moves Planned → In progress → Done.

## Stop conditions

- **Skipped.** The change is small and settled. Reply with the direct handoff. Write no file.
- **Source not found, or gaps.** Ask the one question, or list the gaps. Write nothing.
- **Written.** Reply with the path, the slices (ID, title, depends on), the coverage gaps if any, and the review questions. Then stop. Implementation starts only when the user says go.
- **Agreed.** The user agrees. Set the status to Agreed and stop.

## Next step

- `critique` on the plan.
- `to-tasks` for the first ready slice, or pstack directly (`/poteto-mode` in Cursor, `/pstack:poteto-mode` in Claude Code) when a slice is already as concrete as a task.
- `to-adr` for an approach decision that meets the ADR bar.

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
