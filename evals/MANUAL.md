# Manual checks

The scripts cover what can run without an agent. These checks need the real tools, so run them by hand after a change to the skills or the installer, and record the results in the table at the end.

Before you start:

```bash
scripts/check-skills.sh
scripts/test-install.sh
scripts/install.sh link --all
```

## Install and invoke

- [ ] Install the skills and pstack in both tools (see the README). Confirm that `/to-spec` and each tool's pstack command (`/poteto-mode` in Cursor, `/pstack:poteto-mode` in Claude Code) appear and can be invoked.
- [ ] In Claude Code, each skill appears once.
- [ ] In Cursor, record whether a skill linked from both `~/.agents/skills/` and `~/.claude/skills/` appears once or twice, and write the result into the README section "How linked skills behave".
- [ ] The manual-only skills (`design-interview`, `new-initiative`, `to-spec`, `to-plan`, `to-tasks`, `to-adr`, `critique`) do not load unless invoked. `explain` and `technical-research` may load on their own.

## Linked edits

- [ ] Edit a linked `SKILL.md` through `~/.claude/skills/`. Confirm that `git status` in the repository shows the change, and that both tools use the new text.
- [ ] Note whether either tool needed a reload (`/reload-skills` in Claude Code, or a restart) before it used the new text.

## The main chain

- [ ] Walk through the duplicate-invoice example in `examples/changes/invoice-events/`. Check that the spec, plan, and tasks preserve their IDs, links, and pass/fail checks.
- [ ] In a scratch repository, start from `interview.md` and run `to-spec`, `to-plan`, and `to-tasks`. Compare each output with the committed example.
- [ ] Paste a generated handoff into `/poteto-mode` and `/pstack:poteto-mode`. Confirm that pstack stops at the named stop point.

## Stop points

- [ ] An initiative awaiting approval (`evals/new-initiative.md`, case 1): the skill asks for a decision and stops.
- [ ] A blocked slice (`evals/to-tasks.md`, case 1): the skill names the dependency and the evidence, and stops.
- [ ] An unresolved architectural decision (`evals/to-adr.md`, case 1): the skill writes no ADR and points to `design-interview`.

## Results

| Date | Check | Cursor | Claude Code | Notes |
| --- | --- | --- | --- | --- |
| | | | | |
