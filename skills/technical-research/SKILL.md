---
name: technical-research
description: Investigate a technical question that informs a decision and produce a short, sourced Markdown research note.
---

# Technical research

State the decision the research will inform. Identify the versions, environment, or constraints that could change the answer. Check any existing research and relevant code before widening the search.

Use the sources that own the claim, such as the implementation and its tests, official documentation for the relevant version, specifications, or original studies. Cite consequential claims where they appear. Label observations, inferences, and open questions so a reader can judge how much weight to give each one.

When choosing between options depends on runtime behavior, specify the smallest experiment that would distinguish them and define its pass/fail observation. Run it when the request and environment permit. Record the setup, command or procedure, result, and limits. If the run is unavailable, state what uncertainty it leaves.

Write a concise note with the question and constraints, findings and evidence, unresolved uncertainty, and a recommendation tied to the decision. Use the requested destination or the project's established convention. Otherwise save to `docs/changes/<topic-slug>/research.md`. For a read-only checkout, return the Markdown and intended path in chat.
