# ADR template

Copy the block below into `NNNN-<decision-slug>.md` in the ADR directory. Keep the headings and their order. Replace every `{placeholder}`. Write "Not stated in the source" or "None" under a heading instead of deleting it. Delete the `<!-- -->` guidance comments when you fill the template. If the project's existing ADRs use another template, follow theirs.

Rules:

- The number is the highest existing number plus one, zero-padded to four digits. Never reuse a number.
- The status is Proposed unless the source of agreement shows agreement, which makes it Accepted. Later it becomes `Superseded by NNNN` or Deprecated, and only the status line changes.
- The source of agreement is a commit permalink, or `<sha>:<path>` when the repository has no remote.

````markdown
# {NNNN}. {The decision, stated as a sentence}

| Field | Value |
| --- | --- |
| Status | Proposed |
| Date | {YYYY-MM-DD} |
| Deciders | {names or roles} |
| Source of agreement | [{document} {D-xx}]({commit permalink}) |
| Supersedes | {NNNN, or "None"} |
| Superseded by | None |

## Context

{The forces that made a decision necessary: the problem, the constraints, and the facts that mattered. One paragraph is enough when they are simple.}

## Decision

We will {the decision, in one or two sentences}.

## Options considered

- **{Chosen option} (chosen).** {why it won}
- **{Rejected option}.** {why not}

## Consequences

- **Easier:** {what this makes easier}
- **Harder:** {what this makes harder or rules out}
- **Follow-up work:** {work this creates, or "None"}
- **Risks:** {what could go wrong, or "None"}

## Revisit when

{The observable signal that should reopen this decision, such as a traffic threshold, a contract renewal, or a feature that would invert the trade-off.}
````
