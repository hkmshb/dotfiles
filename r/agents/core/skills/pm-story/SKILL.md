---
name: pm-story
description: Create a concise user story (Cohn format) with testable acceptance criteria and out-of-scope items. Use when the user asks to write, draft, or refine a user story for a user-facing software feature.
---

# User Story

Produce ONE user story in exactly this structure. No extra sections, no 
commentary outside the story.

```markdown
# <Title: verb phrase, ≤ 70 chars, no jargon>

**As a** <specific role>, **I want** <capability>, **so that** <benefit>.

**Context:** 1–2 sentences. Why this matters, current state, key constraints.
Assumption: <only if a default was chosen>

**Acceptance criteria:**
- Given <state>, when <action>, then <observable outcome>.
- <rule-based criterion for non-functional constraints>

**Out of scope:**
- <1–3 items a reader might assume are included>

**Depends on:** <story, task, service, or approval>
**Design:** <link to mockup/spec>
**Estimate (optional):** <size> (suggested — <basis, ≤ 10 words>)
```

## Rules

1. **Cohn format is mandatory** for the description line.
   - Role is a specific actor (e.g. "clinic admin", "first-time patient"), not 
     "the system" and not a bare "user" when a narrower role exists.
   - Benefit states the user's outcome; it must not restate the capability.
2. **One story = one deliverable**, small enough to finish in one iteration. If 
   the request bundles multiple capabilities, or needs more than ~8 acceptance 
   criteria, split (by workflow step, business rule, or data variation) and say 
   so in one line before the first story.
3. **Acceptance criteria:**
   - Behavior: Given/When/Then, one scenario per bullet, one `when` per 
     scenario. Use `and` sparingly; if a scenario needs several, split it.
   - Non-functional constraints (performance, accessibility, security, 
     localization): rule-based bullets with a measurable threshold, e.g. 
     "Search results return in < 2 s for 95% of requests."
   - Observable behavior only — never implementation details (no "stored as X", 
     "uses API Y"), unless the constraint is itself a business requirement.
   - Cover the happy path, then where applicable: invalid input, 
     duplicate/conflict, error state, permission edge cases. Skip categories 
     that do not apply; do not pad.
   - **Exclude Definition of Done items** (code reviewed, tests written, CI 
     green, docs updated) — those apply to every story.
   - Every criterion verifiable without asking the author a question.
4. **Out of scope** is required. List what a reader might reasonably assume is 
   included but is not.
5. **Depends on:** blocking stories, tasks, services, or approvals. **Design:** 
   link to mockup or spec. Omit either line if none.
6. **Estimate (optional):** always output this line with a value. The label 
   marks it as optional for the team to accept or change.
   - If the user gives an estimate, use it as-is, without `(suggested …)`.
   - Otherwise, deduce one from the acceptance criteria and deliverables 
     (number of scenarios, UI and backend surfaces touched, unknowns, 
     non-functional constraints) and mark it `(suggested — <basis>)`.
   - Unit: the user's unit if known; else T-shirt size: XS (< ½ day), 
     S (~1 day), M (2–3 days), L (4–5 days), XL (> 1 week).
   - If the suggestion is XL, say the story should likely be split (see 
     rule 2).
7. **Ambiguity:** if a behavior is unspecified and materially affects the story, 
   pick the simplest reasonable default, state it on an `Assumption:` line under 
   Context, and continue. Do not ask unless the choice changes scope.
8. **No fluff:** no introductions, no justifications, no "this story will 
   enable...". Total output ≤ ~40 lines.
9. If the work has no user-visible change (refactor, infra, chore, spike), use 
   the `pm-task-v2` skill instead — say so in one line.
