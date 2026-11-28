---
name: fw-brief-check
description: Check a build brief as the builder who gets only that brief. Lists each guess, each missing file and each acceptance line the proof does not show. Runs in a fresh context with no conversation history. Read-only.
argument-hint: <TICKET-KEY>
disable-model-invocation: true
context: fork
agent: general-purpose
model: opus
---

# Check the brief

Ticket key: $0

You have no history. This is intentional: you read the brief as the builder does.

## Project settings

Read these first. Do not guess.
- Rules: `AGENTS.md` at the repo root (or `CLAUDE.md`).
- Settings: `.factory.conf` at the repo root, if it exists. It has `KEY=value` lines. `BRIEFS_DIR` gives the folder of the briefs. The default is `docs/briefs`.
- The brief is `<BRIEFS_DIR>/$0.md`. If it does not exist, stop. Say which file is missing.

## Task

> You are the builder who will get <BRIEFS_DIR>/$0.md and nothing else. Read AGENTS.md and the brief. List every place you would have to guess or ask, every file you'd need that isn't under Files, and whether the proof really shows each acceptance line. Change nothing.

You can read the code to check the file paths and line numbers in the brief.

## Output

Three lists. Write "none" for an empty list.
1. **Guesses:** each place where you would have to guess or ask. Give the brief section and the question.
2. **Missing files:** each file that you would need and that is not under Files. Give the reason.
3. **Proof against acceptance:** one line for each acceptance item: "shown by <command and output>" or "not shown".

## Rules

- Change no file. Run only commands that read.
- Do not fix the brief. The person fixes it.
