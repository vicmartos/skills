# Tasks template

Copy the block below into `tasks-<slice>.md`. Keep the headings and their order. Replace every `{placeholder}`. Write "None" under a required heading instead of deleting it. Delete the `<!-- -->` guidance comments when you fill the template.

ID rules:

- Define each task ID once, in its `###` heading, as `{slice}/T-NN`, so that `grep -n "S2/T-01"` finds one definition.
- Never renumber or reuse an ID. Mark a removed task in place: `~~S2/T-02~~ Removed {YYYY-MM-DD}: {reason}`.
- Position sets the order, not the number. A task added later takes the next unused number.
- Refer to another document by ID plus a relative link, such as `[AC-02](./spec.md)` or `[S2](./plan.md)`. Every task names the ACs it covers.
- A task's status is Ready or `Blocked (by …)`, then Done. Done needs a row in the evidence log.

````markdown
# Tasks: {S2} — {slice title}

| Field | Value |
| --- | --- |
| Status | Ready |
| Sources | [plan § {S2}](./plan.md) at `{sha}`, [spec](./spec.md) at `{sha}` |
| Base revision | `{base branch}` at `{sha}` |
| Decision owners | {names or roles} |
| Updated | {YYYY-MM-DD} |

## Readiness

| Dependency | Plan status | Git evidence | Produced interface at base | Verdict |
| --- | --- | --- | --- | --- |
| {S1} | {Done} | {`git log` line, or PR link and merge commit} | {exact name at `path:line`} | {Ready, or Blocked: why} |

## Starting context

Verified at `{sha}`:

- **{fact}.** `{path:line}`: {signature, behavior, or command}

## Tasks

### {S2}/T-01 — {outcome in a few words}

- Status: Ready
- Covers: {AC-xx}
- Outcome: {the observable result}
- Scope: in {…} · out {…}
- Constraints: {real constraints only}
- Depends on: {task IDs, or "none"}
- Reproduction (contract or regression only): {test or script}; fails today because {…}. Or "None".
- Acceptance check: `{command}` passes when {…}
- Evidence to return: {changed paths, command output, observed values}
- Stop point: {after this task, or after the slice}

## Slice check

### {S2}/T-0N — Slice check

- Status: Ready
- Covers: {every AC in the slice's Covers line}
- Depends on: {every task above}
- Acceptance check: {each check in the plan's Verification table for this slice, as a command with its pass condition}
- Evidence to return: {the full command output and the observed values for each AC}
- Stop point: after the slice

## Handoff

```text
{the handoff block, filled from the handoff format}
```

## Evidence log

| Date | Task | Evidence | Meets the check |
| --- | --- | --- | --- |
| {YYYY-MM-DD} | {S2/T-01} | {PR, commit, or output link} | {yes; or no, and what is missing} |
````
