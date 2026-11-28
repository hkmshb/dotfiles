---
name: fw-daily
description: Draft your one-line daily update for the agent-factory workflow - what you shipped, what is next, what is blocked, and the team's merges since the last update. Read-only.
argument-hint: "[since YYYY-MM-DD, default: yesterday]"
disable-model-invocation: true
---

# Draft the daily line

Since: $ARGUMENTS
If this is empty, use yesterday's date. Get it with `date -v-1d +%F` (macOS) or `date -d yesterday +%F` (Linux).

## Project settings

- Repository: `gh repo view --json nameWithOwner -q .nameWithOwner`. Use it as `<repo>` below.

## Task

> Summarise since <date>, in one line: what I shipped (merged PRs), what's next, what's blocked, and merges since <date>. Use gh pr list -R <repo> --state merged --author @me --search "merged:>=<date>" for what I shipped, the same without --author for the team's merges, gh pr list -R <repo> --author @me for my open PRs, and tuios list-agents. Change nothing.

- If `tuios` is not installed, leave out the agents. Say so.
- "Next" comes from your open PRs and the agents that work now.
- "Blocked" comes from open PRs with failed checks, requested changes, or no review. If nothing is blocked, write "nothing".

## Output

One line, in this form:

`Shipped: <PRs>. Next: <items>. Blocked: <items>. Team merges since <date>: <n>.`

Then, under the line, the PR numbers you used, so the person can check them.

## Rules

- Change no file. Run only commands that read.
- Do not post the line. The person posts it.
