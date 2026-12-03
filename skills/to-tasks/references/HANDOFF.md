# pstack handoff

The handoff is the prompt the user pastes into pstack to start the implementation. It follows the five parts of a good pstack brief: the goal, the check that says it is done, the proof to show, what is already known, and the real constraints. Write it so that pstack could start from a fresh checkout without reading this conversation.

## Format

```text
Cursor:      /poteto-mode Implement {S2/T-01, or S2} in {repo}.
Claude Code: /pstack:poteto-mode Implement {S2/T-01, or S2} in {repo}.

Goal: {one sentence, from the task outcome}
Done when: {pass/fail check}
Show me: {evidence to return: changed paths, exact command and result, observed values, any unmet AC}
Context: {repo}, code branch {branch} at {sha}. {Verified starting facts and dependency evidence.}
{Task IDs in order, outcomes, checks and expected values. Include the spec or plan details needed for those checks.}
Constraints: {real constraints}. Stop after {T-01 or S2} for review.
If {the dependency's produced interface} is missing at this revision, report the blocker and stop.
```

The two command lines carry the same instruction. The user pastes the one for their tool, followed by the brief.

## Rules

- **Goal first.** One sentence that says what changes for a user or caller, taken from the task outcome.
- **Done when is a check.** A command or observation with a pass condition, not "implement X".
- **Show me lists values.** Name the expected values, such as "invoice count 1", so the reviewer can compare them with what comes back.
- **Do not list pstack skills or playbooks.** pstack chooses its own tools, and naming them is a known pitfall.
- **No mechanism.** Leave out how to build it. The only exception is a reproduction that protects a contract or a known regression.
- **Exactly one stop point.** pstack proceeds on reversible work without asking, so the stop point is the only place it pauses for review.
- **New or edited briefs go inline.** Include the starting context, tasks, constraints, checks, and evidence needed through the stop point. The worker should be able to start with the pasted block and the pinned code. If remote access to the code revision is unverified, say so.
- **File references are an option for an existing brief.** Before sending paths, verify that the worker's remote advertises a branch containing the pinned SHA. For example, read the branch tip with `git ls-remote --heads <remote> refs/heads/<branch>` and verify `git merge-base --is-ancestor <sha> <advertised-tip>` using local objects. From the repository root, compare `git rev-parse --verify '<sha>:<path>'` with `git hash-object --path='<path>' -- '<path>'` for each required brief, spec, and plan file after edits are saved. Use references only when the checks succeed and the object IDs match. Otherwise send the self-contained inline handoff. This also covers a missing file, a stale copy, or an offline remote.
- **How much one handoff covers.** Start at the first Ready task and run through the tasks in order. End at the first task whose stop point is "after this task", or at the slice check. One slice usually needs one handoff.

## Example

A synthetic example for a CSV export in a reporting service:

```text
Cursor:      /poteto-mode Implement S1 in reports-api.
Claude Code: /pstack:poteto-mode Implement S1 in reports-api.

Goal: Account admins can download the monthly usage report as a CSV file.
Done when: `make test-contract RUN=TestUsageExportCSV` passes and a manual
GET /reports/usage.csv?month=2026-10 against the dev stack returns 200 with
the agreed header row.
Show me: the changed paths; the exact test command and its result; the first
three lines of the downloaded file; any AC you could not meet.
Context: reports-api, main at 71ac3f4. The report query lives in
internal/reports/usage.go. S1 has no dependencies.
T-01: An account admin requesting the October 2026 CSV gets HTTP 200,
the header account_id,month,units and rows for that account and month.
An authenticated non-admin gets HTTP 403. Cover both in TestUsageExportCSV.
T-02: Run the contract test and the dev-stack request above. Return the
status, header, and sample rows for the admin, and the non-admin status.
Constraints: Keep the JSON endpoint's response unchanged. Stop after S1 for
review.
If the existing report query at internal/reports/usage.go is missing at this
revision, report the blocker and stop.
```
