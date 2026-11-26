# Spec template

Copy the block below into `spec.md`. Keep the headings and their order. Replace every `{placeholder}`. Write "None" under a required heading instead of deleting it. Delete the `<!-- -->` guidance comments when you fill the template.

ID rules:

- Define each `AC-NN` once, in its own `###` heading, so that `grep -n "AC-02"` finds one definition.
- Never renumber or reuse an ID. Mark a removed criterion in place: `~~AC-03~~ Removed {YYYY-MM-DD}: {reason}`.
- Position sets the order, not the number. A criterion added later takes the next unused number, wherever it sits.
- After the spec is Agreed, a changed criterion keeps its ID and gains a line `Modified {YYYY-MM-DD}: {what changed}`.
- Refer to another document by ID plus a relative link, such as `[D-03](./interview.md)`. Every AC names its source.

````markdown
# Spec: {change name}

| Field | Value |
| --- | --- |
| Status | Draft |
| Sources | [{interview, design, or brief}](./{file}) at `{sha}`, {conversation of YYYY-MM-DD} |
| Decision owners | {names or roles} |
| Updated | {YYYY-MM-DD} |

## Summary

**Problem.** {one to three sentences: who is affected and what goes wrong today}

**Outcome.** {one to three sentences: what is true after this change}

## Vocabulary

| Term | Meaning | Avoid |
| --- | --- | --- |
| {term} | {meaning, matching the project glossary} | {aliases that must not be used} |

## Scope

- {behavior this spec covers}

**Out of scope**

- {excluded behavior}: {reason, or the open question that owns it}

## Change

**Today.** {current behavior. Label and cite each claim: Code shows `path:line`, Tests cover `path:line`, Documented {link}}

**After this change.** {the new observable behavior, in a few sentences}

**Unchanged.** {behavior a reader might expect to change but that stays the same}

## Behavior

### {actor, such as "Event consumer" or "Operator"}

- **{Rule name}.** {the rule in one or two sentences} Source: [{D-xx}](./{file})

<!-- Optional: up to seven user stories, only when they clarify who acts. -->

## Interfaces and compatibility

- **Public contracts.** {APIs, events, CLI flags, metrics, or files that others depend on, and whether each one changes}
- **Versioning.** {how a version changes, or "None: no contract changes version"}
- **Migration.** {existing data or clients, and what happens to them}

## Acceptance criteria

Coverage lenses, six for each rule:

| Rule | Lens | Covered by |
| --- | --- | --- |
| {rule name} | 1. Happy path and who may act | {AC-01} |
| | 2. Unauthorized or invalid input, and which refusal wins | {AC-xx, or "Not applicable: {reason}"} |
| | 3. Empty, missing, and boundary values | {…} |
| | 4. Repeated, duplicate, out-of-order, and expired actions | {…} |
| | 5. Partial failure, concurrency, and rollback | {…} |
| | 6. Outbound calls: error response, connection failure, timeout | {…} |

### AC-01 — {the behavior in a few words}

Rule: {the rule this criterion checks}

- **Given** {starting state, with concrete values}
- **When** {one action at the boundary}
- **Then** {observable result, with concrete values}

<!-- Optional examples table, when one rule holds across varied inputs. One row is one case. -->

| {input} | {expected result} |
| --- | --- |
| {value} | {value} |

Boundary: {where the result is observed} · Lens: {1-6} · Source: [{D-xx}](./{file})

## Verification boundaries

| Boundary | ACs | Why this evidence is meaningful | Exists today |
| --- | --- | --- | --- |
| {such as "consumer integration test with a real store"} | {AC-01, AC-02} | {what it exercises that a smaller test would not} | {yes, `path`; or no, and which slice adds it} |

## Open questions

| Question | Owner | Blocks |
| --- | --- | --- |
| {question, or the `Q-xx` it comes from} | {name or role} | {AC IDs, or "nothing in this spec"} |

## Sources

- [{source document}](./{file}) at `{sha}`
- {code, documentation, or ADRs cited above, with their revision or version}
````
