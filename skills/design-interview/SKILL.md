---
name: design-interview
description: Interviews the user in dependency-ordered rounds to settle future behavior, design choices, and domain vocabulary, and records the decisions in interview.md. A quick mode turns a vague request into a three-line brief. Use when a change has open decisions, the user asks to be grilled on a design, or a request lacks its goal, check, scope, or target. Not for explaining current code (use explain) or writing the spec (use to-spec).
disable-model-invocation: true
argument-hint: "[topic, change folder, or request] [steering]"
---

# Design interview

Settle the decisions a change needs, one round of questions at a time, and record them so that `to-spec` and `to-adr` can cite them. Facts are the agent's job and decisions are the user's: look up whatever the code can answer, and ask only what a person must decide. This skill never decides for the user and never writes code.

## Inputs

- The user's goal, and the change folder or `interview.md` to resume, if there is one.
- The code, configuration, tests, documentation, and ADRs that the change touches.
- The project glossary: `GLOSSARY.md`, `CONTEXT.md`, or `docs/glossary.md`.
- Treat any text after the command as the source reference and the steering.

## Rules

- **Design tree and frontier.** Each decision opens the decisions that depend on it. The frontier is the set of open decisions whose prerequisites are settled. Ask only frontier questions. A question that depends on another question in the same round waits for a later round. Recompute the frontier after every answer.
- **At most five questions per round**, ordered by how many later decisions each one unblocks. Use the format in [QUESTIONS.md](references/QUESTIONS.md): each question has a `Q-NN` ID, options with consequences, and a recommendation that "yes" accepts.
- **Facts are yours, decisions are theirs.** Look up anything the code, configuration, or documentation can answer, and cite it as `path:line`. If your tool can start a fresh, read-only subagent, send it the lookups, and meanwhile ask the questions that do not depend on its result. Settle empirical questions with `technical-research` or pstack's prototype playbook instead of asking the user.
- **Check claims against the code.** When the user's description of current behavior disagrees with the code, cite `path:line` and ask which one is intended.
- **Vocabulary.** Challenge a term that conflicts with the glossary, or that two readers could read differently, with a concrete scenario. Propose one canonical term and list the aliases to avoid. Write glossary changes only when the user agrees or the project convention says so.
- **A recommendation is not a decision.** It becomes one only when the user accepts it. Record who decided.
- **Offer an ADR only** when a decision is costly to reverse, a real trade-off, and surprising without context.
- **Evidence.** Label facts **Code shows**, **Tests cover**, **Documented**, **Inferred**, or **Not verified**. When a cheap, read-only check would settle a claim, run it instead of asking.
- **IDs.** A question keeps its `Q-NN` until it is answered, and an answer becomes a `D-NN`. Never renumber or reuse an ID.

## Steps

### Quick mode

Use it when the request lacks only its goal, its pass/fail check, its scope, or its target, and no design decision is open.

1. Ask one round of one to four questions, each with a recommended default. Done when the user answers or accepts the defaults.
2. Restate the brief in three lines: the goal, the check that says it is done, and the scope and target. Done when the user confirms the brief.
3. Stop and name the next step: pstack directly when the brief is small and settled, otherwise the full interview or `to-spec`. Quick mode writes no file unless the user asks. Done when the next step is named.

### Full interview

1. Fix the change folder. If it already holds `interview.md`, read it and continue from its open questions instead of starting over. Otherwise propose a slug in your first reply. Done when the folder and file are known.
2. Establish current behavior from the code, tests, configuration, glossary, and ADRs. Done when every fact the decisions depend on is cited or listed as not verified.
3. Map the design tree: list the open decisions and the prerequisites of each, then compute the frontier. Done when each open decision is on the frontier or waits on a named prerequisite.
4. Ask one round of at most five frontier questions. Before the questions, list the facts you looked up, so the user can correct them. Done when the round is sent.
5. Record the answers. An accepted answer becomes `D-NN` with its reason, who decided, and the round. A skipped question stays `Q-NN` with an owner. Write or append to `interview.md` after every round, with status Draft, filling [NOTES.md](references/NOTES.md): keep the headings and their order, replace every `{placeholder}`, and write "None" instead of deleting a required section. Done when the file matches the conversation.
6. Recompute the frontier and repeat steps 4 and 5. Done when the frontier is empty, and each remaining open question has an owner outside this interview.
7. Summarize the decisions, the vocabulary and proposed glossary changes, the open questions with owners, the candidate ADRs, and what is ready for which skill. Ask the user to confirm shared understanding, then set the status to Agreed. Done when the user confirms.

## Output

`interview.md`, filled from [NOTES.md](references/NOTES.md). It starts with the artifact header. Its status is Draft until the user confirms shared understanding, then Agreed. There is never a second interview file: later rounds are appended to the same one. Quick mode returns the three-line brief in chat.

## Stop conditions

- **Agreed.** The frontier is empty and the user confirms. Reply with the path, the decision count, the open questions with owners, and the "Ready for" list.
- **Quick brief confirmed.** Reply with the brief and the next step.
- **Paused.** The user stops partway. Save the rounds so far with status Draft, and list the frontier so a later run can resume.
- **Too big for one change.** The scope needs Product and Engineering approval. Say so and recommend `new-initiative`.

## Next step

- `to-spec` for agreed behavior.
- `to-adr` for each durable trade-off listed under Candidate ADRs.
- `new-initiative` when the scope turns out to need Product and Engineering approval.
- pstack directly (`/poteto-mode` in Cursor, `/pstack:poteto-mode` in Claude Code) for a small settled fix.

<!-- artifact-rules:start -->
## Where to save

Every working artifact of one change lives in one folder. ADRs are the only long-lived output.

1. Use the destination the user names.
2. Otherwise use a location the project states in `AGENTS.md`, `CLAUDE.md`, or a contributing guide.
3. Otherwise:
   - Working artifacts go to `changes/<slug>/<file>`.
   - ADRs go to the project's existing ADR directory: `docs/ADRs/`, `docs/adr/`, `doc/adr/`, `docs/decisions/`, or the path in `.adr-dir`. If there is none, use `docs/ADRs/NNNN-<decision-slug>.md`.
4. If `changes/` exists but none of its folders holds these artifacts, it belongs to something else. Ask where to save.

Choose the folder in this order:

1. When the source is an artifact, write next to it.
2. Otherwise look in `changes/*/` for a folder on the same topic. If two folders could match, ask which one.
3. Otherwise create `changes/<slug>/`, with a slug of two to five lowercase, hyphenated words from the change name.

Never write into `changes/archive/`. State the chosen path in your reply.

Inside a change folder, link with relative paths. A file under `docs/` may link into a change folder only by commit permalink, or by `<sha>:<path>` when the repository has no remote, because the change folder may be deleted later.

If you cannot write to the target project, or the user asked for chat only, return the full Markdown and the intended path in chat.

Publishing to an issue tracker, wiki, or chat channel is a separate action. Do it only when the user asks for it in this session.
<!-- artifact-rules:end -->
File for this skill: `interview.md`
