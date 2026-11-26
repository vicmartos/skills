---
name: to-adr
description: Write an Architecture Decision Record for a settled choice with a meaningful trade-off that future maintainers need to understand.
---

# Record an architectural decision

Read the named source or the decision agreed in the conversation. Check relevant ADRs for an existing record of the same choice and follow the project’s status and supersession conventions.

Write an ADR when the decision meets all three conditions:

- It is costly to reverse.
- The team chose between credible alternatives with materially different consequences.
- A future maintainer would need context to understand the choice.

If the decision is still open, say what remains unsettled and leave it in the RFC or interview notes. If no candidate meets the bar, explain why and finish there.

Write one ADR per qualifying decision. Include the context, the chosen option and rationale, the relevant rejected options and reasons, consequences, and the source of agreement. Preserve the record of earlier decisions when documenting a supersession.

Use the requested destination or the project’s established convention. Otherwise save to `docs/adr/NNNN-<decision-slug>.md`, using the next number after the highest existing ADR, or `0001` for the first. For a read-only checkout, return the draft and intended path in chat. Treat tracker publication as a separate action that requires a user request.
