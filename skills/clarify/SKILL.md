---
name: clarify
description: Answers a question about how existing code behaves or why it was built that way, with cited evidence. Use when the user asks how something works today, why a past change was made, or what a commit, branch, or PR does. Not for deciding future behavior (use design-interview).
---

# Clarify existing behavior

Answer one focused question about current behavior or its history, with evidence another reader can check. The answer stays in chat. This skill never changes code, the checkout, or a PR.

## Inputs

- The question, and any repository, revision, path, commit, branch, or PR the user names.
- Treat any text after the command as the source reference and the steering.

## Steps

1. Identify the repository, revision, and behavior the user is asking about. Inspect the available context first. Ask one focused question if the target or revision remains ambiguous and would change the answer. Done when the target and revision are fixed.
2. For a behavior question, trace the relevant entry point through state changes and external boundaries. Read the closest tests and check configuration or version differences that could change the outcome. Done when each step of the behavior has a `path:line`.
3. For a history question, follow the relevant change through Git, ADRs, or accessible PR discussion. Attribute the rationale to its source. Label any rationale inferred from the diff as an inference. Done when every reason has a source or an "inferred" label.

## Output

Answer in chat with the result first, followed by repository-relative paths with line numbers, commits, or links. Distinguish what the code establishes, what the tests cover, and what would require a runtime check.

## Stop conditions

- The question is answered with evidence.
- The target or revision is still ambiguous after one question.
- The remaining evidence gap is clear and stated.

## Next step

- `design-interview` if the user now wants to change the behavior.
- `to-adr` if the history shows an unrecorded decision that meets the ADR bar.
