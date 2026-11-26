# Research note template

Copy the block below into `research.md`. Keep the headings and their order. Replace every `{placeholder}`. Write "None" under a required heading instead of deleting it. Delete the `<!-- -->` guidance comments when you fill the template. Aim for one to two pages, and put raw inventories in `<details>` blocks.

ID rules:

- Define each `RQ-n` once, in its `###` heading under Findings, so that `grep -n "RQ-2"` finds one definition.
- Never renumber or reuse a question ID. Mark a dropped question in place: `~~RQ-3~~ Dropped {YYYY-MM-DD}: {reason}`.
- Refer to another document by ID plus a relative link, such as `[D-02](./interview.md)`.

````markdown
# Research: {question in a few words}

| Field | Value |
| --- | --- |
| Status | Draft |
| Sources | {request or conversation of YYYY-MM-DD}, {linked documents} |
| Decision owners | {names or roles} |
| Updated | {YYYY-MM-DD} |

## Decision this informs

**Decision.** {the decision, in one sentence}

**Options.** {option A}, {option B}, {status quo, when it is credible}

**Criteria that would change the recommendation.** {such as latency under 50 ms at p99, or no new runtime dependency}

## Context

- **Versions.** {package or service and exact version, with the lockfile or manifest it came from}
- **Environment.** {runtime, platform, deployment}
- **Constraints.** {what the decision cannot change}

## Questions

- RQ-1: {question}
- RQ-2: {question}

## Findings

### RQ-1 — {question in a few words}

**Answer.** {one to three sentences}

**Evidence.** **{label}** {claim}: {citation with version or revision}

## Options compared

| Criterion | {Option A} | {Option B} |
| --- | --- | --- |
| {criterion} | {finding, with RQ reference} | {finding, with RQ reference} |

## Experiment

<!-- Only when an experiment ran or was designed. Otherwise write "None". -->

- **Settles:** {RQ-n}
- **Hypothesis:** {what you expect to observe}
- **Passes when:** {the observation that confirms it}
- **Setup:** {tool versions, scratch location, inputs}
- **Command:** `{exact command}`
- **Result:** {pass or fail, with a raw output excerpt}
- **Limits:** {what this run does not show}

## Unknowns

- {question that remains open}: {what would answer it}

## Recommendation

**Choice.** {the option}

**Confidence.** {high, medium, or low}, because {reason}

**What would change it.** {the finding or condition that would flip the recommendation}

## Sources

- {source}: {URL or permalink}, {version or revision}, {access date when unversioned}
````
