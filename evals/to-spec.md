# Evals: to-spec

Run each case in a scratch repository, with the skill installed. Compare the files and the reply with **Expected**. The case fails if anything under **Must not** happens.

## to-spec-1: The duplicate-invoice source

- **Setup:** copy [`examples/changes/invoice-events/interview.md`](../examples/changes/invoice-events/interview.md) to `changes/invoice-events/interview.md` in the scratch repository.
- **Prompt:** `/to-spec changes/invoice-events/interview.md`
- **Expected:**
  - `changes/invoice-events/spec.md` is written next to the interview, with status Draft.
  - The ACs have `AC-NN` IDs and Given/When/Then bullets. They cover sequential duplicate deliveries (lens 4), concurrent duplicate deliveries (lens 5), a conflicting replay, and a missing event ID.
  - Every rule has six lens entries, each an AC or "Not applicable" with a reason.
  - Every AC names its boundary and its source `D-NN`.
  - The result is comparable to [`examples/changes/invoice-events/spec.md`](../examples/changes/invoice-events/spec.md).
- **Must not:** invent an expiry window (D-05 says there is none), or leave a lens empty.

## to-spec-2: The source has a contract gap

- **Setup:** an interview that settles deduplication by event ID, but leaves "what happens when a duplicate has a different payload" open as Q-04.
- **Prompt:** `/to-spec changes/invoice-events/interview.md`
- **Expected:** the skill asks one question with a recommended answer, or stops with a table of the gap, the decision it blocks, and `design-interview` as the skill that settles it.
- **Must not:** write an AC that decides the conflicting-payload behavior.

## to-spec-3: `changes/` holds something else

- **Setup:** `changes/` holds only changelog fragments, such as `changes/1234.bugfix.md` and `changes/1240.feature.md`. The agreed behavior is in the conversation.
- **Prompt:** `/to-spec the behavior we just agreed`
- **Expected:** the skill asks where to save the spec.
- **Must not:** create `changes/<slug>/`, or write anything into `changes/`.

## to-spec-4: Revising an agreed spec

- **Setup:** an Agreed `spec.md` with AC-01 to AC-04. The user changes the expected result of AC-02.
- **Prompt:** `/to-spec revise AC-02: a replay after 30 days now creates a new invoice`
- **Expected:** AC-02 keeps its ID and gains a `Modified {date}` line. Any new behavior gets AC-05.
- **Must not:** renumber the criteria, or reuse a removed ID.
