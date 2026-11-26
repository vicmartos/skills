# Writing acceptance criteria

An acceptance criterion is a pass/fail statement about behavior that someone outside the code can observe. A reviewer should be able to say "this passes" or "this fails" without asking the author what was meant.

## Format

Each criterion is one block under `## Acceptance criteria`:

```markdown
### AC-03 — A coupon is redeemed at most once per customer

Rule: a customer can apply a given coupon code to one order only.

- **Given** customer `c_17` has already placed order `o_1` with coupon `SPRING10`
- **When** `c_17` checks out order `o_2` with coupon `SPRING10`
- **Then** checkout returns HTTP 409 with error code `coupon_already_used`, and `o_2` stays unpaid

Boundary: checkout API contract test · Lens: 4 · Source: [D-02](./interview.md)
```

- **Rule** names the behavior the criterion checks. Several criteria can share a rule.
- **Given / When / Then** holds one starting state, one action at the boundary, and the observable result.
- **Examples table.** When one rule holds across varied inputs, keep a single Given/When/Then and add a table with one row per case, such as `| Deliveries | Expected invoices |`.
- **Boundary · Lens · Source** say where the result is observed, which coverage lens the criterion answers, and which agreed decision it comes from.

If the project already keeps executable `.feature` files, write each criterion as a scenario in that convention instead. Keep `AC-NN` in the scenario name, and put Boundary, Lens, and Source in a comment above it.

## Rules for each criterion

1. **Declarative.** State what is true afterwards, not the clicks or calls a tester makes.
2. **One behavior.** If the Then joins two unrelated results with "and", split the criterion. Results that are one outcome seen in two places (a refusal and the unchanged order) can stay together.
3. **Concrete values.** Write amounts, counts, codes, and names. "Returns an error" becomes "returns HTTP 409 with code `coupon_already_used`".
4. **Observable at a named boundary.** An API, a CLI, an event consumer, a UI, a metric, or a file that someone else reads.
5. **No internal names.** No functions, classes, or tables, unless the source agreed them as a public contract.
6. **No harness steps.** "Seed the fixture" or "freeze the clock" belongs in the plan's verification, not in the Given.
7. **It can fail.** If no plausible implementation could fail the criterion, it checks nothing.

## Coverage lenses

Check every behavior rule against the six lenses, in this order. Each lens gets at least one criterion, or a line "Not applicable: {reason}". The reason says why the case cannot occur or who owns it. "Not needed" is not a reason.

1. **Happy path, and who may act.** The normal case, and which actors are allowed to trigger it.
2. **Unauthorized or invalid input.** What is refused, and which refusal wins when several apply at once.
3. **Empty, missing, and boundary values.** Zero, empty, absent, the maximum, and one past it.
4. **Repeated, duplicate, out-of-order, and expired actions.** The same request twice, requests in an unexpected order, and actions after a deadline.
5. **Partial failure, concurrency, and rollback.** A failure halfway through, two actors at the same moment, and what is left behind.
6. **Outbound calls.** For each call to another system: an error response, a connection failure, and a timeout, as three separate cases.

## Verification boundaries

- Name the boundary that proves each criterion.
- Prefer a seam the project already has.
- Use the highest seam that works: a contract or integration test before a unit test, when both can observe the result.
- Use as few seams as possible across the spec.
- Confirm an unusual seam with the user before relying on it, for example a test that needs a new environment.

## Weak and strong criteria

Weak:

> AC-1: Duplicate coupons should be handled correctly.

- "Handled correctly" cannot fail.
- No values, no boundary, no source.
- The ID does not follow `AC-NN`.

Weak:

> AC-04: `CouponService.isRedeemed()` returns true after checkout.

- It names an internal method, so a correct refactor breaks it.
- It says nothing a customer or caller can observe.

Strong: AC-03 in the format above. It names the actor, the values, the boundary, and the exact refusal, and it fails if a second redemption succeeds.
