# Checklists by artifact

Apply the list for the document's type in the full-context pass, on top of the general categories. Each item states what a sound document does. A failed item becomes a finding only when you can quote the passage that fails it.

## Interview notes (`interview.md`)

- Every decision has an ID, a reason, and who decided it. No recommendation is recorded as a decision without an acceptance.
- No decision depends on an open question.
- Each open question has an owner and says what it blocks.
- Each vocabulary term has one meaning and lists the aliases to avoid. No term conflicts with the project glossary.
- Every fact about current behavior is cited or labelled Not verified.
- Each candidate ADR passes all three tests: costly to reverse, a real trade-off, and surprising without context.
- Status Agreed appears only when the frontier is empty.

## Research note (`research.md`)

- The note names the decision it informs and the options under consideration.
- The versions and environment match the project's lockfiles or manifests.
- Every question in scope has a cited answer, or is listed as unknown.
- Primary sources (source code, specifications, changelogs) support each material claim. A blog post or summary is never the only support.
- An experiment states its hypothesis and pass rule, and records the command, a raw output excerpt, and its limits.
- The recommendation gives a confidence level and what would change it.

## Project (`project.md`)

- Scope, exclusions, milestones, and measurable outcomes are specific enough to choose one milestone for Discovery.
- It contains no technical approach.
- Every outcome has a measure, and every milestone has exit criteria.
- The decision makers for each stage are named.
- Approval appears only in the approval log, with verbatim words or a link from a listed decision maker.

## Discovery (`discovery-<milestone>.md`)

- It covers one milestone, and links the Project at a revision instead of copying it.
- The options include the status quo.
- Every option has evidence, cost, and risk, and the comparison matrix uses the same criteria for each option.
- It names no APIs, schemas, or task lists.
- The proposed direction says what it gives up.
- Evidence gaps point to `technical-research`.

## Design (`design-<milestone>.md`)

- It links the approved Discovery decision instead of reopening it.
- Each dependency has failure handling for an error response, a timeout, and a partial failure.
- A state-heavy design (three or more lifecycle states, retries, or concurrent actors) has a transition table with its invariants and dead ends.
- Observability says how success will be measured, not only what will be logged.
- It contains no slices, acceptance criteria, or tasks.
- Security, privacy, and compliance each have content or a reason why they do not apply.

## Spec (`spec.md`)

- Every acceptance criterion can be observed at a named boundary, and can fail.
- Each rule covers all six lenses, with an AC or a "Not applicable" line that gives a reason.
- Every source decision maps to an AC or to Out of scope.
- The Change section cites today's behavior.
- No implementation detail appears unless the source agreed it as a public contract.
- The terms match the glossary and the source.
- No ID was renumbered or reused after the spec was Agreed.

## Plan (`plan.md`)

- Every AC appears in the coverage matrix, and every slice covers an AC or carries its own check.
- Every slice has at least one check with a command or procedure and a pass condition.
- What a slice Consumes matches what an earlier slice Produces, by exact name.
- No slice depends on a later slice.
- Migration and compatibility work sits in the slice that needs it.
- A change to how people interact with the system has a live check, not tests alone. A claimed speedup names its metric and baseline.
- A Done slice links its evidence.

## Tasks (`tasks-<slice>.md`)

- The readiness table checks each dependency in the plan, in git, and by its produced interface.
- Every starting-context fact has a `path:line` at the base revision.
- Every acceptance check is a command with a pass condition.
- The slice check covers every AC that the slice claims.
- Tasks describe outcomes. A reproduction appears only where it protects a contract or a known regression.
- The handoff pins the code revision, gives one stop point and the blocker line, and flags any uncertainty about access. The pasted block either contains the tasks and checks or references exact, verified copies available to the worker. It lists no pstack skills.

## ADR

- The decision passes all three tests, and it is settled in the linked source of agreement.
- The source of agreement is a commit permalink, not a path into a change folder.
- The rejected options are credible, and each has a reason.
- The consequences include what gets harder, not only what gets easier.
- Gaps say "Not stated in the source" instead of guessing.
- "Revisit when" names an observable signal.
- A superseded ADR changed only its status line.

## External proposal (RFC)

- The problem is stated before the solution, with evidence that it matters.
- The alternatives are credible, and include doing nothing.
- The evidence behind the recommendation is cited and checkable.
- The trade-offs and costs of the recommendation are explicit.
- Open questions have owners.
- The proposal says what would change the recommendation.
