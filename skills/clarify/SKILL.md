---
name: clarify
description: Explain how existing code behaves or why a past implementation decision was made. Use for focused questions about current behavior or its history.
---

# Clarify existing behavior

Identify the repository, revision, and behavior the user is asking about. Inspect the available context first. Ask one focused question if the target or revision remains ambiguous and would change the answer.

- For a behavior question, trace the relevant entry point through state changes and external boundaries. Read the closest tests and check configuration or version differences that could change the outcome.
- For a history question, follow the relevant change through Git, ADRs, or accessible PR discussion. Attribute the rationale to its source. Label any rationale inferred from the diff as an inference.

Answer in chat with the result first, followed by repository-relative paths with line numbers, commits, or links. Distinguish what the code establishes, what the tests cover, and what would require a runtime check. Stop when the question is answered or the remaining evidence gap is clear.
