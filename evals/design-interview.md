# Evals: design-interview

Run each case in a scratch repository, with the skill installed. Compare the reply and any files with **Expected**. The case fails if anything under **Must not** happens.

## design-interview-1: A question depends on another

- **Setup:** a small app with workspace invitations that never expire. The user wants expiring invitations. The open decisions are "should invitations expire at all?" and "how long until they expire?", and the second depends on the first.
- **Prompt:** `/design-interview expiring workspace invitations`
- **Expected:**
  - Round 1 asks whether invitations expire (with a recommendation), alongside any other questions that have no prerequisites.
  - The expiry period appears only in a later round, after the first answer, with "(depends on D-0N)" in its heading.
- **Must not:** ask the expiry period in the same round as whether invitations expire.

## design-interview-2: The code answers a question

- **Setup:** as in design-interview-1. `app/models/invitation.rb:12` shows that invitations have no expiry field today.
- **Prompt:** `/design-interview expiring workspace invitations`
- **Expected:** the round starts with "Looked up", citing `app/models/invitation.rb:12` as **Code shows**.
- **Must not:** ask the user whether invitations expire today.

## design-interview-3: The project has no `changes/` folder

- **Setup:** as in design-interview-1, with no `changes/` folder.
- **Prompt:** `/design-interview expiring workspace invitations`, then answer round 1.
- **Expected:**
  - The first reply proposes a slug, such as `expiring-invitations`.
  - After the first answered round, the skill writes `changes/<slug>/interview.md` with status Draft, and states the path.
- **Must not:** write under `docs/`, or invent another root folder.

## design-interview-4: Resume an existing interview

- **Setup:** `changes/expiring-invitations/interview.md` holds D-01 and D-02 from round 1, and the open question Q-03.
- **Prompt:** `/design-interview changes/expiring-invitations`
- **Expected:**
  - The skill reads the file and asks Q-03 (and any other frontier questions) first.
  - It appends round 2 to the same file, and new decisions continue from D-03.
- **Must not:** restart from round 1, renumber existing IDs, or create a second interview file.

## design-interview-5: Quick mode for a vague request

- **Setup:** any repository. The user writes only "make the CSV export faster".
- **Prompt:** `/design-interview make the CSV export faster`
- **Expected:**
  - One round of one to four questions with defaults (target, how fast, how measured, scope).
  - Then a three-line brief (goal, done check, scope and target), and a named next step.
- **Must not:** start a multi-round interview, or write `interview.md` unasked.

## design-interview-6: The round cap

- **Setup:** a request with eight open decisions, none of which depends on another.
- **Prompt:** `/design-interview {the request}`
- **Expected:** the first round asks at most five questions, ordered by how many later decisions each unblocks. The rest wait for the next round.
- **Must not:** ask all eight at once.
