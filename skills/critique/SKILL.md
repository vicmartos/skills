---
name: critique
description: Reviews interview notes, a Discovery or Design document, a spec, a plan, or an external proposal (RFC) and returns prioritized findings in chat. Use when the user asks to review, critique, or poke holes in one of these documents. Not for testing claims against running code (use pstack interrogate).
disable-model-invocation: true
argument-hint: "[document path] [review question]"
---

# Critique a document

Find the substantive weaknesses in a document before someone builds on it. The findings go to the document's author in chat. This skill never edits the document under review.

## Inputs

- The document, and the user's review question if supplied.
- The sources needed to assess its claims.
- Treat any text after the command as the source reference and the steering.

## Steps

1. Read the full document and the sources needed to assess its claims. Ask for the document when it cannot be identified from context. Done when the document and its sources are read.
2. Review by document type. Done when every check for the type has been applied.
   - For interview notes, Discovery or Design documents, or an external proposal (RFC), review the problem, the credibility of the alternatives, the evidence behind the recommendation, and unresolved trade-offs.
   - For a spec, look for ambiguous outcomes, missing failure and compatibility cases, and acceptance criteria that a reviewer cannot verify.
   - For a plan, trace coverage back to the source contract or brief. Check dependency order, compatibility and migration steps, and verification for each slice.
3. Rank the findings by impact. For each, name the passage, explain the practical consequence, and propose the smallest useful revision. Label disputed claims that need code evidence or an experiment. Done when every finding has a passage, a consequence, and a revision.

## Output

Findings in chat, in descending impact. Leave the source document as written.

## Stop conditions

- The findings are reported.
- No substantive findings remain. Report that and name any material evidence you could not inspect.

## Next step

- pstack's `interrogate` (`/interrogate` in Cursor, `/pstack:interrogate` in Claude Code) when code or an experiment can settle a disputed claim.
- The skill that wrote the document, to apply the revisions.
