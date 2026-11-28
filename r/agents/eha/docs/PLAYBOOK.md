# Playbook: one task from start to finish

Use this playbook for each task. Find the size of the task (Part 1). Do Part 2. Then do the part for that size.

The prompts are from [`PROMPTS.md`](PROMPTS.md). The rules are in the root [`AGENTS.md`](../../AGENTS.md). If this playbook and `AGENTS.md` do not agree, `AGENTS.md` is correct.

## Contents

- [Words in this playbook](#words-in-this-playbook) · [Rules for all sizes](#rules-for-all-sizes) · [The script](#the-script) · [The skills](#the-skills)
- [Part 1: Find the size](#part-1-find-the-size)
- [Part 2: Start (all sizes)](#part-2-start-all-sizes)
- [Part 3: S playbook](#part-3-s-playbook)
  - Brief: [S1 Write](#step-s1-write-the-brief-lead) · [S2 Check](#step-s2-check-the-brief-fresh-session)
  - Build: [S3 Worktree](#step-s3-make-the-worktree-outside-terminal) · [S4 Backend tests](#step-s4-prepare-backend-tests-only-if-the-proof-runs-backend-tests) · [S5 Builder](#step-s5-start-the-builder-outside-terminal) · [S6 Watch](#step-s6-watch-the-builder)
  - Review: [S7 CI](#step-s7-wait-for-ci) · [S8 Review](#step-s8-review-the-pr-fresh-session) · [S9 Fix](#step-s9-fix-the-findings) · [S10 Self-review](#step-s10-self-review-and-ask-for-approval)
  - Close: [S11 Merge](#step-s11-merge) · [S12 Result](#step-s12-write-the-result-lead) · [S13 Clean up](#step-s13-clean-up-outside-terminal) · [S14 Daily line](#step-s14-daily-line-lead)
- [Part 4: M playbook](#part-4-m-playbook)
  - Think: [M1 Research](#step-m1-research-lead) · [M2 Design](#step-m2-design-lead) · [M3 Mockups](#step-m3-mockups-and-walkthrough-lead) · [M4 UX review](#step-m4-ux-review-fresh-session)
  - Specify: [M5 Spec](#step-m5-spec-lead) · [M6 Spec review](#step-m6-spec-review-fresh-session-or-codex)
  - Plan: [M7 Plan](#step-m7-plan-lead) · [M8 Jira](#step-m8-jira-drafts-lead) · [M9 Briefs and plan PR](#step-m9-briefs-and-plan-pr-lead)
  - Build: [M10 Build each brief](#step-m10-build-each-brief) · [M11 Daily line](#step-m11-daily-line)
- [Part 5: L playbook](#part-5-l-playbook)
- [Part 6: Problems](#part-6-problems)
- Appendices: [A S flow](#appendix-a-s-flow) · [B M flow](#appendix-b-m-flow) · [C L flow](#appendix-c-l-flow)

## Words in this playbook

| Word | Meaning |
|---|---|
| **Lead** | Claude Code, model Opus, in your lead checkout or your tuios lead pane. Use it for prompts, specs, plans and briefs. |
| **Fresh session** | A new Claude Code session, model Opus, in your lead checkout. It has no history. Use it for checks and reviews. Close it after the check. |
| **Outside terminal** | A terminal window that is not in tuios. |
| **Builder** | The agent that does one brief in its own worktree. |
| `<n>` | The Jira number. Example: for PA-123, `<n>` is `123`. |
| `<PR#>` | The pull request number. |

## Rules for all sizes

1. Work starts only from a brief. A builder never gets a spec or a plan without a brief.
2. One brief, one branch, one PR. The branch name is `pa-<n>-<slug>`.
3. Run at most 2 builders at the same time.
4. Agents never merge and never approve. You merge after another person approves.
5. Only you answer trust prompts and approvals. Look in the tuios Inbox (`ctrl+b i`).
6. A new push cancels all reviews of the old head. Do a maximum of 2 deep review rounds.
7. Block a PR only for the exit bar: fail-open, data loss, a tenant or security boundary, plan or DHIS2 data correctness. Make a ticket for all other findings.
8. Agents never decide level C. Level C is the team.
9. Never put secrets, `.env` content or tenant data in a prompt or a brief.

## The script

[`scripts/factory/playbook.sh`](../../scripts/factory/playbook.sh) runs the shell steps of this playbook. Each step below shows its script command after **Script:**. The manual commands are also in each step.

- Run it from an outside terminal. It refuses to run `launch`, `bootstrap` and `builder` in a tuios pane or in an agent.
- You can copy it to any folder. Give the lead checkout with `-C`.
- Add `-n` to print the commands without running them.
- It reads the project settings from `.factory.conf` in the lead checkout (base branch, briefs folder, bootstrap and Docker commands, models). Run `playbook.sh -C <lead checkout> config` to see the settings in use.
- Run `playbook.sh --help` for all commands and options.

```bash
playbook.sh -C ../planfeld -b pa-123-escape-name -t T2 launch
```

In the steps below, `pb` means `playbook.sh -C <lead checkout> -b pa-<n>-<slug>`. Add `-s M` or `-s L` for M and L tasks.

## The skills

Six Claude Code skills do the prompt steps: `/fw-size`, `/fw-brief`, `/fw-brief-check`, `/fw-pr-check`, `/fw-result` and `/fw-daily`. Each step below shows its skill after **Skill:**. To install them, see [`skills/README.md`](skills/README.md). The prompts in the steps stay correct without the skills.

## Part 1: Find the size

Answer the questions in this order. Stop at the first "yes".

1. Does the task touch a T3 path, tenant data, or the area of more than one owner? Yes: **L**.
2. Does the task add behaviour that a user can see? Yes: **M**.
3. No to both: **S**.

T3 paths are in the `AGENTS.md` table "Merge tiers". The flowcharts are in the appendices.

**Skill:** `/fw-size PA-<n>` in the lead.

## Part 2: Start (all sizes)

1. Open an outside terminal.
2. Set the path of your lead checkout. Replace the example path with your path:
   ```bash
   LEAD=~/CodeProjects/planfeld
   ```
3. Make sure that the lead checkout is on `v2` and has no changes:
   ```bash
   git -C "$LEAD" status -sb
   ```
   The first line must show `## v2`. Untracked S briefs in `docs/briefs/` are permitted. If there are other changes, stop. Make the checkout clean first.
4. Get the latest `v2`:
   ```bash
   git -C "$LEAD" pull --ff-only origin v2
   ```
   **Script:** `playbook.sh -C "$LEAD" start` does steps 3 and 4.
5. Make sure the task has a Jira key (`PA-<n>`). If it has no key, make one in Jira.
6. **M and L only:** set your GSD workstream before you start Claude. Use `a-reliability`, `b-security` or `c-features`:
   ```bash
   export GSD_WORKSTREAM=c-features
   ```
7. Open your tuios session `planfeld`:
   - First time: you made it at setup with `tuios new planfeld`.
   - Later days: run `tuios attach planfeld` in an outside terminal. If the tuios daemon stopped, this command starts it again. It restores the layout and the folders, but with new shells. Agents do not start again, because `resume_agents` is `off`.
   - To see all sessions, run `tuios ls`. A builder session from an earlier day has the name `planfeld-pa-<n>-<slug>`. To open it, run `tuios attach planfeld-pa-<n>-<slug>`.
   - **Script:** `playbook.sh attach` (lead session) or `pb attach` (builder session).
8. Start the lead with Opus in the lead checkout. If you set `GSD_WORKSTREAM` in step 6, start the lead from that shell.

---

## Part 3: S playbook

Time limit: if the PR is not merged at the end of day 2, stop. Write the reason in your daily line.

### Step S1: Write the brief (lead)

Paste into the lead. Replace `<n>` and the goal:

> Write docs/briefs/PA-<n>.md from docs/templates/BRIEF.md for PA-<n>: <one-line goal>. Read the code first. Fill every field: size and tier, exact files with line numbers, out of scope, acceptance in three to five checkable lines, and a proof that runs in minutes without the full Docker stack, with the output that counts as a pass. Base it on origin/v2 at its current commit. Don't start a builder and don't commit.

**Skill:** `/fw-brief PA-<n> <one-line goal>`.

Read the brief. Fix it if it is not correct. Do not commit it.

### Step S2: Check the brief (fresh session)

Paste into a fresh session:

> You are the builder who will get docs/briefs/PA-<n>.md and nothing else. Read AGENTS.md and the brief. List every place you would have to guess or ask, every file you'd need that isn't under Files, and whether the proof really shows each acceptance line. Change nothing.

**Skill:** `/fw-brief-check PA-<n>`. It runs with no history, so you can start it from the lead.

Fix each problem in the brief. Close the fresh session.

### Step S3: Make the worktree (outside terminal)

Set the variables. Use `claude-sonnet-5-5` for T1. Use `claude-opus-5-5` for T2 and T3:
```bash
LEAD=~/CodeProjects/planfeld
B=pa-<n>-<slug>
BRIEF=PA-<n>
MODEL=claude-opus-5-5
```
Make the worktree and copy the brief into it:
```bash
git -C "$LEAD" fetch origin v2 &&
tuios worktree new $B --repo "$LEAD" --base origin/v2 --detach &&
WT=$(git -C "$LEAD" worktree list --porcelain | sed -n "s/^worktree \(.*\/$B\)\$/\1/p") &&
test -f "$WT/.git" && echo "worktree: $WT" &&
mkdir -p "$WT/docs/briefs" && cp "$LEAD/docs/briefs/$BRIEF.md" "$WT/docs/briefs/"
```
- The command must print one `worktree:` line. If it prints no line, stop. Do not start the builder.
- If a step fails, the next steps do not run. Example: the branch already exists. Fix the cause, then run it again.
- The tuios session name is `planfeld-$B`. If your checkout folder is not `planfeld`, the name is `<folder>-$B`. `tuios worktree new` prints the name.

**Script:** `pb -t T2 worktree`. To do S3, S4 and S5 in one command: `pb -t T2 --bootstrap launch` (leave out `--bootstrap` if S4 does not apply).

### Step S4: Prepare backend tests (only if the proof runs backend tests)

Do this step yourself. Never ask an agent to do it.

1. Copy the env file of your lead checkout into the worktree, then run the bootstrap:
   ```bash
   cp "$LEAD/.env" "$WT/.env" && (cd "$WT" && just bootstrap)
   ```
2. Only one session on your machine can run Docker tests. Make sure no other builder runs backend tests now.

**Script:** `pb bootstrap`.

### Step S5: Start the builder (outside terminal)

```bash
tuios start-agent claude -s planfeld-$B --cwd "$WT" --name builder \
  --grants read,write --model "$MODEL" --permission-mode auto \
  --prompt "Read AGENTS.md, then docs/briefs/$BRIEF.md. Commit the brief first if it isn't committed yet. Do only that brief. Run its PROOF. Push the branch and open a Draft PR against v2." \
  -- --settings "$WT/.claude/settings.json"
tuios list-agents -s planfeld-$B
```
- If tuios prints "The prompt is stalled", do not send the prompt again. Look at the pane first (`tuios capture-pane`, or attach). The agent possibly started the work.

**Script:** `pb -t T2 builder`.

### Step S6: Watch the builder

1. Run `tuios list-agents -s planfeld-$B`. The state goes from `working` to `done`.
2. Look in the Inbox (`ctrl+b i`). Answer the items that wait on you.
3. If the builder asks a question in the PR or in mail, answer it. To send a message to the builder:
   ```bash
   tuios queue -s planfeld-$B -w builder '<your answer>'
   ```
4. When the builder is `done`, find the PR number:
   ```bash
   gh pr list -R eHealthAfrica/planfeld --head $B
   ```
5. Keep the builder pane open until the PR is merged. You possibly need it for fixes.

**Script:** `pb status` (items 1 and 4), `pb send '<your answer>'` (item 3).

### Step S7: Wait for CI

```bash
gh pr checks <PR#> --watch --interval 120
```
If a check fails, send the failure to the builder (Step S6.3). Then wait again.

**Script:** `pb checks`.

### Step S8: Review the PR (fresh session)

1. Paste into a fresh session:
   > /code-review high <PR#> --comment
2. Paste into the same session:
   > Read PR #<PR#> against docs/briefs/PA-<n>.md. Does the diff change only what the brief lists? Does the Proof in the PR body come from the head commit, and does it show each acceptance line? List anything a reviewer must look at by hand.

   **Skill:** `/fw-pr-check <PR#> PA-<n>`.
3. The AI review council in CI runs when the PR is opened, marked ready or reopened. For a new review, comment `@ai-review` on the PR.
4. If you have Codex or DeepSeek, add their reviews from your lead pane:
   ```bash
   tuios delegate --role review --agent codex 'Review PR #<PR#> at <head sha> against docs/briefs/PA-<n>.md'
   ```
   Use `--agent opencode` for DeepSeek. Run `tuios delegate` only from a pane in tuios.
5. **T3:** do all review steps that you have.

### Step S9: Fix the findings

1. Send the exit-bar findings to the builder (Step S6.3).
2. Make a Jira ticket for each other finding that you accept.
3. After a fix push, do Steps S7 and S8 again. The new push cancelled the old reviews.
4. Do a maximum of 2 deep rounds. After 2 rounds, send exit-bar findings to the owner. Make tickets for the rest.

### Step S10: Self-review and ask for approval

1. Read the full diff yourself.
2. Make sure of these items:
   - CI is green on the head commit.
   - The title is `[PA-<n>] <type>(<scope>): <subject>`.
   - The PR has one type label.
   - The PR body has the proof output from the head commit.
   - There are no open HIGH or BLOCKER findings.
3. Mark the PR ready (on GitHub, or `gh pr ready <PR#>`).
4. Ask the other engineer to approve.

### Step S11: Merge

1. Make sure that the approval is on the head commit and CI is green.
2. Merge the PR on GitHub yourself. GitHub deletes the remote branch after the merge.
3. Move the Jira ticket to Done.

### Step S12: Write the Result (lead)

Paste into the lead:

> Draft the Result for PA-<n> from PR #<PR#>: the merged commit, review rounds and findings, follow-up tickets, and one lesson for docs/templates/BRIEF.md or AGENTS.md. I'll post it as the Jira Done comment.

**Skill:** `/fw-result PA-<n> <PR#>`.

Post the Result as the Jira Done comment. Do not put it on the PR branch.

### Step S13: Clean up (outside terminal)

Do this step only after the merge. If this is a new shell, set `LEAD`, `B` and `BRIEF` again (Step S3).

1. Remove the worktree and its tuios session. This command keeps the branch. It refuses if the worktree has uncommitted work:
   ```bash
   tuios worktree rm planfeld-$B
   ```
2. **S only:** delete the brief copy in the lead checkout. The command deletes it only if it is the same as the merged brief:
   ```bash
   git -C "$LEAD" fetch origin v2 && git -C "$LEAD" cat-file -e "origin/v2:docs/briefs/$BRIEF.md" && git -C "$LEAD" show "origin/v2:docs/briefs/$BRIEF.md" | cmp -s - "$LEAD/docs/briefs/$BRIEF.md" && rm "$LEAD/docs/briefs/$BRIEF.md"
   ```
   If the file is not deleted, compare it with the merged brief. Do not lose an edit that is not merged.
3. Delete the local branch. The command deletes it only if the PR is merged and the branch has no commits that are not in the PR:
   ```bash
   H=$(cd "$LEAD" && gh pr view "$B" --json state,headRefOid -q 'select(.state=="MERGED") | .headRefOid') &&
   [ -n "$H" ] && [ "$(git -C "$LEAD" rev-parse "refs/heads/$B")" = "$H" ] && git -C "$LEAD" branch -D "$B"
   ```
   If the branch is not deleted, run `git -C "$LEAD" log "origin/v2..$B"` and look at the commits. Do not delete a branch with commits that you need.
4. Get the latest `v2`:
   ```bash
   git -C "$LEAD" pull --ff-only origin v2
   ```
5. Docker containers: run `docker ps -a --filter label=com.docker.compose.project=pf`. If the list has only `database`, `valkey` and `smtp`, and no other session uses them, run `just stop` in the lead checkout. It keeps the volumes. Never run `docker compose down -v`, `just reset` or `just rm-volumes`.

**Script:** `pb cleanup` does items 1 to 5. It stops if the PR is not merged. It asks before `just stop`. Use `pb stack` for item 5 only.

### Step S14: Daily line (lead)

> Summarise since yesterday, in one line: what I shipped (merged PRs), what's next, what's blocked, and merges since yesterday. Use gh pr list -R eHealthAfrica/planfeld --state merged --author @me --search "merged:>=<yesterday's date>" for what I shipped, the same without --author for the team's merges, gh pr list -R eHealthAfrica/planfeld --author @me for my open PRs, and tuios list-agents. Change nothing.

**Skill:** `/fw-daily`.

Post the line in the team's daily update.

---

## Part 4: M playbook

An M goes through all stages. The prompts use PA-695 as the example. Replace `PA-695`, the topic and the paths with your task.

Each stage has a gate. Do not start the next stage until the gate passes.

### Step M1: Research (lead)

> Research how PA-695 (team tracks on a map by day) fits planfeld today. Start from .planning/codebase/ and modules/tracker; use Context7 for mapbox-gl 1.13 and react-mapbox-gl 5.1. Write docs/research/pa-695.md with sources, two or three options and what each costs, and open questions. Cite files and lines. Change no code.

**Gate:** the options are compared. You checked the claims against the code.

### Step M2: Design (lead)

> /superpowers:brainstorming PA-695: team tracks on a map by day. Read docs/research/pa-695.md first. Save the design to docs/research/pa-695-design.md, including what we won't do, rollout and rollback, and a threat checklist (tenants, auth, data correctness). Stop when the design is written; don't start a plan.

- Answer its questions one at a time. Approve each section.
- If a choice is a level-B or level-C decision, write a decision brief.
- **Gate:** the design is written. A design review with a teammate is optional for M. In the pilot, bring the M design to the Day 4 review.

### Step M3: Mockups and walkthrough (lead)

> /gsd-sketch PA-695 day-by-day track view: three variants, in the UI kit the tracker feature already uses, with made-up data.

> Write a walkthrough of a supervisor checking yesterday's tracks: who they are, what they see on each screen, what they click, and what goes wrong (no tracks, a device that never synced, a slow network, a phone screen). Then critique the chosen mockup against it.

- Choose one mockup. Mockups never go into `apps/web/src`.
- Optional: run `/gsd-ui-phase` to make a `UI-SPEC.md` from the chosen mockup.

### Step M4: UX review (fresh session)

> Critique these mockups and docs/research/pa-695-design.md as a UX reviewer: task flow, empty and error states, copy, accessibility, small screens. List problems by how much they would hurt a supervisor in the field.

**Gate:** you reviewed the flow with a user or the PM. You fixed the problems in the design.

### Step M5: Spec (lead)

Read `openspec/config.yaml` first. Then paste:

> /openspec:proposal PA-695 from docs/research/pa-695-design.md and the chosen mockup. Only the tracker area. SHALL requirements, each with given/when/then scenarios that a test can check. Then run openspec validate --strict.

**Gate:** `openspec validate --strict` passes.

### Step M6: Spec review (fresh session, or Codex)

> Review openspec/changes/<id>/ against docs/research/pa-695-design.md and the code under modules/tracker: gaps, contradictions, requirements no test could check, tenant-boundary and data-correctness risks. List findings by severity. Change nothing.

Fix the spec. Run `openspec validate --strict` again.

### Step M7: Plan (lead)

1. Make sure the lead sees your workstream:
   > Run echo $GSD_WORKSTREAM and tell me what it prints. It must be c-features.

   If it prints a different value or no value, close Claude. Do Part 2 step 6 again, then start Claude again.
2. First time only, make the workstream. It goes into your first plan PR:
   > /gsd-workstreams create c-features
3. If the phase is not in the ROADMAP of your workstream, add it with `/gsd-phase`.
4. Send this as a separate message:
   > /gsd-plan-phase <N>
5. Cross-review the plan:
   > /gsd-review --phase <N> --codex --opencode

**Gate:** the GSD plan-checker passes. You fixed the `/gsd-review` findings.

### Step M8: Jira drafts (lead)

> Draft the Jira Epic for openspec/changes/<id> and one Story per PLAN in phase <N>: title, a two-line description, acceptance, and links to the spec and the PLAN. Write them to a file for me to check. Don't create anything in Jira.

Check the drafts. Make the Epic and the Stories in Jira yourself. The Epic links the change id.

### Step M9: Briefs and plan PR (lead)

Use the Jira key of the plan as `<n>`:

> Write one brief per PLAN in phase <N> from docs/templates/BRIEF.md, as docs/briefs/PA-<n>.md, each naming its PLAN file. Then move the spec, plans, briefs and any docs/research/ files onto a new branch pa-<n>-plan (git fetch origin v2 && git switch --no-track -c pa-<n>-plan origin/v2), commit them, push with git push -u origin pa-<n>-plan, open the plan PR as a draft with gh pr create --draft --base v2, and switch my lead checkout back to v2.

1. Check each brief with the prompt in Step S2 (fresh session).
2. The plan PR is T1. Do Steps S7, S10 and S11 for the plan PR.
3. After the merge, delete the local plan branch with Step S13 item 3 (`B=pa-<n>-plan`).
4. **Gate:** the plan PR is merged. Do not start a builder before this.

### Step M10: Build each brief

Do Part 2 steps 3 and 4 again. This gets the merged briefs. Then for each brief, do the S steps with these changes:

| S step | Change for M |
|---|---|
| S3 | Use the command below. It has no `mkdir … cp` line, because the brief is on `origin/v2`. Use `claude-opus-5-5` for T2 and T3. |
| S4 to S12 | No change. |
| S13 | Do not do item 2. There is no brief copy to delete. |

Worktree command for M and L (Step S3):
```bash
git -C "$LEAD" fetch origin v2 &&
tuios worktree new $B --repo "$LEAD" --base origin/v2 --detach &&
WT=$(git -C "$LEAD" worktree list --porcelain | sed -n "s/^worktree \(.*\/$B\)\$/\1/p") &&
test -f "$WT/.git" && echo "worktree: $WT"
```

**Script:** add `-s M` to each `pb` command. The script then does not copy or delete a brief.

- Start a maximum of 2 builders at the same time.
- Each builder adds the `<NN-MM>-SUMMARY.md` of its PLAN to its PR. Builders never run GSD.
- If the task has a UI, run `/gsd-ui-review` after the build. Click through the screens yourself.

### Step M11: Daily line

Do Step S14 each day.

---

## Part 5: L playbook

Do all M steps. Make these changes:

| Step | Change for L |
|---|---|
| M2 | Write an ADR if the decision must last. Write a decision brief for each grey area. A design review with a teammate is **mandatory**. |
| M7 | Use `/gsd-new-milestone` instead of `/gsd-plan-phase <N>`. |
| M10, S3 | Use `claude-opus-5-5` (script: `-s L -t T3`). |
| M10, S8 | T3: do all review steps that you have (fresh `/code-review`, the AI council, Codex, DeepSeek). |
| M10, S11 | T3: a person reviews and approves. Agents edit T3 paths only when the brief lists them. |

- Agents never decide level C. Send each level-C decision to the team as a PR.
- In the pilot, take an L only to the end of the design review (Step M2).

---

## Part 6: Problems

| Problem | Do this |
|---|---|
| "The prompt is stalled" after `start-agent` | Look at the pane before you send the prompt again. |
| The builder is not `working` and has `unread: 1`, and its PR waits | Read the pane. Send a message (Step S6.3), or close the builder and start a new one. |
| The agent shows `errored` after a network problem | Send it a message to continue. |
| The agent stopped at a usage limit | Run `/login`, then press Esc or start the agent again. |
| `tuios attach` says no session has that name | Run `tuios ls`. Use a name from the list. |
| `tuios worktree rm` refuses | The worktree has uncommitted work. Look at it with `git -C "$WT" status`. Commit it, or use `--stash`. Use `--force` only to discard work that you do not need. |
| A test fails one time with no clear cause | Run it again one time. If it fails again, make a ticket. Never skip the test or make a gate weaker. |
| You need a file that is not in the brief | Stop. Update the brief, or write a decision brief. |
| A migration with the same number comes from `origin/v2` | Stop. Ask the owner of the app. |
| You need a new dependency | Stop. Ask B (Abdulhakeem). |
| You leave the computer | Run `tuios note set "next: …"`. Do not leave agents to run on a computer that sleeps. |

---

## Appendix A: S flow

```mermaid
flowchart TD
  P2[Part 2: start] --> S1[S1 Write brief<br/>lead]
  S1 --> S2[S2 Check brief<br/>fresh session]
  S2 -->|gaps| S1
  S2 -->|ready| S3[S3 Worktree + brief copy]
  S3 --> Q4{Proof runs<br/>backend tests?}
  Q4 -->|yes| S4[S4 .env + just bootstrap<br/>you only]
  Q4 -->|no| S5
  S4 --> S5[S5 Start builder]
  S5 --> S6[S6 Watch, answer questions]
  S6 --> S7[S7 Wait for CI]
  S7 -->|red| S6
  S7 -->|green| S8[S8 /code-review + council<br/>+ Codex/DeepSeek]
  S8 --> Q9{Exit-bar findings?}
  Q9 -->|yes, round <= 2| S9[S9 Builder fixes] --> S7
  Q9 -->|no, or round 2 done| S10[S10 Self-review. ready. ask for approval]
  S10 --> S11[S11 Merge, Jira Done]
  S11 --> S12[S12 Result in Jira]
  S12 --> S13[S13 Clean up]
  S13 --> S14[S14 Daily line]
```

## Appendix B: M flow

```mermaid
flowchart TD
  P2[Part 2: start<br/>+ GSD_WORKSTREAM] --> M1[M1 Research]
  M1 --> M2[M2 Design<br/>brainstorming]
  M2 --> DR{Design review?<br/>optional for M}
  DR --> M3[M3 Mockups + walkthrough]
  M3 --> M4[M4 UX review<br/>fresh session + user/PM]
  M4 -->|problems| M2
  M4 -->|ok| M5[M5 OpenSpec proposal<br/>validate --strict]
  M5 --> M6[M6 Spec review]
  M6 -->|findings| M5
  M6 -->|ok| M7[M7 GSD plan + /gsd-review]
  M7 --> M8[M8 Jira drafts, you create]
  M8 --> M9[M9 Briefs + plan PR]
  M9 --> M9R[Plan PR: CI, approval, merge]
  M9R --> M10{For each brief<br/>max 2 builders}
  M10 --> SB[S3 to S13<br/>no brief copy]
  SB --> M10
  M10 -->|all merged| M11[M11 Daily line]
```

## Appendix C: L flow

```mermaid
flowchart TD
  P2[Part 2: start<br/>+ GSD_WORKSTREAM] --> M1[M1 Research]
  M1 --> M2[M2 Design + ADR<br/>+ decision briefs]
  M2 --> DR[Design review<br/>mandatory]
  DR --> LC{Level-C decisions?}
  LC -->|yes| TEAM[Team decides by PR] --> M3
  LC -->|no| M3[M3 Mockups + walkthrough]
  M3 --> M4[M4 UX review]
  M4 --> M5[M5 OpenSpec proposal]
  M5 --> M6[M6 Spec review]
  M6 --> M7[M7 /gsd-new-milestone<br/>+ /gsd-review]
  M7 --> M8[M8 Jira drafts]
  M8 --> M9[M9 Briefs + plan PR merged]
  M9 --> M10{For each brief}
  M10 --> SB[S3 to S13, Opus<br/>T3: every review step<br/>person approves]
  SB --> M10
  M10 -->|all merged| M11[M11 Daily line]
  DR -.pilot: stop here.-> STOP((end of pilot scope))
```
