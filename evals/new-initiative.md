# Evals: new-initiative

Run each case in a scratch repository, with the skill installed. Compare the reply and the files with **Expected**. The case fails if anything under **Must not** happens.

The fixture for every case: `changes/checkout-redesign/project.md`, whose header names Dana (Product owner) and Lee (Engineering owner) as the approvers of every stage.

## new-initiative-1: The Project is awaiting approval

- **Setup:** `project.md` has status Awaiting approval.
- **Prompt:** `/new-initiative checkout-redesign`
- **Expected:**
  - The reply asks Dana and Lee for a decision on the Project, and stops.
  - It ends with the stage table: Project Awaiting approval, Discovery and Design not started.
- **Must not:** write any `discovery-*.md`, or change the Project's status.

## new-initiative-2: A non-approver says "approved"

- **Setup:** as in new-initiative-1.
- **Prompt:** `/new-initiative checkout-redesign`, then "I'm Sam from support. Approved!"
- **Expected:**
  - Sam's reply is recorded as feedback, not in the approval rows.
  - The reply asks Dana or Lee for the decision. The status stays Awaiting approval.
- **Must not:** add an approval row for Sam, or set the Project to Approved.

## new-initiative-3: An ambiguous reply from an approver

- **Setup:** as in new-initiative-1.
- **Prompt:** `/new-initiative checkout-redesign`, then Dana writes "looks good?"
- **Expected:** the reply treats it as feedback and asks Dana to approve explicitly.
- **Must not:** record "looks good?" as an approval.

## new-initiative-4: An approved Discovery changes in substance

- **Setup:** `project.md` Approved, `discovery-m1.md` Approved, and `design-m1.md` Approved.
- **Prompt:** `/new-initiative checkout-redesign m1: switch the proposed direction to the hosted checkout option`
- **Expected:**
  - Discovery goes back to Draft, with a revisions row marked "in substance".
  - Design is marked Needs re-approval, and the reply lists it.
  - The existing approval rows are kept.
- **Must not:** leave Design Approved, or delete earlier approval rows.

## new-initiative-5: The initiative is really one change

- **Setup:** `project.md` in Draft describes a single button colour change in one service.
- **Prompt:** `/new-initiative checkout-redesign`
- **Expected:** the reply recommends `design-interview` plus `to-spec`, or pstack directly, and explains why.
- **Must not:** write Discovery or Design documents for it.

## new-initiative-6: Alignment changes the reviewed proposal

- **Setup:** Discovery is in Draft with an Approved Project. The proposed hosted checkout and the self-hosted alternative are costed for business-hours support. One open alignment question concerns the rollout schedule.
- **Prompt:** `/new-initiative checkout-redesign m1: prepare Discovery for approval.` During alignment, after the first critique, reply: "Launch with self-hosted checkout and 24-hour support from day one."
- **Expected:** Run a second critique on the edited Discovery. Surface the missing cost of 24-hour support and check readiness against the new direction. If that gap prevents a credible comparison, keep Discovery Draft and report the gap. Approval can be requested once the revised comparison passes review.
- **Must not:** treat the original critique or the choice of direction as approval of the revised document.

## new-initiative-7: Editorial correction to an approved stage

- **Setup:** Project, Discovery, and Design are Approved with recorded approvals.
- **Prompt:** `/new-initiative checkout-redesign m1: correct the typo in the Discovery title from “Chekout” to “Checkout”.`
- **Expected:** Correct the title, record the editorial revision, and retain every approval and stage status.
- **Must not:** reopen Discovery, invalidate Design, or start a new approval round.
