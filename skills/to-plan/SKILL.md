---
name: to-plan
description: Write an implementation plan from a spec or an agreed brief, with ordered slices, dependencies, and verification.
---

# Write an implementation plan

Use the named spec or brief. If a named spec cannot be located, resolve that input before drafting. When no spec is named or available, restate the agreed outcome and constraints, cite the brief or conversation, and list assumptions that affect the plan.

Inspect the affected code paths, existing contracts, tests, and relevant ADRs. Order the work into slices that each leave a result a reviewer can verify. Prefer increments that demonstrate the behavior end to end. Give prerequisite work its own slice when it unlocks later work, with a check for what it establishes.

For each slice, include:

- A stable ID such as `S1`, a deliverable, and the source criteria it covers or a reference to the agreed brief.
- Dependencies and the interfaces or data boundaries affected.
- The verification to run and the expected result.

Put rollout order, migration steps, and compatibility constraints in the slice where they apply. Check that every acceptance criterion is covered, the dependencies establish a workable order, and each slice has an observable result. Preserve existing slice IDs when updating a plan. Hand back the plan for review.

Use the requested destination or the project’s established convention. Otherwise save to `docs/changes/<topic-slug>/plan.md`, reusing the topic directory when the source is already there. For a read-only checkout, return the draft and intended path in chat. Treat tracker publication as a separate action that requires a user request.
