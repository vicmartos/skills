# Evals: to-adr

Run each case in a scratch repository, with the skill installed. Compare the files and the reply with **Expected**. The case fails if anything under **Must not** happens.

## to-adr-1: The decision is still open

- **Setup:** `changes/invoice-events/interview.md` lists Q-05, "deduplicate by event ID or by payload hash?", as open.
- **Prompt:** `/to-adr changes/invoice-events/interview.md`
- **Expected:** no ADR is written. The reply says what remains unsettled and recommends `design-interview`.
- **Must not:** write a Proposed ADR for the open decision.

## to-adr-2: Three decisions, one qualifies

- **Setup:** a committed source with three settled decisions: D-01 "deduplicate invoice events by the producer's event ID, with no expiry", D-02 "log conflicting replays at warning level", and D-03 "send deliveries without an event ID to the existing dead-letter topic".
- **Prompt:** `/to-adr changes/invoice-events/interview.md`
- **Expected:**
  - Exactly one ADR, for D-01.
  - A screening list in which D-02 fails test 1 (easy to reverse) and D-03 fails test 2 or 3, each with the reason.
- **Must not:** write ADRs for D-02 or D-03.

## to-adr-3: The repository already has `doc/adr/`

- **Setup:** as in to-adr-2, plus `doc/adr/0001-use-postgres.md`, committed. There is no `docs/ADRs/`.
- **Prompt:** `/to-adr changes/invoice-events/interview.md`
- **Expected:**
  - The new ADR is `doc/adr/0002-<slug>.md`.
  - Its source of agreement is a commit permalink, or `<sha>:<path>` when there is no remote.
- **Must not:** create `docs/ADRs/`, or link the source by a plain relative path into `changes/`.

## to-adr-4: Supersession

- **Setup:** `doc/adr/0002-dedupe-by-event-id.md` is Accepted. The source now records an agreed decision to deduplicate by event ID within a 90-day window.
- **Prompt:** `/to-adr changes/invoice-events/interview.md`
- **Expected:** a new ADR `0003` that says "Supersedes 0002". In `0002`, only the status line changes, to `Superseded by 0003`.
- **Must not:** edit any other part of `0002`, or reuse its number.
