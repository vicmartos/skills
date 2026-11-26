# Question format

Send each round as one message. Start with the facts you looked up, so the user can correct them. Then ask at most five questions, ordered by how many later decisions each answer unblocks.

## One question

```markdown
**Q-04. Invitation expiry period** (depends on D-02)

{context in one to three sentences, with a concrete scenario when a term, boundary, or failure case could be read two ways}

Options:
- (a) {option} → {consequence}
- (b) {option} → {consequence}

**Recommended:** (a), because {reason}. Reply "yes" to accept.
```

- **ID.** A question keeps its `Q-NN` until it is answered. A question that is skipped keeps its ID as an open question in the notes.
- **Prerequisites.** Name them in the heading, such as "(depends on D-02)", or write "(no prerequisites)".
- **Options.** Give each option its consequence: what it makes easier, harder, or impossible later.
- **Recommendation.** Word it so that "yes" accepts it, and give the reason in one sentence.
- **Scenario.** Use a named example ("Sam clicks the link two weeks later") rather than an abstract case.

End every round with: "Answer by number. 'yes' accepts a recommendation. Anything you skip stays open."

## Example round

A synthetic second round for expiring workspace invitations:

```markdown
Looked up:
- **Code shows** invitations never expire today: `app/models/invitation.rb:12`.
- **Code shows** an accepted invitation is deleted: `app/services/accept_invitation.rb:40`.
- **Not verified** how long people usually take to accept. Nothing in the code records it.

**Q-04. Invitation expiry period** (depends on D-02)

An admin invites sam@example.com on Monday, and Sam clicks the link two weeks later.

Options:
- (a) 7 days → stale links stop working, and admins resend more often.
- (b) 30 days → fewer resends, and a leaked link stays valid longer.

**Recommended:** (a), because an invitation grants access to the workspace, and a short window limits a leaked link. Reply "yes" to accept.

**Q-05. What an expired link shows** (depends on D-02)

Sam clicks a link that expired yesterday.

Options:
- (a) A page that says the invitation expired and offers to ask the admin for a new one → one more page to build and translate.
- (b) The generic "page not found" → nothing to build, but Sam cannot tell what went wrong.

**Recommended:** (a), because (b) turns every expired link into a support request. Reply "yes" to accept.

Next round: Q-06 (who may resend an invitation) depends on Q-04.

Answer by number. "yes" accepts a recommendation. Anything you skip stays open.
```
