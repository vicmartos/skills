---
name: critique
description: Review an RFC, specification, or implementation plan for substantive weaknesses and suggest prioritized revisions.
---

# Critique a document

Read the full document, the user’s review question if supplied, and the sources needed to assess its claims. Ask for the document when it cannot be identified from context.

- For an RFC, review the problem, credibility of the alternatives, evidence behind the recommendation, and unresolved trade-offs.
- For a spec, look for ambiguous outcomes, missing failure and compatibility cases, and acceptance criteria that a reviewer cannot verify.
- For a plan, trace coverage back to the source contract or brief. Check dependency order, compatibility and migration steps where relevant, and verification for each slice.

Return findings in descending impact. For each, name the location or passage, explain the practical consequence, and propose the smallest useful revision. Label disputed claims that need code evidence or an experiment. If no substantive findings remain, report that and identify any material evidence you could not inspect. Keep the review in chat and leave the source document as written.
