# Personal agent skills

I built these skills for my own development workflow. I use them alongside pstack in Cursor and Claude Code.

pstack investigates, prototypes, and coordinates the implementation. These skills cover the parts that need agreement, or that must survive the conversation: a decision, a spec, a plan, a task brief, or an ADR. A small fix with settled behavior skips them and goes straight to pstack with a reproduction and a pass/fail check. [pstack workflow guide](https://github.com/cursor/plugins/blob/b7b93c36be9bcc36a74db438e0fd385d660bc559/pstack/docs/guide/02-poteto-mode.md)

## How much process does a change need?

Start at the top and stop at the first line that fits.

1. **A small fix with settled behavior.** Go straight to pstack: `/poteto-mode` in Cursor, `/pstack:poteto-mode` in Claude Code.
2. **A question about how current code works, or why it is that way.** Use `explain`. For a quick answer, pstack's `/how` and `/why` (`/pstack:how`, `/pstack:why`) are enough. `explain` adds an answer pinned to a revision, a label on every piece of evidence, both kinds of question in one pass, and no subagent.
3. **An unknown fact about a library, an API, or runtime behavior.** Use `technical-research`.
4. **An open decision, or a request too vague to act on.** Use `design-interview`. Its quick mode turns a vague request into a three-line brief.
5. **Agreed behavior that needs a contract.** Use `to-spec`, then `critique`.
6. **A spec that needs sequencing.** Use `to-plan`, then `critique`.
7. **A slice that is next.** Use `to-tasks`, then paste its handoff into pstack.
8. **A cross-team initiative that needs Product and Engineering approval.** Use `new-initiative`, then `to-spec` from the approved Design.
9. **A durable trade-off.** Use `to-adr`, at any point where a decision settles.

```mermaid
flowchart LR
  Q[Question about current code] --> C[explain]
  F[Unknown fact or runtime behavior] --> R[technical-research]
  O[Open decision] --> I[design-interview]
  N[Cross-team initiative] --> P[new-initiative]
  P -->|Design approved| S[to-spec]
  I -->|decisions agreed| S
  R --> I
  S --> K[critique]
  K --> L[to-plan]
  L --> K
  L --> T[to-tasks]
  T --> H[pstack poteto-mode]
  I -.durable trade-off.-> A[to-adr]
  P -.-> A
  L -.-> A
  X[Small settled fix] --> H
```

## The skills

| Skill | What it does | Invocation | Writes |
| --- | --- | --- | --- |
| [`explain`](skills/explain/SKILL.md) | Answers how current code behaves or why it was built that way, with labelled evidence | Automatic or `/explain` | Chat only |
| [`technical-research`](skills/technical-research/SKILL.md) | Finds the facts a decision depends on, with a safe experiment when needed | Automatic or `/technical-research` | `research.md` |
| [`design-interview`](skills/design-interview/SKILL.md) | Settles open decisions and vocabulary in dependency-ordered rounds | `/design-interview` only | `interview.md` |
| [`new-initiative`](skills/new-initiative/SKILL.md) | Takes an initiative through Project, Discovery, and Design, with approval gates | `/new-initiative` only | `project.md`, `discovery-<milestone>.md`, `design-<milestone>.md` |
| [`to-spec`](skills/to-spec/SKILL.md) | Writes agreed behavior as a contract with acceptance criteria (`AC-01`) | `/to-spec` only | `spec.md` |
| [`to-plan`](skills/to-plan/SKILL.md) | Orders the work into verifiable slices (`S1`) with a coverage matrix | `/to-plan` only | `plan.md` |
| [`to-tasks`](skills/to-tasks/SKILL.md) | Turns one ready slice into task briefs (`S1/T-01`) and a pstack handoff | `/to-tasks` only | `tasks-<slice>.md` |
| [`to-adr`](skills/to-adr/SKILL.md) | Records a settled, costly-to-reverse trade-off | `/to-adr` only | `docs/ADRs/NNNN-<slug>.md` |
| [`critique`](skills/critique/SKILL.md) | Reviews any of these documents, or an external RFC, and returns quoted findings | `/critique` only | Chat only |

"Only" means the skill sets `disable-model-invocation: true`, so the agent never loads it on its own: you type the command. "Automatic" means the agent may load the skill when your request matches its description.

Pass the source and any steering after the command, in either tool:

```text
/to-spec changes/invoice-events/interview.md
/to-tasks changes/invoice-events/plan.md S2
/critique changes/invoice-events/plan.md focus on the migration
```

## Where the artifacts go

In the target project, every working artifact of one change lives in one folder under `changes/`, outside `docs/`. ADRs are the only long-lived output, and they go to the project's ADR directory.

```text
<target project>/
├── changes/
│   ├── redesign-button/
│   │   ├── interview.md              # design-interview
│   │   ├── research.md               # technical-research
│   │   ├── project.md                # new-initiative only
│   │   ├── discovery-<milestone>.md  # new-initiative only
│   │   ├── design-<milestone>.md     # new-initiative only
│   │   ├── spec.md                   # to-spec
│   │   ├── plan.md                   # to-plan
│   │   ├── tasks-s1.md               # to-tasks, one file per slice
│   │   └── tasks-s2.md
│   └── archive/                      # optional
│       └── 2026-10-02-invoice-events/
└── docs/
    └── ADRs/
        └── 0007-<decision-slug>.md   # to-adr
```

- A destination you name, or one stated in the project's `AGENTS.md`, `CLAUDE.md`, or contributing guide, comes first. An existing ADR directory (`docs/adr/`, `doc/adr/`, `docs/decisions/`, or `.adr-dir`) wins over `docs/ADRs/`.
- File names are fixed, so each skill finds the previous one's output. In an initiative with several milestones, the names gain the milestone: `spec-<milestone>.md`, `plan-<milestone>.md`, `tasks-<milestone>-s2.md`.
- Every artifact starts with a header table (Status, Sources, Decision owners, Updated), and its IDs are never renumbered or reused.
- Commit the change folder with the code to keep its history. A new task brief travels inline in the pstack handoff.
- When the last slice is Done, `to-tasks` offers three options and runs none of them: keep the folder, delete it with `git rm -r changes/<slug>`, or archive it with `git mv changes/<slug> changes/archive/<YYYY-MM-DD>-<slug>`. Git history keeps every version, so permalinks still resolve.
- Publishing to an issue tracker, wiki, or chat channel happens only when you ask for it.

## Install the skills

Link each skill folder into the directories your tools read. An edit made in the repository, or through either link, is then live in every tool.

| Directory | Claude Code | Cursor | Codex |
| --- | --- | --- | --- |
| `~/.claude/skills/` | Yes | Yes, for compatibility | No |
| `~/.agents/skills/` | No | Yes | Yes |
| `~/.cursor/skills/` | No | Yes | No |

The installer links into `~/.agents/skills/` and `~/.claude/skills/`, which covers all three tools. It does not link into `~/.cursor/skills/`: Cursor already finds the skills, and a third link would add a third entry. [Claude Code skills](https://code.claude.com/docs/en/skills), [Cursor skills](https://cursor.com/docs/skills), [Codex skills](https://developers.openai.com/codex/skills)

```bash
scripts/install.sh link --all        # link all nine into ~/.agents/skills and ~/.claude/skills
scripts/install.sh link to-spec      # link one skill
scripts/install.sh status            # linked, copied, missing, conflict, or dangling, per target
scripts/install.sh remove --all      # remove the links; the repository is never touched
```

To install a pinned revision instead, for example into a project, copy it. The checkout's branch does not change:

```bash
scripts/install.sh copy --ref <commit> --dest /path/to/project/.claude/skills to-spec
scripts/install.sh update --ref <commit> --dest /path/to/project/.claude/skills --all
```

Each copy holds an `.installed-from` file with the repository and the commit. `update` re-copies only when that commit differs from `--ref` (default `HEAD`). Links never need `update`: `git pull` in the repository updates them.

| Option | Meaning |
| --- | --- |
| `--all` | Every skill in `skills/` |
| `--targets agents,claude` | `agents` is `~/.agents/skills/`, `claude` is `~/.claude/skills/`. The default is both. |
| `--dest <dir>` | Use this directory instead, such as a project's `.agents/skills/` or `.claude/skills/` |
| `--ref <rev>` | The revision for `copy` and `update` |
| `--force` | Move a conflicting entry to `<target>-backup/<timestamp>/` first |
| `--dry-run` | Print what would happen, and change nothing |

The installer never overwrites anything it did not install. When `<target>/<name>` exists and is not a link into this checkout, it reports a conflict, leaves the entry alone, processes the other skills, and exits non-zero. With `--force`, it first moves the entry to a backup such as `~/.claude/skills-backup/20261126T101500/to-spec`, which sits outside every skill directory, so it never loads as a skill. `remove` deletes a link only when it points into this checkout, and moves a copy to the backup instead of deleting it.

### How linked skills behave

- **One source.** An edit through `~/.claude/skills/to-spec/SKILL.md` or `~/.agents/skills/to-spec/SKILL.md` changes `skills/to-spec/SKILL.md` in the repository. Every tool sees it, and `git status` shows it. Commit from the repository.
- **Folders are linked, not files.** Many editors save by writing a temporary file and renaming it over the original. On a linked file, that would replace the link with a plain copy, and the two would drift apart without warning. The whole `skills/` folder is not linked either, because that would hide your other personal skills.
- **Branches.** Checking out another branch in the repository changes the installed skills immediately. Try risky edits in a separate `git worktree`, which the links do not point to.
- **Moving the repository** leaves dangling links. `scripts/install.sh status` reports them. A plain `link` treats a broken link as a conflict and leaves it alone, because it cannot tell your old links from another collection's. Run `scripts/install.sh link --all --force` from the new location to repoint them. The old links move to the backup.
- **Reloading.** Claude Code watches `~/.claude/skills/` and picks up edits within the session. Its docs do not say whether that covers edits inside a link's target, so run `/reload-skills` if an edit does not appear. Cursor's docs do not describe reloading. The manual checks record what happens.
- **Duplicates in Cursor.** Cursor finds each skill in both `~/.agents/skills/` and `~/.claude/skills/`. Both entries are the same files, so they cannot diverge. Whether Cursor lists them once or twice is not yet recorded: see [evals/MANUAL.md](evals/MANUAL.md). If the duplicates are a nuisance, run `scripts/install.sh remove --targets agents --all`. Cursor still loads the skills from `~/.claude/skills/`, but Codex and other agents that read only `~/.agents/skills/` lose them.

### Skills with the same name

- **pstack.** At pstack commit `b7b93c3`, none of the nine names collide with a pstack skill. In Claude Code, pstack's skills are namespaced anyway (`/pstack:<name>`).
- **Integralist's and Matt Pocock's collections.** Integralist's `to-spec`, `to-plan`, `to-tasks`, `to-adr`, and `critique`, and Matt's `to-spec`, have the same names as skills here. Integralist's `clarify` and `research`, and Matt's `research`, do similar jobs under other names. Do not install those collections side by side with this one.
- **Precedence.** In Claude Code, a personal skill wins over a project skill, and a skill is loaded once even when several locations point at the same target, so a project link to this checkout does not duplicate the personal one. Cursor's docs do not define precedence.
- **The installer** never overwrites a skill with the same name. It reports the conflict instead.

## Install pstack

**Cursor** [pstack installation](https://github.com/cursor/plugins/tree/main/pstack#install)

```text
/add-plugin pstack
/setup-pstack
```

Start a coordinated run with `/poteto-mode`.

**Claude Code** [pstack installation](https://github.com/cursor/plugins/tree/main/pstack#install), [Claude Code adapter](https://github.com/cursor/plugins/blob/main/pstack/docs/harness/claude-code.md)

```text
/plugin marketplace add cursor/plugins
/plugin install pstack@cursor-plugins
/pstack:setup-pstack
```

Start a coordinated run with `/pstack:poteto-mode`.

## Worked example: duplicate invoices

[`examples/changes/invoice-events/`](examples/changes/invoice-events/) mirrors a target project's change folder. An event consumer in a fictional `billing-service` can receive the same invoice event twice. The paths, commit SHAs, and PR numbers are placeholders. Follow `AC-02` through the chain:

| Artifact | What it carries |
| --- | --- |
| [`interview.md`](examples/changes/invoice-events/interview.md) | **D-03.** An event ID stays the same across delivery attempts. D-01 to D-07 settle what a duplicate is, and Q-08 stays open with an owner. |
| [`spec.md`](examples/changes/invoice-events/spec.md) | **AC-02.** Delivering the same event ID twice produces one invoice, and two distinct IDs produce two. AC-03 covers concurrent duplicates, and every lens is covered or marked "Not applicable". |
| [`plan.md`](examples/changes/invoice-events/plan.md) | **S1** (Done, with its evidence) makes the event ID available. **S2** covers AC-02 to AC-04 and depends on S1. The coverage matrix maps every AC. |
| [`tasks-s2.md`](examples/changes/invoice-events/tasks-s2.md) | **S2/T-01** to **S2/T-03**, with S1's readiness checked in git, verified starting context, and the generated pstack handoff. |

The handoff pins the code on `main` at `4f2a9c1` and includes all three tasks inline. Paste the line for your tool, then the brief from [`tasks-s2.md`](examples/changes/invoice-events/tasks-s2.md#handoff):

```text
Cursor:      /poteto-mode Implement S2 (S2/T-01 to S2/T-03) in billing-service.
Claude Code: /pstack:poteto-mode Implement S2 (S2/T-01 to S2/T-03) in billing-service.
```

For a previously saved brief, the handoff can point to files after verifying that the worker can reach the pinned revision and that it contains the exact documents. When several agents contribute, give the run one coordinator, and let that lead verify the combined result. [pstack handoff and parallel work guidance](https://github.com/cursor/plugins/blob/b7b93c36be9bcc36a74db438e0fd385d660bc559/pstack/docs/guide/02-poteto-mode.md)

## Checking the collection

- `scripts/check-skills.sh` validates every skill: frontmatter, required sections, "Done when" on every step, links that stay inside the skill, and identical copies of the shared "Where to save" block. Run it before every commit.
- `scripts/test-install.sh` tests the installer against a throwaway `HOME` and a throwaway copy of the checkout, so your real skill directories are never touched.
- `evals/<skill>.md` holds eval cases to run with a real agent. Each case has a Setup, a Prompt, the Expected behavior, and what it Must not do.
- [`evals/MANUAL.md`](evals/MANUAL.md) lists the checks that need the real tools, with a table to record the results.

## Upstream references

The collection uses original instructions and examples. Matt Pocock's interviews and ticket slicing informed how it settles decisions and hands off work. Integralist's skills informed the artifact workflow. pstack's guide is the source of the handoff format. The links below record the revisions used as references.

| Local skill | Upstream references |
| --- | --- |
| `explain` | [Integralist's `explain-code`](https://github.com/Integralist/agent-skills/blob/1d7fcc44a15104e207b851311520ed4a0afd469d/.agents/skills/explain-code/SKILL.md), [pstack `how`](https://github.com/cursor/plugins/blob/b7b93c36be9bcc36a74db438e0fd385d660bc559/pstack/skills/how/SKILL.md), [pstack `why`](https://github.com/cursor/plugins/blob/b7b93c36be9bcc36a74db438e0fd385d660bc559/pstack/skills/why/SKILL.md) |
| `design-interview` | [Matt's `grill-with-docs`](https://github.com/mattpocock/skills/blob/d65391149dbb5fe76478e76fa8d5122b2aa5a70e/skills/engineering/grill-with-docs/SKILL.md), [`grilling`](https://github.com/mattpocock/skills/blob/d65391149dbb5fe76478e76fa8d5122b2aa5a70e/skills/productivity/grilling/SKILL.md), [`domain-modeling`](https://github.com/mattpocock/skills/blob/d65391149dbb5fe76478e76fa8d5122b2aa5a70e/skills/engineering/domain-modeling/SKILL.md); quick mode from [Integralist's `clarify`](https://github.com/Integralist/agent-skills/blob/1d7fcc44a15104e207b851311520ed4a0afd469d/.agents/skills/clarify/SKILL.md) |
| `technical-research` | [Integralist's `research`](https://github.com/Integralist/agent-skills/blob/1d7fcc44a15104e207b851311520ed4a0afd469d/.agents/skills/research/SKILL.md), [Matt's `research`](https://github.com/mattpocock/skills/blob/d65391149dbb5fe76478e76fa8d5122b2aa5a70e/skills/engineering/research/SKILL.md), [pstack prototype playbook](https://github.com/cursor/plugins/blob/b7b93c36be9bcc36a74db438e0fd385d660bc559/pstack/skills/poteto-mode/playbooks/prototype.md) |
| `new-initiative` | [Integralist's `pdd`](https://github.com/Integralist/agent-skills/blob/1d7fcc44a15104e207b851311520ed4a0afd469d/.agents/skills/pdd/SKILL.md), [pstack `statechart`](https://github.com/cursor/plugins/blob/b7b93c36be9bcc36a74db438e0fd385d660bc559/pstack/skills/statechart/SKILL.md) (optional help) |
| `to-spec` | [Integralist's `to-spec`](https://github.com/Integralist/agent-skills/blob/1d7fcc44a15104e207b851311520ed4a0afd469d/.agents/skills/to-spec/SKILL.md), [Matt's `to-spec`](https://github.com/mattpocock/skills/blob/d65391149dbb5fe76478e76fa8d5122b2aa5a70e/skills/engineering/to-spec/SKILL.md) |
| `to-plan` | [Integralist's `to-plan`](https://github.com/Integralist/agent-skills/blob/1d7fcc44a15104e207b851311520ed4a0afd469d/.agents/skills/to-plan/SKILL.md), [pstack multi-phase planning](https://github.com/cursor/plugins/blob/b7b93c36be9bcc36a74db438e0fd385d660bc559/pstack/skills/poteto-mode/playbooks/multi-phase-plan.md), [Matt's `to-tickets`](https://github.com/mattpocock/skills/blob/d65391149dbb5fe76478e76fa8d5122b2aa5a70e/skills/engineering/to-tickets/SKILL.md) |
| `to-tasks` | [Integralist's `to-tasks`](https://github.com/Integralist/agent-skills/blob/1d7fcc44a15104e207b851311520ed4a0afd469d/.agents/skills/to-tasks/SKILL.md), [Matt's `to-tickets`](https://github.com/mattpocock/skills/blob/d65391149dbb5fe76478e76fa8d5122b2aa5a70e/skills/engineering/to-tickets/SKILL.md), [pstack's poteto-mode guide](https://github.com/cursor/plugins/blob/b7b93c36be9bcc36a74db438e0fd385d660bc559/pstack/docs/guide/02-poteto-mode.md) (handoff format) |
| `to-adr` | [Integralist's `to-adr`](https://github.com/Integralist/agent-skills/blob/1d7fcc44a15104e207b851311520ed4a0afd469d/.agents/skills/to-adr/SKILL.md), [Matt's ADR criteria](https://github.com/mattpocock/skills/blob/d65391149dbb5fe76478e76fa8d5122b2aa5a70e/skills/engineering/domain-modeling/ADR-FORMAT.md) |
| `critique` | [Integralist's `critique`](https://github.com/Integralist/agent-skills/blob/1d7fcc44a15104e207b851311520ed4a0afd469d/.agents/skills/critique/SKILL.md), [pstack `interrogate`](https://github.com/cursor/plugins/blob/b7b93c36be9bcc36a74db438e0fd385d660bc559/pstack/skills/interrogate/SKILL.md) |

**Licenses.** At commit `1d7fcc4`, Integralist's `agent-skills` has no license file for its skills, so no wording is taken from it: only ideas. Matt Pocock's `skills` and pstack are MIT-licensed. The text in this collection is original, and the collection is available under the [MIT License](LICENSE).
