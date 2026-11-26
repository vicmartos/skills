---
name: design-interview
description: Interview the user to settle future behavior or a design choice, including domain vocabulary and trade-offs.
---

# Design interview

Start from the user’s goal and constraints. Read the relevant code, glossary, tests, and ADRs to establish current behavior and vocabulary. Surface any mismatch between that evidence and the proposed behavior.

Ask questions in dependency order. In each round, ask only about choices whose prerequisites are settled. Explain what changes with each choice and recommend a default with a reason. Use a concrete scenario when a term, boundary, or failure case could mean different things to different readers. Wait for the user’s answers before building on them.

Close with agreed decisions, vocabulary, and open questions with owners where known. Keep proposed defaults marked as proposals until accepted. If the user needs a durable contract or architectural record, identify which settled decisions are ready to carry into it.

Return the summary in chat by default. If asked to save it, use the requested destination or the project’s established convention. Otherwise save to `docs/changes/<topic-slug>/interview.md`. For a read-only checkout, return the draft and intended path in chat.
