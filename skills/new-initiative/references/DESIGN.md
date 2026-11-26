# Design template

Copy the block below into `design-<milestone>.md`. Keep the headings and their order. Replace every `{placeholder}`. Write "None" under a required heading instead of deleting it. Delete the `<!-- -->` guidance comments when you fill the template.

The Design describes the chosen direction as a system. Leave out slices, acceptance criteria, and tasks: `to-spec` and `to-plan` write those from the approved Design.

````markdown
# Design: {initiative name}, {milestone}

| Field | Value |
| --- | --- |
| Status | Draft |
| Sources | [project](./project.md) at `{sha}`, [discovery](./discovery-{milestone}.md) at `{sha}` (Approved) |
| Decision owners | {names or roles} |
| Approvers | {names, from the Project's approvers for Design} |
| Updated | {YYYY-MM-DD} |

## Goals and non-goals

- **Goals:** {what this design must achieve, tied to the milestone outcome}
- **Non-goals:** {what it deliberately does not attempt}

## Selected direction

{One paragraph, with a link to the proposed direction in the approved Discovery. Do not reopen the choice.}

## Components and responsibilities

| Component | New or existing | Responsibility | Owner |
| --- | --- | --- | --- |
| {component} | {new, or existing at `path`} | {what it does in this design} | {team} |

## Interactions

```mermaid
flowchart LR
  A[{component}] -->|{call or event}| B[{component}]
```

<!-- At most six nodes. Describe anything larger in prose. -->

## Data and state

{What is stored, where, and who owns it.}

<!-- With three or more lifecycle states, retries, or concurrent actors, add the transition table. -->

| From | Event | To | Invariant |
| --- | --- | --- | --- |
| {state} | {event} | {state} | {what must stay true} |

Dead ends: {states with no way out, and whether that is intended; or "None"}

## Failure handling

| Dependency | Error response | Timeout | Partial failure |
| --- | --- | --- | --- |
| {service or store} | {what the system does} | {limit and what happens} | {what is left behind and how it recovers} |

## Security, privacy, and compliance

{Data classification, access control, retention, audit. Write "Not applicable: {reason}" for any that do not apply.}

## Observability and success measurement

- **Success measure:** {the Project outcome measure, and how this design reports it}
- **Signals:** {metrics, logs, and alerts that show the design working or failing}

## Rollout and migration

{The order of delivery, feature flags, and data or client migration, at the level of milestones, not tasks.}

## Risks

| Risk | Likelihood | Impact | Mitigation |
| --- | --- | --- | --- |
| {risk} | {low, medium, high} | {…} | {…} |

## Open questions

| Question | Owner | Blocks |
| --- | --- | --- |
| {question} | {name or role} | {…} |

## Candidate ADRs

| Decision | Costly to reverse | Real trade-off | Surprising without context |
| --- | --- | --- | --- |
| {decision} | {yes or no: why} | {yes or no: which options} | {yes or no: what a reader would expect} |

## Approval log

| Stage revision | Approver | Role | Date | Evidence (verbatim words or link) | Conditions |
| --- | --- | --- | --- | --- | --- |
| {commit SHA, or "draft of YYYY-MM-DD"} | {name} | {role} | {YYYY-MM-DD} | {"quoted words" or link} | {conditions, or "None"} |

Feedback that is not approval: {who said what, and when; or "None"}

Revisions:

| Date | Change | In substance | Effect |
| --- | --- | --- | --- |
| {YYYY-MM-DD} | {what changed} | {yes or no} | {stages set to Needs re-approval, or "None"} |
````
