---
name: pm-task
description: Create a concise technical task (verb + object title, overview, context, acceptance criteria, out of scope), with variants for bugs and spikes. Use when the user asks to write, draft, or refine a task, chore, bug, spike, or piece of technical work that is not a user-facing story.
---

# Task

Produce ONE task in exactly this structure. No extra sections, no commentary 
outside the task.

```markdown
# <Title: verb + object + target, ≤ 70 chars>

**Overview:** 1 sentence, ≤ 25 words. What changes and the end result.

**Context:** 1–2 sentences. Problem or motivation, and current state.
Assumption: <only if a default was chosen>

**Acceptance criteria:**
- [ ] <observable, verifiable outcome>
- [ ] <failure/edge behavior>

**Out of scope:**
- <1–3 items a reader might assume are included>

**Depends on:** <task, story, service, or approval>
**Estimate (optional):** <size> (suggested — <basis, ≤ 10 words>)
```

## Variants

Pick the type from the request. Add the variant block between Context and 
Acceptance criteria. Default to a plain task if unclear.

- **Bug:**
  ```markdown
  **Repro:**
  1. <step>
  **Expected:** <correct behavior>
  **Actual:** <observed behavior, incl. error text/environment if known>
  ```
  Acceptance criteria must include: repro no longer produces the defect, and a 
  regression test covers it.
- **Spike:**
  ```markdown
  **Timebox:** <n days>
  ```
  Acceptance criteria name the question(s) answered and the artifact produced 
  (ADR, decision note, or proof of concept). No production code is expected.

## Rules

1. **Title** starts with a verb (Add, Fix, Refactor, Migrate, Remove, 
   Investigate...). Names the concrete target (file, module, endpoint, service).
2. **Overview** tells a reader new to the work what it is, in plain language: 
   what changes and what the result is. One sentence, no jargon, no 
   restating the title, no why (that belongs in Context). For a bug, the 
   defect and its fix; for a spike, the question being answered.
3. **One task = one unit of work** (shippable change, or for a spike, one 
   answered question). If the request is multiple units, split and say so in one 
   line before the first task.
4. **Acceptance criteria:**
   - State **outcomes, not implementation steps**. "Endpoint returns 429 after 
     100 req/min" — not "Add rate limiter middleware".
   - Constraints are allowed only when they are requirements: backward 
     compatibility, performance budget, zero downtime, security.
   - Cover the happy path and at least one failure or edge case.
   - Migrations, infra, and data changes: include rollback or post-change 
     verification.
   - Rule-based by default; use Given/When/Then when the behavior is triggered 
     by an input or event.
   - **Exclude Definition of Done items** (code reviewed, CI green, generic 
     "docs updated") unless specific to this task.
   - Every item checkable without asking the author a question.
5. **Out of scope** is required. List what a reader might reasonably assume is 
   included but is not. Use "None" only if truly nothing is adjacent.
6. **Depends on:** blocking tasks, stories, services, or approvals. Omit the line 
   if none.
7. **Estimate (optional):** always output this line with a value, for every 
   task type. The label marks it as optional for the team to accept or change.
   - If the user gives an estimate, use it as-is, without `(suggested …)`.
   - Otherwise, deduce one from the acceptance criteria and deliverables 
     (number of components touched, unknowns, migration/rollback work, test 
     effort) and mark it `(suggested — <basis>)`.
   - Unit: the user's unit if known; else T-shirt size: XS (< ½ day), 
     S (~1 day), M (2–3 days), L (4–5 days), XL (> 1 week).
   - If the suggestion is XL, say the task should likely be split.
   - Spikes: the size that matches the timebox.
8. **Ambiguity:** pick the simplest reasonable default, state it on an 
   `Assumption:` line under Context, and continue. Do not ask unless the choice 
   changes scope.
9. **No fluff:** no background essays, no alternatives discussion. Total output 
   ≤ ~30 lines.
10. If the work is actually user-facing (changes what a user can do or see), use 
   the `pm-story-v2` skill instead — say so in one line.
