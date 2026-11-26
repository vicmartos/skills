# Discovery template

Copy the block below into `discovery-<milestone>.md`. Keep the headings and their order. Replace every `{placeholder}`. Write "None" under a required heading instead of deleting it. Delete the `<!-- -->` guidance comments when you fill the template.

Discovery compares options for one milestone. Link the Project instead of copying it. Leave out APIs, schemas, and task lists.

````markdown
# Discovery: {initiative name}, {milestone}

| Field | Value |
| --- | --- |
| Status | Draft |
| Sources | [project](./project.md) at `{sha}` |
| Decision owners | {names or roles} |
| Approvers | {names, from the Project's approvers for Discovery} |
| Updated | {YYYY-MM-DD} |

## Milestone outcome

{One sentence, with a link to the milestone row in the Project. Do not copy its exit criteria.}

## Requirements in play

- {requirement from the Project, linked}

## Options

### Status quo

- **Description:** {what happens if nothing changes}
- **Evidence:** {citations}
- **Cost:** {…}
- **Risk:** {…}

### {Option name}

- **Description:** {…}
- **Evidence:** {citations, or "gap: see Evidence gaps"}
- **Cost:** {…}
- **Risk:** {…}

## Comparison matrix

| Criterion | Status quo | {Option A} | {Option B} |
| --- | --- | --- | --- |
| {criterion from the requirements} | {…} | {…} | {…} |

## Evidence gaps

| Gap | Affects | How to close it |
| --- | --- | --- |
| {missing fact} | {options or criteria} | {`technical-research` question, or the person who knows} |

## Proposed direction

**Direction.** {the option, and why}

**What it gives up.** {what the other options would have given}

## Open questions

| Question | Owner | Blocks |
| --- | --- | --- |
| {question} | {name or role} | {…} |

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
