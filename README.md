# Personal agent skills

I built these skills for my own development workflow. I use them alongside pstack in Cursor and Claude Code.

For a bounded fix, I give pstack the reproduction, constraints, and pass/fail check. For a change that needs agreement, I use whichever skill produces the missing decision or artifact. Once a slice is ready, I hand it to pstack for implementation and verification. For quick questions about current behavior or history, I use pstack’s `/how` and `/why` in Cursor or `/pstack:how` and `/pstack:why` in Claude Code. [pstack workflow guide](https://github.com/cursor/plugins/blob/main/pstack/docs/guide/02-poteto-mode.md), [Claude Code adapter](https://github.com/cursor/plugins/blob/main/pstack/docs/harness/claude-code.md)

## Choose a skill

| Skill | When to use it |
| --- | --- |
| [`clarify`](skills/clarify/SKILL.md) | Explain current behavior or trace the history behind it. |
| [`design-interview`](skills/design-interview/SKILL.md) | Agree on future behavior, terminology, and trade-offs. |
| [`technical-research`](skills/technical-research/SKILL.md) | Gather the evidence needed to make a technical choice. |
| [`new-initiative`](skills/new-initiative/SKILL.md) | Align Product and Engineering through Project, Discovery, and Design. |
| [`to-spec`](skills/to-spec/SKILL.md) | Record agreed behavior with observable acceptance criteria. |
| [`to-plan`](skills/to-plan/SKILL.md) | Turn a spec or brief into ordered, verifiable slices. |
| [`to-tasks`](skills/to-tasks/SKILL.md) | Prepare one ready slice for implementation. |
| [`to-adr`](skills/to-adr/SKILL.md) | Preserve a settled architectural trade-off. |
| [`critique`](skills/critique/SKILL.md) | Review an RFC, spec, or plan and suggest concrete revisions. |

Skills that produce artifacts save Markdown in the target project. They follow the requested destination or the project’s convention. The fallback is `docs/changes/<topic-slug>/` for change documents and `docs/adr/` for ADRs. Task briefs carry the source criterion and plan slice so the implementer can find the original agreement.

## Install the custom skills

From a checkout of this repository, switch to the commit or tag you want to install. Run the commands below in Bash from that checkout.

| Tool | Personal install directory | Project install directory |
| --- | --- | --- |
| Cursor | `~/.cursor/skills/` | `.cursor/skills/` |
| Claude Code | `~/.claude/skills/` | `.claude/skills/` |

For a project install, resolve the destination relative to the target project. Cursor also reads the Claude Code skill directories, so a single copy in the Claude Code location can serve both tools. Before copying, check the tool’s skill list for same-name skills from other sources. [Cursor skill directories](https://cursor.com/docs/skills#skill-directories), [Claude Code skill locations](https://code.claude.com/docs/en/skills#choose-where-skills-load)

```bash
dest="$HOME/.cursor/skills"
# Claude Code personal install: dest="$HOME/.claude/skills"
# Project install: dest="/absolute/path/to/project/.claude/skills"

install_skills() (
  set -eu
  for source in "$@"; do
    source=${source%/}
    name=${source##*/}
    target="$dest/$name"
    if [ ! -f "$source/SKILL.md" ]; then
      printf 'Skill not found: %s\n' "$source" >&2
      exit 1
    fi
    if [ -e "$target" ] || [ -L "$target" ]; then
      printf 'Already installed: %s\n' "$target" >&2
      exit 1
    fi
  done

  mkdir -p -- "$dest"
  for source in "$@"; do
    cp -R -- "${source%/}" "$dest/"
  done
)

install_skills skills/to-spec       # Install one skill.
# install_skills skills/*/          # Use this line instead to install all nine.
```

Type `/to-spec` to select the skill in either tool. For an update, check out the desired revision, move the previously installed folder out of the skill directories, and run the same copy command. To remove a skill, move its installed folder out of the directory the tool scans. Keep a backup if you edited your installed copy.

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

## Worked handoff for duplicate invoices

Suppose an event consumer can receive the same invoice event twice. The design interview settles that an event ID stays the same across delivery attempts. The documents would carry that decision forward like this.

| Artifact | What it carries |
| --- | --- |
| `docs/changes/invoice-events/spec.md` | **AC-02.** Delivering the same event ID twice produces exactly one invoice. Delivering two distinct IDs produces two invoices. |
| `docs/changes/invoice-events/plan.md` | **S1** makes the agreed event ID available to the consumer. **S2** uses it to make retries safe and verifies both cases in AC-02. S2 depends on S1. |
| `docs/changes/invoice-events/tasks-s2.md` | **S2/T-01.** Implement the consumer behavior in AC-02 after S1 merges. Preserve the event schema and return the test command, result, and observed invoice counts. |

In this example, the documents are committed on the target repository branch `feature/invoice-events` and S1 has merged into its base. Start the prompt with `/poteto-mode Implement S2/T-01 in billing-service.` in Cursor or `/pstack:poteto-mode Implement S2/T-01 in billing-service.` in Claude Code. Follow it with the same brief.

```text
Use the billing-service checkout at feature/invoice-events. Read
docs/changes/invoice-events/spec.md (AC-02), plan.md (S2), and
tasks-s2.md (T-01) in the same directory. S1 is merged into the base.
If this checkout lacks S1 or the event ID, report the blocker.

Replay one event ID twice and verify that exactly one invoice exists.
Deliver two distinct event IDs and verify that two invoices exist.
Preserve the event schema. Run the consumer integration checks for both
cases. Return the changed paths, exact test command and result, observed
invoice counts, and any unmet criterion. Stop after S2 for review.
```

Give a cloud worker a branch or commit it can access, or include the relevant brief directly. Give the run one coordinator and let that lead verify the combined result when several agents contribute. [pstack handoff and parallel work guidance](https://github.com/cursor/plugins/blob/main/pstack/docs/guide/02-poteto-mode.md)

## Upstream references

The collection uses original instructions and examples. Matt Pocock’s interviews and ticket slicing informed how it settles decisions and hands off work. Integralist’s skills informed the artifact workflow. The links below record the revisions used as references.

| Local skill | Upstream references |
| --- | --- |
| `clarify` | [Integralist’s `explain-code`](https://github.com/Integralist/agent-skills/blob/1d7fcc44a15104e207b851311520ed4a0afd469d/.agents/skills/explain-code/SKILL.md), [`clarify`](https://github.com/Integralist/agent-skills/blob/1d7fcc44a15104e207b851311520ed4a0afd469d/.agents/skills/clarify/SKILL.md) |
| `design-interview` | [Matt’s `grill-with-docs`](https://github.com/mattpocock/skills/blob/d65391149dbb5fe76478e76fa8d5122b2aa5a70e/skills/engineering/grill-with-docs/SKILL.md), [`grilling`](https://github.com/mattpocock/skills/blob/d65391149dbb5fe76478e76fa8d5122b2aa5a70e/skills/productivity/grilling/SKILL.md), [`domain-modeling`](https://github.com/mattpocock/skills/blob/d65391149dbb5fe76478e76fa8d5122b2aa5a70e/skills/engineering/domain-modeling/SKILL.md) |
| `technical-research` | [Integralist’s `research`](https://github.com/Integralist/agent-skills/blob/1d7fcc44a15104e207b851311520ed4a0afd469d/.agents/skills/research/SKILL.md), [Matt’s `research`](https://github.com/mattpocock/skills/blob/d65391149dbb5fe76478e76fa8d5122b2aa5a70e/skills/engineering/research/SKILL.md), [pstack prototype playbook](https://github.com/cursor/plugins/blob/b7b93c36be9bcc36a74db438e0fd385d660bc559/pstack/skills/poteto-mode/playbooks/prototype.md) |
| `new-initiative` | [Integralist’s `pdd`](https://github.com/Integralist/agent-skills/blob/1d7fcc44a15104e207b851311520ed4a0afd469d/.agents/skills/pdd/SKILL.md) |
| `to-spec` | [Integralist’s `to-spec`](https://github.com/Integralist/agent-skills/blob/1d7fcc44a15104e207b851311520ed4a0afd469d/.agents/skills/to-spec/SKILL.md), [Matt’s `to-spec`](https://github.com/mattpocock/skills/blob/d65391149dbb5fe76478e76fa8d5122b2aa5a70e/skills/engineering/to-spec/SKILL.md) |
| `to-plan` | [Integralist’s `to-plan`](https://github.com/Integralist/agent-skills/blob/1d7fcc44a15104e207b851311520ed4a0afd469d/.agents/skills/to-plan/SKILL.md), [pstack multi-phase planning](https://github.com/cursor/plugins/blob/b7b93c36be9bcc36a74db438e0fd385d660bc559/pstack/skills/poteto-mode/playbooks/multi-phase-plan.md) |
| `to-tasks` | [Integralist’s `to-tasks`](https://github.com/Integralist/agent-skills/blob/1d7fcc44a15104e207b851311520ed4a0afd469d/.agents/skills/to-tasks/SKILL.md), [Matt’s `to-tickets`](https://github.com/mattpocock/skills/blob/d65391149dbb5fe76478e76fa8d5122b2aa5a70e/skills/engineering/to-tickets/SKILL.md) |
| `to-adr` | [Integralist’s `to-adr`](https://github.com/Integralist/agent-skills/blob/1d7fcc44a15104e207b851311520ed4a0afd469d/.agents/skills/to-adr/SKILL.md), [Matt’s ADR criteria](https://github.com/mattpocock/skills/blob/d65391149dbb5fe76478e76fa8d5122b2aa5a70e/skills/engineering/domain-modeling/ADR-FORMAT.md) |
| `critique` | [Integralist’s `critique`](https://github.com/Integralist/agent-skills/blob/1d7fcc44a15104e207b851311520ed4a0afd469d/.agents/skills/critique/SKILL.md), [pstack `interrogate`](https://github.com/cursor/plugins/blob/b7b93c36be9bcc36a74db438e0fd385d660bc559/pstack/skills/interrogate/SKILL.md) |

See [PLAN.md](PLAN.md) for the implementation plan and manual checklist. The original collection is available under the [MIT License](LICENSE).
