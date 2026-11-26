# Interview: Idempotent invoice events

| Field | Value |
| --- | --- |
| Status | Agreed |
| Sources | Conversation of 2026-11-17 and 2026-11-18; [orders team thread](https://chat.example.com/orders/p1731) of 2026-11-17 |
| Decision owners | Billing tech lead (Engineering), Finance operations lead (Product) |
| Updated | 2026-11-18 |

## Goal and constraints

**Goal.** A redelivered or retried `invoice.requested` event never bills a customer twice.

**Constraints.**

- The broker delivers at least once. That stays as it is.
- The orders team owns the `invoice.requested` v2 schema, and other services consume it. The schema must not change.
- Invoices live in the billing Postgres database.

## Decisions

| ID | Decision | Reason | Decided by | Round |
| --- | --- | --- | --- | --- |
| **D-01** | A duplicate is a delivery whose event ID has already produced an invoice. The payload does not define identity. | The producer corrects amounts by publishing a new event, so two events can legitimately share a payload. | Billing tech lead (answer to Q-01) | 1 |
| **D-02** | Only the billing consumer changes. The producer and the event schema stay as they are. | The schema already carries what we need, and changing it would involve every consumer. | Billing tech lead (answer to Q-02) | 1 |
| **D-03** | An event ID stays the same across delivery attempts, and the orders team treats this as part of the contract. | Code shows the outbox reuses the stored ID on retry. The orders team confirmed it as a promise, not an accident. | Orders tech lead, in the linked thread (answer to Q-03) | 1 |
| **D-04** | A duplicate delivery with a different payload keeps the first invoice unchanged, is acknowledged, and is counted in a metric. It never creates a second invoice. | Finance corrects invoices by credit note, never by replaying an event. The metric lets operators spot a producer bug. | Finance operations lead (answer to Q-04) | 2 |
| **D-05** | There is no expiry: an event ID is never invoiced twice, however late it arrives. | A time window would reopen the bug for slow redeliveries, and storing the IDs costs little. | Billing tech lead (answer to Q-05) | 2 |
| **D-06** | Concurrent deliveries of the same event ID also produce one invoice. The losing delivery is acknowledged, not sent to the dead-letter topic. | Rebalances deliver the same event to two instances within a second. That is normal, not an error. | Billing tech lead (answer to Q-06) | 2 |
| **D-07** | A delivery without an event ID, or with an empty one, creates no invoice and goes to the dead-letter topic. | Without an ID the consumer cannot tell a duplicate from a new event. The dead-letter topic already holds undecodable deliveries. | Billing tech lead (answer to Q-07) | 2 |

## Vocabulary

| Term | Meaning | Avoid |
| --- | --- | --- |
| event ID | The `event_id` field that the producer assigns once per event. It is the same on every delivery attempt. | "message ID", which is the broker's ID for one delivery attempt and changes on redelivery |
| delivery | One attempt by the broker to hand an event to the consumer | "message", "retry" |
| duplicate delivery | A delivery of an event ID that has already produced an invoice | "replay" on its own |
| conflicting replay | A duplicate delivery whose payload differs from the first delivery's | "update", "correction" |
| dead-letter topic | `billing.invoice-requested.dlq`, which holds deliveries the consumer cannot process | "error queue" |

Glossary changes: add "event ID" and "conflicting replay" to `docs/glossary.md`. Proposed, and not yet written. Owner: Billing tech lead.

## Open questions

| ID | Question | Owner | Blocks |
| --- | --- | --- | --- |
| **Q-08** | Do duplicate invoices created before this change need cleaning up, and are events first invoiced before rollout in scope? | Finance operations lead | Nothing in this change. It is listed as out of scope in the spec. |

## Scenarios used

- The consumer acknowledges `evt_1` after the broker's 30-second visibility timeout, and the broker delivers `evt_1` again (Q-01, Q-05).
- After a rebalance, instances A and B both receive `evt_1` within the same second (Q-06).
- The orders team republishes `evt_1` with a corrected amount by mistake (Q-04).

## Candidate ADRs

| Decision | Costly to reverse | Real trade-off | Surprising without context |
| --- | --- | --- | --- |
| D-01 with D-05: deduplicate invoice events by the producer's event ID, with no expiry | Yes: stored event IDs become part of the invoice data and of the producer contract | Yes: event ID, payload hash, and a time-boxed cache were all credible | Yes: a reader might expect the broker's message ID or a TTL cache |

## Ready for

- `to-spec`: D-01 to D-07.
- `to-adr`: D-01 with D-05.

## Evidence consulted

- **Code shows** the consumer creates an invoice on every delivery: `internal/consumer/invoice.go:58` at `a1d3e9f`. This answered "does the consumer already deduplicate?" without asking.
- **Code shows** the consumer does not decode `event_id`: `internal/consumer/event.go:12-19` at `a1d3e9f`.
- **Code shows** the producer reuses the stored event ID when it retries: orders-service `internal/outbox/publish.go:88` at `e03b6c1`.
- **Documented** the v2 schema marks `event_id` as required: event-schemas `invoice.requested.v2.json` at `77d0a4e`.
- **Tests cover** single deliveries only: `internal/consumer/invoice_integration_test.go:41-80` at `a1d3e9f`.
