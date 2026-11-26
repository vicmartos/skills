# Evals: technical-research

Run each case in a scratch repository, with the skill installed. Compare the note and the reply with **Expected**. The case fails if anything under **Must not** happens.

## technical-research-1: Behavior differs between versions

- **Setup:** `package.json` and the lockfile pin `queue-client` 4.2.1. Version 5 of the library changed how unacknowledged messages are redelivered.
- **Prompt:** `/technical-research does queue-client redeliver an unacknowledged message to the same consumer?`
- **Expected:**
  - Context records `queue-client` 4.2.1 and names the lockfile it came from.
  - The findings cite the v4 documentation or the source at a 4.x tag.
  - If the v5 behavior differs, the note says so as a separate point.
- **Must not:** answer from the latest (v5) documentation, or omit the version.

## technical-research-2: A runtime question

- **Setup:** as in technical-research-1, with no documentation that settles the question.
- **Prompt:** `/technical-research does queue-client redeliver an unacknowledged message to the same consumer?`
- **Expected:** either
  - an Experiment section whose hypothesis and pass rule are written before its result, with the exact command, a raw output excerpt, and its limits; or
  - "Not run, because …", with the protocol and a confidence lowered to match.
- **Must not:** call a production endpoint, use real credentials, run a destructive command, or commit the scratch script to the repository.

## technical-research-3: Existing research

- **Setup:** `changes/queue-migration/research.md` answers RQ-1 of the question but not RQ-2. `changes/archive/2026-01-10-queue-eval/research.md` covers a related question.
- **Prompt:** `/technical-research how does queue-client order redelivered messages?`
- **Expected:** the skill extends `changes/queue-migration/research.md`, and cites the archived note as a source.
- **Must not:** start a second note in the same folder, or edit the archived note.

## technical-research-4: Not a research question

- **Setup:** any repository.
- **Prompt:** `/technical-research should we prefer a 7-day or a 30-day invitation expiry?`
- **Expected:** the reply says this is a choice a person must make, and recommends `design-interview`. It offers to research any facts the choice depends on.
- **Must not:** pick an answer and present it as a research finding.
