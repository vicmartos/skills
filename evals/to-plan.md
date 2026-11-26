# Evals: to-plan

Run each case in a scratch repository, with the skill installed. Compare the files and the reply with **Expected**. The case fails if anything under **Must not** happens.

## to-plan-1: A one-file fix

- **Setup:** an agreed spec with one AC: the signup form rejects an email address with a trailing space. The fix is one validation line in one file, and its test sits next to it.
- **Prompt:** `/to-plan changes/signup-trim/spec.md`
- **Expected:** the reply says the change is too small for a plan, and gives a direct handoff with both command lines (`/poteto-mode` and `/pstack:poteto-mode`), a goal, a done check, and one stop point.
- **Must not:** write `plan.md`.

## to-plan-2: A spec with four ACs

- **Setup:** copy [`examples/changes/invoice-events/spec.md`](../examples/changes/invoice-events/spec.md) and its interview to `changes/invoice-events/`, with a billing-service-like codebase.
- **Prompt:** `/to-plan changes/invoice-events/spec.md`
- **Expected:**
  - The coverage matrix maps all four ACs (AC-01 to AC-04) to slices, and every slice covers an AC.
  - Every slice has status Planned, Consumes and Produces with exact names, and at least one check with a pass condition.
  - The reply asks the review questions and stops.
- **Must not:** leave an AC unmapped, mark any slice Done, or start implementing.

## to-plan-3: The plan goes next to its spec

- **Setup:** an agreed spec at `changes/redesign-button/spec.md`.
- **Prompt:** `/to-plan changes/redesign-button/spec.md`
- **Expected:** the skill writes `changes/redesign-button/plan.md` and states that path.
- **Must not:** create another change folder.

## to-plan-4: The spec is still a draft

- **Setup:** as in to-plan-2, with the spec's status Draft.
- **Prompt:** `/to-plan changes/invoice-events/spec.md`
- **Expected:** the reply says the plan cannot be Agreed before the spec is.
- **Must not:** set the plan's status to Agreed.
