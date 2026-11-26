# Spec: Idempotent invoice events

| Field | Value |
| --- | --- |
| Status | Agreed |
| Sources | [interview](./interview.md) at `b41c2d7` |
| Decision owners | Billing tech lead (Engineering), Finance operations lead (Product) |
| Updated | 2026-11-19 |

## Summary

**Problem.** The broker delivers `invoice.requested` events at least once, and the billing consumer creates an invoice for every delivery. A redelivered event bills the customer twice.

**Outcome.** Each event ID produces at most one invoice, whatever the number, order, or timing of its deliveries.

## Vocabulary

| Term | Meaning | Avoid |
| --- | --- | --- |
| event ID | The `event_id` field that the producer assigns once per event. It is the same on every delivery attempt. | "message ID" |
| delivery | One attempt by the broker to hand an event to the consumer | "message", "retry" |
| duplicate delivery | A delivery of an event ID that has already produced an invoice | "replay" on its own |
| conflicting replay | A duplicate delivery whose payload differs from the first delivery's | "update", "correction" |
| dead-letter topic | `billing.invoice-requested.dlq` | "error queue" |

## Scope

- How the billing consumer handles deliveries of `invoice.requested` v2.

**Out of scope**

- The producer and the event schema: [D-02](./interview.md).
- Duplicate invoices created before this change, and deliveries of events first invoiced before rollout: Q-08, owned by the Finance operations lead.
- Other event types.

## Change

**Today.**

- **Code shows** the consumer creates a new invoice on every delivery: `internal/consumer/invoice.go:58` at `a1d3e9f`.
- **Code shows** the consumer does not read `event_id`: `internal/consumer/event.go:12-19` at `a1d3e9f`.
- **Code shows** an undecodable delivery is published to the dead-letter topic and acknowledged: `internal/consumer/invoice.go:47-51` at `a1d3e9f`.
- **Tests cover** single deliveries only: `internal/consumer/invoice_integration_test.go:41-80` at `a1d3e9f`.

**After this change.** A delivery creates an invoice only when its event ID has not produced one before. Duplicate deliveries are acknowledged and create nothing. A conflicting replay is also counted in a metric. A delivery without an event ID goes to the dead-letter topic.

**Unchanged.** The event schema. The contents and numbering of invoices. The handling of undecodable deliveries. The acknowledgement of deliveries that create an invoice.

## Behavior

### Event consumer

- **Event ID required.** A delivery must carry a non-empty event ID to create an invoice. Source: [D-07](./interview.md)
- **One invoice per event ID.** Each event ID produces at most one invoice, including under redelivery, reordering, conflicting payloads, and concurrent deliveries. Source: [D-01](./interview.md), [D-03](./interview.md), [D-04](./interview.md), [D-05](./interview.md), [D-06](./interview.md)

### Operator

- **Conflicts are visible.** Every conflicting replay increments `billing_invoice_event_conflicts_total`. Source: [D-04](./interview.md)

## Interfaces and compatibility

- **Public contracts.** `invoice.requested` v2 does not change. The consumer now relies on `event_id`, which the schema already marks as required (**Documented**: event-schemas `invoice.requested.v2.json` at `77d0a4e`). The new counter `billing_invoice_event_conflicts_total`, with no labels, is for operators. The dead-letter topic already exists, and it now also receives deliveries without an event ID.
- **Versioning.** None: no contract changes version.
- **Migration.** Existing invoices do not change. See Out of scope.

## Acceptance criteria

Coverage lenses, six for each rule:

| Rule | Lens | Covered by |
| --- | --- | --- |
| Event ID required | 1. Happy path and who may act | AC-02: any delivery with an event ID proceeds |
| | 2. Unauthorized or invalid input, and which refusal wins | AC-01 |
| | 3. Empty, missing, and boundary values | AC-01 |
| | 4. Repeated, duplicate, out-of-order, and expired actions | Not applicable: a delivery without an event ID cannot be matched to another, so AC-01 handles each one alone |
| | 5. Partial failure, concurrency, and rollback | Not applicable: no invoice is written, so nothing is left to roll back |
| | 6. Outbound calls: error response, connection failure, timeout | Not applicable: the dead-letter publish keeps today's failure handling (see Unchanged) |
| One invoice per event ID | 1. Happy path and who may act | AC-02. Only the consumer creates invoices from events, as today. |
| | 2. Unauthorized or invalid input, and which refusal wins | Not applicable: events carry no caller identity, and validation of the other fields is unchanged |
| | 3. Empty, missing, and boundary values | AC-01 |
| | 4. Repeated, duplicate, out-of-order, and expired actions | AC-02 (repeated, out of order), AC-04 (repeated with another payload). Expired: not applicable, there is no expiry ([D-05](./interview.md)) |
| | 5. Partial failure, concurrency, and rollback | AC-03. A delivery that fails before it is acknowledged is redelivered and handled by AC-02. |
| | 6. Outbound calls: error response, connection failure, timeout | Not applicable: creating an invoice makes no outbound call |

### AC-01 — A delivery without an event ID creates no invoice

Rule: Event ID required.

- **Given** customer `cus_42` has no invoices
- **When** the consumer receives a delivery for `cus_42` whose `event_id` is as in the table
- **Then** `cus_42` has the expected invoices, the delivery is on the dead-letter topic once, and the delivery is acknowledged on the main topic

| `event_id` | Invoices for `cus_42` | Deliveries on the dead-letter topic |
| --- | --- | --- |
| absent | 0 | 1 |
| `""` | 0 | 1 |

Boundary: consumer integration test · Lens: 2, 3 · Source: [D-07](./interview.md)

### AC-02 — Invoices are created once per event ID

Rule: One invoice per event ID.

- **Given** customer `cus_42` has no invoices
- **When** the consumer receives the deliveries in the table one after another, each for `cus_42` with amount 1200 EUR
- **Then** `cus_42` has the expected number of invoices, and every delivery is acknowledged

| Deliveries, in order | Expected invoices |
| --- | --- |
| `evt_1` | 1 |
| `evt_1`, `evt_1` | 1 |
| `evt_1`, `evt_2` | 2 |
| `evt_1`, `evt_2`, `evt_1` | 2 |

Boundary: consumer integration test · Lens: 1, 4 · Source: [D-01](./interview.md), [D-03](./interview.md), [D-05](./interview.md)

### AC-03 — Concurrent duplicate deliveries create one invoice

Rule: One invoice per event ID.

- **Given** customer `cus_42` has no invoices, and two consumer instances share one invoice store
- **When** both instances receive a delivery of `evt_1` for `cus_42` at the same moment
- **Then** `cus_42` has exactly 1 invoice, both deliveries are acknowledged, and nothing is published to the dead-letter topic

Boundary: consumer integration test with two consumer instances · Lens: 5 · Source: [D-06](./interview.md)

### AC-04 — A conflicting replay keeps the first invoice

Rule: One invoice per event ID.

- **Given** `evt_1` has produced an invoice of 1200 EUR for customer `cus_42`
- **When** the consumer receives `evt_1` again with amount 1500 EUR
- **Then** `cus_42` still has 1 invoice, of 1200 EUR, the delivery is acknowledged, and `billing_invoice_event_conflicts_total` has increased by 1

Boundary: consumer integration test, reading the metrics endpoint · Lens: 4 · Source: [D-04](./interview.md)

## Verification boundaries

| Boundary | ACs | Why this evidence is meaningful | Exists today |
| --- | --- | --- | --- |
| Consumer integration test: the real handler, a real Postgres store, and an in-process broker stand-in | AC-01, AC-02, AC-04 | It drives the same decode, store, acknowledge, and dead-letter path as production | Yes, `internal/consumer/invoice_integration_test.go` |
| The same harness with two consumer instances on one store | AC-03 | A race between instances only shows up with two real consumers and one real store | No. S2 of the plan extends the harness. |

## Open questions

| Question | Owner | Blocks |
| --- | --- | --- |
| Q-08: cleanup of duplicates created before this change | Finance operations lead | Nothing in this spec |

## Sources

- [interview](./interview.md) at `b41c2d7`
- billing-service at `a1d3e9f`, for the code cited under Change
- event-schemas `invoice.requested.v2.json` at `77d0a4e`
