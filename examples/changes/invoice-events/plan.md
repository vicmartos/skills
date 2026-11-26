# Plan: Idempotent invoice events

| Field | Value |
| --- | --- |
| Status | Agreed |
| Sources | [spec](./spec.md) at `c7e5a20` |
| Decision owners | Billing tech lead |
| Updated | 2026-11-25 |

## Summary

S1 makes the consumer read and require the event ID. S2 uses it so that redelivered, reordered, conflicting, and concurrent deliveries create at most one invoice. S2 depends on S1.

## Approach

- **Deduplicate in the invoice store.** The store records each invoice's event ID and refuses a second invoice for the same ID in the same write. That covers concurrent deliveries without a lock between consumer instances. Proposed ADR: `docs/ADRs/0007-deduplicate-invoice-events-by-event-id.md`.
- **Rejected: an in-memory cache of recent event IDs.** It is not shared between instances, so it fails AC-03, and it is lost on restart.
- **Rejected: a hash of the payload.** [D-01](./interview.md) defines a duplicate by event ID, and a conflicting replay has a different payload (AC-04).

## Dependency graph

```mermaid
flowchart LR
  S1 --> S2
```

None: the slices run in order.

## Coverage matrix

| AC | Slices |
| --- | --- |
| [AC-01](./spec.md) | S1 |
| [AC-02](./spec.md) | S2 |
| [AC-03](./spec.md) | S2 |
| [AC-04](./spec.md) | S2 |

Slices that cover no AC: None.

## Slices

### S1 — The consumer reads and requires the event ID

- Status: Done — [evidence](https://git.example.com/acme/billing-service/pull/212): PR #212, merged to `main` as `4f2a9c1` on 2026-11-24
- Outcome: the consumer decodes each delivery's event ID. A delivery without one goes to the dead-letter topic and creates no invoice.
- Covers: AC-01
- Depends on: none
- Consumes / Produces: produces the field `consumer.InvoiceRequested.EventID` and the error `consumer.ErrMissingEventID`
- Touches: event decoding and dead-letter routing in the consumer
- Compatibility and migration: None. Schema v2 already requires `event_id`.
- Verification:

  | Check | Kind | Command or procedure | Passes when |
  | --- | --- | --- | --- |
  | Missing or empty event ID | integration | `make test-integration RUN=TestInvoiceRequested_MissingEventID` | both rows of AC-01: 0 invoices, 1 dead-letter delivery, delivery acknowledged |

- Review gate: no

### S2 — Retries are safe for replayed events

- Status: In progress. Tasks in [tasks-s2.md](./tasks-s2.md).
- Outcome: each event ID produces at most one invoice under redelivery, reordering, conflicting payloads, and concurrent deliveries.
- Covers: AC-02, AC-03, AC-04
- Depends on: S1 (the consumer can read the event ID)
- Consumes / Produces: consumes `consumer.InvoiceRequested.EventID` from S1. Produces the counter `billing_invoice_event_conflicts_total`.
- Touches: the invoice store (schema and insert), the consumer handler, metrics, and the integration harness
- Compatibility and migration: a forward-only migration lets the store record an event ID per invoice and refuse a second one. Existing invoices keep no event ID. The migration must not block writes to invoices while it runs.
- Verification:

  | Check | Kind | Command or procedure | Passes when |
  | --- | --- | --- | --- |
  | Replayed and distinct event IDs | integration | `make test-integration RUN=TestInvoiceRequested_Replay` | invoice counts match all four rows of AC-02 |
  | Concurrent duplicates | integration | `make test-integration RUN=TestInvoiceRequested_ConcurrentDuplicate` | 1 invoice, 2 acknowledgements, 0 dead-letter deliveries |
  | Conflicting replay | integration | `make test-integration RUN=TestInvoiceRequested_ConflictingReplay` | 1 invoice of 1200 EUR, and the conflict counter rose by 1 |
  | Migration keeps writes flowing | integration | `make test-migrations` while the harness inserts invoices | no insert waits longer than 1 second |

- Review gate: yes, because the migration changes the invoices table

## Shared verification setup

`make test-integration` starts Postgres with `docker compose -f deploy/test.yaml up -d db` and runs the consumer against an in-process broker stand-in. It needs Docker. `make test-migrations` uses the same database. CI runs both targets in the `integration` job.

## Risks and open questions

| Item | Kind | Owner | Affects |
| --- | --- | --- | --- |
| Building the uniqueness rule on a large invoices table could slow writes | risk | Billing tech lead | S2 |
| Q-08: cleanup of duplicates created before this change | question | Finance operations lead | None |

## Change log

None since the plan was agreed on 2026-11-19.
