---
name: to-spec
description: Turn an agreed brief, design, or interview into a Markdown specification with observable behavior and testable acceptance criteria.
---

# Write a spec

Use the named source, or the agreement already reached in the conversation. Read existing contracts, relevant tests, and ADRs to establish the baseline. Resolve a missing named source or a material disagreement about the contract before drafting.

Write the problem and intended outcome, scope, observable behavior, applicable public interfaces and compatibility promises, and acceptance criteria. Describe what callers or operators can observe, including relevant failures and boundaries. Use the established project vocabulary. Capture agreed public contracts here and leave internal design choices for implementation planning.

Give each acceptance criterion a stable ID such as `AC-01` and a concrete input or situation with an expected result. Preserve IDs when revising existing criteria and assign fresh IDs to new ones. Cite the source of the agreement where another reader can find it.

Use the requested destination or the project’s established convention. Otherwise save to `docs/changes/<topic-slug>/spec.md`, reusing the topic directory when the source is already there. For a read-only checkout, return the draft and intended path in chat. Treat tracker publication as a separate action that requires a user request.
