# Interview notes template

Copy the block below into `interview.md`. Keep the headings and their order. Replace every `{placeholder}`. Write "None" under a required heading instead of deleting it. Delete the `<!-- -->` guidance comments when you fill the template.

ID rules:

- Define each `D-NN` and `Q-NN` once, in bold in the first column of its table, so that `grep -n "D-03"` finds one definition.
- A question keeps its `Q-NN` until it is answered. Its answer becomes the next `D-NN`, and the decision row names the question it answers.
- Never renumber or reuse an ID. Mark a reversed decision in place: `~~D-03~~ Reversed {YYYY-MM-DD} by D-09: {reason}`.
- Append later rounds to the same tables. Do not start a second interview file.
- Refer to another document by ID plus a relative link, such as `[AC-02](./spec.md)`.

````markdown
# Interview: {change name}

| Field | Value |
| --- | --- |
| Status | Draft |
| Sources | {conversation of YYYY-MM-DD}, {linked documents or threads} |
| Decision owners | {names or roles} |
| Updated | {YYYY-MM-DD} |

## Goal and constraints

**Goal.** {one sentence: what is true for users or callers when this change is done}

**Constraints.**

- {a constraint that is given, not decided here, with its source}

## Decisions

| ID | Decision | Reason | Decided by | Round |
| --- | --- | --- | --- | --- |
| **D-01** | {the decision, as a statement} | {why, in one sentence} | {name or role} (answer to {Q-01}) | {1} |

## Vocabulary

| Term | Meaning | Avoid |
| --- | --- | --- |
| {canonical term} | {meaning} | {aliases not to use, and why} |

Glossary changes: {terms to add or change in the glossary file, whether they are written or only proposed, and the owner; or "None"}

## Open questions

| ID | Question | Owner | Blocks |
| --- | --- | --- | --- |
| **Q-0N** | {question} | {name or role} | {decisions or documents it blocks, or "nothing in this change"} |

## Scenarios used

- {a concrete scenario used to settle a question} ({Q-xx})

## Candidate ADRs

| Decision | Costly to reverse | Real trade-off | Surprising without context |
| --- | --- | --- | --- |
| {D-xx}: {decision} | {yes or no: why} | {yes or no: which credible options} | {yes or no: what a reader would expect instead} |

## Ready for

- `to-spec`: {D-xx list, or "nothing yet"}
- `to-adr`: {D-xx list, or "nothing"}

## Evidence consulted

- **{Code shows, Tests cover, Documented, Inferred, or Not verified}** {fact}: `{path:line}` at `{sha}`
````
