---
name: to-tasks
description: Compile one ready implementation slice from an agreed plan into verifiable task briefs grounded in the current checkout.
---

# Turn a plan slice into tasks

Read the named plan or the plan agreed in the conversation. Use the requested slice, or take the first unfinished slice in plan order whose dependencies are satisfied. Check dependency status against available evidence. If the requested slice is blocked or no ready slice can be established, report the blocking dependency or missing evidence and stop.

Compare the slice with the current code and tests. If the plan conflicts with current code in a way that changes the agreed scope or behavior, surface the conflict before writing a brief. Break the slice into the smallest independently verifiable increments that still deliver useful behavior. A single task is enough when it has a coherent scope and check.

For each task, include its ID, plan slice, source criterion or brief reference, scope and constraints, blockers, acceptance check, and evidence to return. Use task IDs such as `T-01` within the slice and refer to them across documents as `S1/T-01`. Preserve existing IDs when revising. Include a literal command or reproduction when precision protects a public contract or a known regression. Otherwise give the implementer the observable outcome and let them choose the mechanism.

Use repository-relative paths and a revision or accessible source reference for any material a fresh checkout needs. End with the written brief and any remaining dependencies.

Use the requested destination or the project’s established convention. Otherwise save to `docs/changes/<topic-slug>/tasks-<slice>.md` using the slice ID in lowercase. Reuse the topic directory when the plan is already there. For a read-only checkout, return the draft and intended path in chat. Treat tracker publication as a separate action that requires a user request.
