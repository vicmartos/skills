---
name: new-initiative
description: Align Product and Engineering on a larger initiative through Project, Discovery, and Design, with one explicit approval gate per stage.
---

# New initiative

Locate the initiative and any existing stage documents. Identify who owns the Product and Engineering decisions. One person may own both. Ask which milestone to work on when there is more than one plausible choice.

Work on one stage per invocation. Use the first stage without recorded approval for the selected milestone. A named later stage requires approval of its predecessors.

| Stage | What to write |
| --- | --- |
| Project | User outcome, success measures, scope, exclusions, milestones, and decision makers. |
| Discovery | One milestone’s constraints, credible options, evidence and trade-offs, and the proposed direction. |
| Design | The selected direction, components and interactions, important failure cases, and how success will be measured. |

Mark a draft **Awaiting approval** when it is ready for review and end the invocation there. If the stage is already awaiting approval, ask for a decision or revise it using the feedback supplied. Change the status to **Approved** only when an authorized decision maker explicitly approves that stage. Record who approved it and any conditions, then end that invocation. A later invocation can advance to the next stage. Once Design is approved, identify it as the input for a behavior spec.

Use the requested destination or the project’s established convention. Otherwise save to `docs/changes/<topic-slug>/project.md`, `discovery-<milestone>.md`, or `design-<milestone>.md` in the same directory. Use a lowercase hyphenated milestone slug. For a read-only checkout, return the draft and intended path in chat.
