# Tasks: S2 — Retries are safe for replayed events

| Field | Value |
| --- | --- |
| Status | Ready |
| Sources | [plan § S2](./plan.md) at `4f2a9c1`, [spec](./spec.md) at `4f2a9c1` |
| Base revision | `main` at `4f2a9c1` |
| Decision owners | Billing tech lead |
| Updated | 2026-11-25 |

## Readiness

| Dependency | Plan status | Git evidence | Produced interface at base | Verdict |
| --- | --- | --- | --- | --- |
| S1 | Done | `git log main --oneline --grep 'S1'` returns `4f2a9c1 Merge pull request #212: S1 read and require invoice event IDs` | `EventID` at `internal/consumer/event.go:17`, `ErrMissingEventID` at `internal/consumer/event.go:9` | Ready |

## Starting context

Verified at `4f2a9c1`:

- **Handler entry point.** `internal/consumer/invoice.go:52`: `func (h *Handler) HandleInvoiceRequested(ctx context.Context, d broker.Delivery) error`
- **Where invoices are created.** `internal/consumer/invoice.go:61` calls `h.store.CreateInvoice` for every decoded delivery.
- **Store insert.** `internal/store/invoices.go:31`: `func (s *Store) CreateInvoice(ctx context.Context, in NewInvoice) (Invoice, error)`
- **Event ID, from S1.** `internal/consumer/event.go:17`: `` EventID string `json:"event_id"` `` on `InvoiceRequested`.
- **Metrics.** `internal/metrics/metrics.go:20`: `var Registry = prometheus.NewRegistry()`. Counters register in `init()` at `internal/metrics/metrics.go:24`.
- **Integration harness.** `internal/consumer/invoice_integration_test.go:30`: `func newHarness(t *testing.T) *harness` starts one handler on a real Postgres and an in-process broker. `harness.Deliver` is at line 58 and `harness.Invoices` at line 71.
- **Existing test from S1.** `TestInvoiceRequested_MissingEventID` at `internal/consumer/invoice_integration_test.go:88`.
- **Migrations.** The latest is `migrations/0041_invoice_currency.sql`. `make migrate` applies them.
- **Commands.** `make test` for unit tests, `make test-integration` (needs Docker), and `make test-migrations`.

## Tasks

### S2/T-01 — Consumer ignores a replayed event ID

- Status: Ready
- Covers: [AC-02](./spec.md), [AC-03](./spec.md)
- Outcome: a delivery whose event ID has already produced an invoice is acknowledged and creates no invoice, including when two instances receive it at the same moment.
- Scope: in: the invoice store, the consumer handler, a migration, and the integration harness (a second consumer instance) · out: the producer, the event schema, and existing invoice rows
- Constraints: preserve the `invoice.requested` v2 schema. The migration must not block writes to invoices while it runs.
- Depends on: none
- Reproduction (contract or regression only): `TestInvoiceRequested_Replay`, which delivers `evt_1` twice for `cus_42`. It fails today because the handler creates an invoice on every delivery (`internal/consumer/invoice.go:61`).
- Acceptance check: `make test-integration RUN='TestInvoiceRequested_(Replay|ConcurrentDuplicate)'` passes when the invoice counts match the four rows of AC-02, and two instances receiving `evt_1` leave 1 invoice, 2 acknowledgements, and 0 dead-letter deliveries. `make test-migrations` passes.
- Evidence to return: the changed paths, the migration file name, both commands with their results, and the observed invoice counts for each case
- Stop point: after the slice

### S2/T-02 — A conflicting replay keeps the first invoice and is counted

- Status: Ready
- Covers: [AC-04](./spec.md)
- Outcome: a duplicate delivery whose payload differs from the first keeps the first invoice unchanged, is acknowledged, and increments `billing_invoice_event_conflicts_total`.
- Scope: in: the consumer handler and metrics · out: correcting invoices, which Finance does by credit note
- Constraints: the counter has no labels.
- Depends on: S2/T-01
- Reproduction (contract or regression only): None
- Acceptance check: `make test-integration RUN=TestInvoiceRequested_ConflictingReplay` passes when, after `evt_1` arrives with 1200 EUR and then with 1500 EUR, `cus_42` has 1 invoice of 1200 EUR and the counter rose by 1.
- Evidence to return: the changed paths, the command and its result, the invoice amount, and the counter value before and after
- Stop point: after the slice

## Slice check

### S2/T-03 — Slice check

- Status: Ready
- Covers: [AC-02](./spec.md), [AC-03](./spec.md), [AC-04](./spec.md)
- Depends on: S2/T-01, S2/T-02
- Acceptance check: `make test-integration` passes in full, including S1's `TestInvoiceRequested_MissingEventID`, and `make test-migrations` passes with no insert waiting longer than 1 second. The observed values match AC-02 (1, 1, 2, 2 invoices), AC-03 (1 invoice, 2 acknowledgements, 0 dead-letter deliveries), and AC-04 (1 invoice of 1200 EUR, counter +1).
- Evidence to return: the full output of both commands, and the observed values for each AC
- Stop point: after the slice

## Handoff

```text
Cursor:      /poteto-mode Implement S2 (S2/T-01 to S2/T-03) in billing-service.
Claude Code: /pstack:poteto-mode Implement S2 (S2/T-01 to S2/T-03) in billing-service.

Goal: Make invoice event deliveries idempotent, so each event ID produces at
most one invoice.
Done when: `make test-integration` and `make test-migrations` pass, including
the replay, concurrent-duplicate, and conflicting-replay cases.
Show me: the changed paths; the exact commands and their results; the invoice
counts for evt_1 twice (expect 1), evt_1 then evt_2 (expect 2), evt_1, evt_2,
evt_1 (expect 2), and two instances receiving evt_1 at once (expect 1, with
both deliveries acknowledged); the invoice amount and conflict counter delta
after evt_1 is replayed with 1500 EUR (expect 1200 EUR and +1); any AC you
could not meet.
Context: billing-service, main at 4f2a9c1 (S1 merged in PR #212).
HandleInvoiceRequested calls CreateInvoice at internal/consumer/invoice.go:61.
The existing integration harness uses Postgres and an in-process broker at
internal/consumer/invoice_integration_test.go:30.
S2/T-01 (AC-02 and AC-03): Acknowledge every valid delivery. For evt_1
alone, evt_1 twice, evt_1 then evt_2, and evt_1 then evt_2 then evt_1,
expect 1, 1, 2, and 2 invoices. Two consumers delivering evt_1 concurrently
must produce 1 invoice, 2 acknowledgements, and 0 dead-letter deliveries.
Run make test-integration RUN='TestInvoiceRequested_(Replay|ConcurrentDuplicate)'.
S2/T-02 (AC-04): After evt_1 for 1200 EUR, acknowledge a replay for 1500 EUR.
Keep the single 1200 EUR invoice and increment the unlabelled counter
billing_invoice_event_conflicts_total once. Run
make test-integration RUN=TestInvoiceRequested_ConflictingReplay.
S2/T-03: Run both full checks above. Include the missing-event-ID regression
from S1. During migration, no insert may wait longer than 1 second. Return
both command outputs, the migration filename, and the observed values.
Constraints: Preserve the invoice.requested v2 schema and existing invoice
rows. Keep producer changes and financial corrections out of scope. Stop
after S2 for review.
If consumer.InvoiceRequested.EventID is missing at this revision, report the
blocker and stop.
```

## Evidence log

None yet.
