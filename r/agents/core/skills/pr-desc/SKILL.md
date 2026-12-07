---
name: pr-description
description: Compose a concise pull request description (overview + how to test) from the actual changes on the current git branch or jj bookmark. Use when the user asks to write, draft, or generate a PR description, PR body, or pull request summary.
---

# PR Description

Describe the work actually done on the current branch, based on the diff 
against its base. Print ONE markdown description. Do not create or edit the PR.

## 1. Gather changes

Detect the VCS: a `.jj/` directory means jj (prefer it even if `.git/` exists); 
otherwise git.

**git**
- Branch: `git rev-parse --abbrev-ref HEAD`
- Base: the user's base if given; else `git symbolic-ref --short 
  refs/remotes/origin/HEAD`; else `main`, then `master`.
- Read: `git log --oneline <base>..HEAD`, `git diff --stat <base>...HEAD`, 
  `git diff <base>...HEAD`.

**jj**
- Bookmark: `jj log -r '@ | @-' --no-graph -T 'bookmarks'`
- Base: the user's base if given; else `trunk()`.
- Read: `jj log -r 'trunk()..@'`, `jj diff --from 'trunk()' --to @ --stat`, 
  `jj diff --from 'trunk()' --to @`.

Also check what the repo offers for running and testing: `justfile`, 
`compose*.yml` / `docker-compose*.yml`, `Dockerfile*`, `.env.example`, 
`Makefile`, `package.json` scripts, test config.

### Stop and ask if the repo is not in the expected state

Ask one short question and wait when:
- The current branch is the base, or has no commits ahead of it.
- git HEAD is detached, or no jj bookmark is on `@` or `@-`.
- The base cannot be resolved.
- There are uncommitted or untracked changes (git), or a non-empty working copy 
  with no bookmark (jj): ask whether to include them.
- The branch has unresolved conflicts.

## 2. Output

Produce exactly this structure. Omit any line or section with no real content.

```markdown
## Overview

<1–2 sentences: what this PR does and why.>

- <core change, one per bullet>

**Env vars:** `NAME` added/changed/removed — purpose (default if any)
**New subsystems:** <name — one-line role>
**Docker:** <image, service, compose, or build changes>
**Just:** <recipes added/changed/removed>
**Architecture:** <design or structural change>
**Migrations:** <what changes; reversible or not>
**⚠ Breaking:** <what breaks and required action>

## How to test

- <What to set in which config file, if needed.>
- <What to start, whether to rebuild or restart first, and the command.>
- <Feature: what to do and where. Expected: what the tester should see.>
- <Which tests to run for the changed features, and the command.>

## Screenshots

<!-- Add before/after screenshots of the UI changes -->

## Reviewer notes

- <area needing careful review, or rollout risk>
```

## Rules

1. **Truth from the diff.** Describe only what the diff contains. Commit 
   messages are hints; the diff wins. Never claim behavior that is not 
   implemented.
2. **No code references in Overview:** no file paths, function/class names, 
   line numbers, or snippets. Allowed: env var names, service and recipe names, 
   user-visible routes or UI labels.
3. **Overview bullets** describe changes by effect ("Login is rate-limited per 
   client"), not by mechanism. Group related changes; ≤ 6 bullets.
4. **How to test** is a bullet list, in the order the tester performs it. Each 
   bullet is one or two short, complete sentences a tester new to the change can 
   follow without reading the code: say what to do, where, and what should 
   happen. Brief, but never cryptic: no shorthand, arrows, or bare commands 
   without a sentence explaining them. Assume the tester has checked out the 
   latest code.
   - Env/config: state exactly what to add or change (e.g. "Set 
     `FEATURE_X=true` in `.env`"). Skip if nothing changed.
   - Start: use commands that exist in the repo (prefer `just` recipes, then 
     compose, then package scripts). Say **rebuild** (`--build`) when 
     Dockerfiles, dependencies, or build inputs changed; say **restart** when 
     only env or config changed. Never invent commands.
   - Features: one bullet per check. Name the feature, say where to go (page, 
     route, endpoint) and what to do, then state the expected result as 
     "Expected: …". Cover UI and backend (e.g. a `curl` call) as applicable, 
     including one failure/edge case for key changes.
   - Tests: run only the tests for added or modified features, using the 
     narrowest command that exists (file, package, or filter). If no tests 
     cover the change, say so in one bullet.
5. **Screenshots** only when the diff changes UI. **Migrations** only when the 
   diff adds or changes schema/data migrations. **Reviewer notes** only for real 
   risks: security, data loss, performance, rollout order, or tricky logic. 
   ≤ 2 bullets.
6. **Breaking changes** always get the ⚠ line when present: removed/renamed 
   env vars, API or schema contract changes, required manual steps.
7. **No fluff:** no "This PR...", no restating the title, no praise, no 
   summaries of summaries. Total output ≤ ~50 lines.
8. Output the markdown only, with no commentary before or after, except any 
   question required by "Stop and ask".
