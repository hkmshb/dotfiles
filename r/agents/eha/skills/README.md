# Agent-factory skills

Six Claude Code skills for the agent-factory workflow. They work in any git and GitHub repository. Each skill is a step of [`../PLAYBOOK.md`](../PLAYBOOK.md), with a prompt from [`../PROMPTS.md`](../PROMPTS.md). The prefix `fw-` means "factory workflow".

| Skill | Playbook step | Context | Changes files |
|---|---|---|---|
| `/fw-size <KEY or text>` | Part 1: find the size | current session | no |
| `/fw-brief <KEY> <goal>` | S1: write the brief | current session | the brief only |
| `/fw-brief-check <KEY>` | S2: check the brief | fresh (`context: fork`) | no |
| `/fw-pr-check <PR#> [KEY]` | S8: check the PR against its brief | fresh (`context: fork`) | no |
| `/fw-result <KEY> <PR#>` | S12: draft the Result | current session | no |
| `/fw-daily [YYYY-MM-DD]` | S14: daily line | current session | no |

- Only a person starts them (`disable-model-invocation: true`).
- `fw-brief-check` and `fw-pr-check` run with no conversation history. This obeys the rule "nothing reviews its own work".
- `fw-pr-check` does not replace `/code-review`. Run both.

## Install

The repository's `.gitignore` keeps `.claude/` out of git, except `settings.json` (D-005). Install the skills for your user. Then they work in every project.

From the repository root, link each skill. A link gets updates when you pull:
```bash
mkdir -p ~/.claude/skills &&
for s in fw-size fw-brief fw-brief-check fw-pr-check fw-result fw-daily; do
  ln -sfn "$PWD/docs/factory/skills/$s" ~/.claude/skills/$s
done
```
Start a new Claude Code session. Type `/fw-` to see the skills.

To remove them, delete the six links in `~/.claude/skills/` by name.

## Project settings

The skills read these files in the repository. They work without them, with the defaults.

| File | Used for | Default |
|---|---|---|
| `AGENTS.md` (or `CLAUDE.md`) | Rules, merge tiers, owners | none: `fw-size` asks you |
| `.factory.conf` | `BASE`, `BRIEFS_DIR`, `BRIEF_TEMPLATE` | `origin/HEAD`, `docs/briefs`, `docs/templates/BRIEF.md` |

`.factory.conf` is also the settings file of [`scripts/factory/playbook.sh`](../../../scripts/factory/playbook.sh). Run `playbook.sh --help` for all keys.
