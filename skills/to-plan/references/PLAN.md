# Plan template

Copy the block below into `plan.md`. Keep the headings and their order. Replace every `{placeholder}`. Write "None" under a required heading instead of deleting it. Delete the `<!-- -->` guidance comments when you fill the template.

ID rules:

- Define each slice ID once, in its `###` heading, so that `grep -n "S2 "` finds one definition.
- Never renumber or reuse an ID. Mark a removed slice in place: `~~S3~~ Removed {YYYY-MM-DD}: {reason}`.
- Position sets the order, not the number. A slice inserted between S2 and S3 takes the next unused number, such as S5.
- Refer to another document by ID plus a relative link, such as `[AC-02](./spec.md)`. Every slice names the ACs it covers.
- A slice's status is Planned, In progress, or Done. Done always links its evidence.

````markdown
# Plan: {change name}

| Field | Value |
| --- | --- |
| Status | Draft |
| Sources | [spec](./spec.md) at `{sha}` |
| Decision owners | {names or roles} |
| Updated | {YYYY-MM-DD} |

## Summary

{two to four sentences: what the slices deliver together, and in what order}

## Approach

- **{key choice}.** {why, in one or two sentences} {ADR link, if one records it}
- **Rejected: {option}.** {why not}

## Dependency graph

```mermaid
flowchart LR
  S1 --> S2
```

{Which slices can run in parallel, or "None: the slices run in order."}

## Coverage matrix

| AC | Slices |
| --- | --- |
| [AC-01](./spec.md) | {S1} |

Slices that cover no AC: {each prerequisite slice and the check that proves it, or "None"}

## Slices

### S1 — {outcome in a few words}

- Status: Planned
- Outcome: {the observable result a reviewer can demonstrate}
- Covers: {AC-01, AC-02}
- Depends on: {slice IDs and what each one provides, or "none"}
- Consumes / Produces: {exact interface names}
- Touches: {modules or boundaries, not a file list}
- Compatibility and migration: {what existing data or callers need, or "None"}
- Verification:

  | Check | Kind | Command or procedure | Passes when |
  | --- | --- | --- | --- |
  | {what it checks} | {unit, integration, live, or perf} | `{command}` | {pass condition} |

- Review gate: {yes, and why; or no}

<!-- When to-tasks marks a slice Done, the status line reads: Status: Done — [evidence](link to the merged PR or commit) -->

## Shared verification setup

{How to run the checks locally and in CI: services to start, environment variables, the commands. Write it once and refer to it from the slices.}

## Risks and open questions

| Item | Kind | Owner | Affects |
| --- | --- | --- | --- |
| {risk or question} | {risk, or question} | {name or role} | {slice IDs} |

## Change log

| Date | Change | Slices | Reason |
| --- | --- | --- | --- |
| {YYYY-MM-DD} | {added, removed, or re-scoped} | {slice IDs} | {why} |
````
