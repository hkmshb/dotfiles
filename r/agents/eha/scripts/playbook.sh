#!/usr/bin/env bash
# playbook.sh: run the shell steps of the agent-factory playbook
# (docs/factory/PLAYBOOK.md in planfeld). Works for any git + GitHub + tuios project.
# Run it as a person, from a terminal outside tuios. It works from any folder:
# -C names the lead checkout; project settings come from <lead>/.factory.conf.
# Works with macOS bash 3.2.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: playbook.sh [options] <command> [arg]

Commands (PLAYBOOK step in brackets):
  start              Check the lead checkout is on the base branch and clean; pull it [Part 2]
  launch             worktree, then bootstrap (with --bootstrap), then builder [S3-S5]
  worktree           Make the worktree; for S, copy the brief into it       [S3]
  bootstrap          Copy ENV_FILE into the worktree; run BOOTSTRAP there   [S4]
  builder            Start the builder agent in the worktree                [S5]
  status             Show the builder state and its PR                      [S6]
  send <text>        Send a message to the builder                          [S6.3]
  checks             Wait for the PR checks                                 [S7]
  cleanup            After the merge: worktree, brief copy, local branch, pull [S13]
  stack              List the COMPOSE_PROJECT containers; offer STACK_STOP  [S13.5]
  attach [session]   Attach to a tuios session (default: the builder session
                     with --branch, else the lead session)                 [Part 2]
  config             Print the settings in use

Options:
  -C, --repo DIR       Lead checkout (default: .)
  -c, --config FILE    Settings file (default: <lead>/.factory.conf, if it exists)
  -b, --branch NAME    Branch <key>-<n>-<slug>, for example pa-123-fix-name
  -s, --size S|M|L     Task size (default: S)
  -t, --tier T1|T2|T3  Merge tier; T1 uses MODEL_LIGHT, T2 and T3 MODEL_STRONG (default: T2)
  -m, --model ID       Builder model; overrides --tier
      --base BRANCH    Base branch; overrides BASE
      --brief ID       Brief id (default: from the branch, pa-123-x gives PA-123)
      --session NAME   Builder session (default: <lead folder>-<branch>)
      --lead NAME      Lead tuios session; overrides LEAD_SESSION
      --bootstrap      launch: run bootstrap too
  -n, --dry-run        Print the commands that change state; do not run them
  -h, --help           Show this help

Settings file: KEY=value lines; '#' starts a comment. Keys and defaults:
  BASE=<origin/HEAD, else main>   BRIEFS_DIR=docs/briefs   LEAD_SESSION=<lead folder>
  ENV_FILE=.env   BOOTSTRAP=   (shell command run in the worktree; empty: none)
  COMPOSE_PROJECT=   (empty: stack does nothing)   STACK_SERVICES=   (regex)
  STACK_STOP=   (shell command run in the lead checkout)
  MODEL_LIGHT=claude-sonnet-5-5   MODEL_STRONG=claude-opus-5-5
  AGENT_SETTINGS=.claude/settings.json   (deny file the builder loads)
  BRIEF_TEMPLATE=docs/templates/BRIEF.md   (read by the fw-* skills)
BOOTSTRAP and STACK_STOP run as shell commands: read the file before you use it.

Example:
  playbook.sh -C ../planfeld -b pa-123-escape-name -t T2 launch
EOF
}

# ---- helpers ---------------------------------------------------------------

die() { echo "error: $*" >&2; exit 1; }
say() { echo "==> $*"; }

# Print a command; run it unless --dry-run.
run() {
  echo "+ $*"
  [ "$DRY" = 1 ] || "$@"
}

# Print a shell command line; run it in a folder unless --dry-run.
run_sh_in() {
  echo "+ (cd $1 && $2)"
  [ "$DRY" = 1 ] || (cd "$1" && sh -c "$2")
}

# gh finds the repository from the current folder.
gh_lead() { (cd "$LEAD" && gh "$@"); }

need_branch() { [ -n "$BRANCH" ] || die "this command needs --branch"; }

# Steps that start agents or touch env files are for a person only.
need_outside() {
  [ -z "${TUIOS_PANE_ID:-}" ] || die "run this from a terminal outside tuios"
  [ -z "${CLAUDECODE:-}" ] || die "a person runs this command, not an agent"
}

# Read KEY=value lines. Only known keys; the file is never sourced.
load_config() {
  local line key val
  while IFS= read -r line || [ -n "$line" ]; do
    line=${line%%#*}
    case $line in *=*) ;; *) continue ;; esac
    key=$(printf '%s' "${line%%=*}" | tr -d '[:space:]')
    val=$(printf '%s' "${line#*=}" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' -e "s/^[\"']//" -e "s/[\"']\$//")
    case $key in
      BASE | BRIEFS_DIR | LEAD_SESSION | ENV_FILE | BOOTSTRAP | COMPOSE_PROJECT | \
        STACK_SERVICES | STACK_STOP | MODEL_LIGHT | MODEL_STRONG | AGENT_SETTINGS | BRIEF_TEMPLATE)
        printf -v "$key" '%s' "$val" ;;
      *) die "$1: unknown key $key" ;;
    esac
  done <"$1"
}

# The worktree path of the branch, found by its branch, not its folder name.
# Exactly one path, or stop.
find_wt() {
  WT=$(git -C "$LEAD" worktree list --porcelain |
    awk -v ref="branch refs/heads/$BRANCH" '/^worktree /{p=substr($0,10)} $0==ref{print p}')
  if [ -z "$WT" ] && [ "$DRY" = 1 ]; then WT="<worktree>"; return; fi
  [ -n "$WT" ] || die "no worktree for $BRANCH"
  [ "$(printf '%s\n' "$WT" | wc -l | tr -d ' ')" = 1 ] || die "more than one worktree matches $BRANCH"
  [ -f "$WT/.git" ] || die "$WT is not a linked worktree"
}

pr_number() { gh_lead pr list --head "$BRANCH" --state all --json number -q '.[0].number'; }

# ---- commands --------------------------------------------------------------

cmd_start() {
  local head dirty
  head=$(git -C "$LEAD" symbolic-ref --short HEAD 2>/dev/null || echo detached)
  [ "$head" = "$BASE" ] || die "the lead checkout is on $head, not $BASE"
  # Untracked S briefs are allowed: they wait for their builder.
  dirty=$(git -C "$LEAD" status --porcelain | grep -v "^?? $BRIEFS_DIR/" || true)
  [ -z "$dirty" ] || die "the lead checkout has changes:
$dirty"
  run git -C "$LEAD" pull --ff-only origin "$BASE"
}

cmd_worktree() {
  need_branch
  # S: the brief waits, uncommitted, in the lead checkout. M and L: it is on origin/BASE.
  if [ "$SIZE" = S ]; then
    [ -f "$LEAD/$BRIEF_FILE" ] || die "$BRIEF_FILE is not in the lead checkout"
  fi
  run git -C "$LEAD" fetch origin "$BASE"
  run tuios worktree new "$BRANCH" --repo "$LEAD" --base "origin/$BASE" --detach
  find_wt
  say "worktree: $WT"
  if [ "$SIZE" = S ]; then
    run mkdir -p "$WT/$BRIEFS_DIR"
    run cp "$LEAD/$BRIEF_FILE" "$WT/$BRIEFS_DIR/"
  fi
}

cmd_bootstrap() {
  need_outside
  need_branch
  find_wt
  if [ -n "$ENV_FILE" ]; then
    [ -f "$LEAD/$ENV_FILE" ] || die "the lead checkout has no $ENV_FILE"
    run cp "$LEAD/$ENV_FILE" "$WT/$ENV_FILE"
  fi
  if [ -n "$BOOTSTRAP" ]; then run_sh_in "$WT" "$BOOTSTRAP"; else say "BOOTSTRAP is not set"; fi
}

cmd_builder() {
  need_outside
  need_branch
  find_wt
  local prompt="Read AGENTS.md, then $BRIEF_FILE. Commit the brief first if it isn't committed yet. Do only that brief. Run its PROOF. Push the branch and open a Draft PR against $BASE."
  local deny=()
  # Without a deny file the builder runs with no repo guards: say so.
  if [ -f "$WT/$AGENT_SETTINGS" ] || [ "$DRY" = 1 ]; then
    deny=(-- --settings "$WT/$AGENT_SETTINGS")
  else
    say "warning: no $AGENT_SETTINGS in the worktree; the builder has no deny rules"
  fi
  run tuios start-agent claude -s "$SESSION" --cwd "$WT" --name builder \
    --grants read,write --model "$MODEL" --permission-mode auto \
    --prompt "$prompt" ${deny[@]+"${deny[@]}"} ||
    say "start-agent failed. If it says 'The prompt is stalled', look at the pane before you try again."
  run tuios list-agents -s "$SESSION"
}

cmd_launch() {
  need_outside
  cmd_worktree
  [ "$BOOT" = 0 ] || cmd_bootstrap
  cmd_builder
}

cmd_status() {
  need_branch
  tuios list-agents -s "$SESSION" || true
  gh_lead pr list --head "$BRANCH" --state all
}

cmd_send() {
  need_branch
  [ -n "$ARG" ] || die "send needs the message text"
  run tuios queue -s "$SESSION" -w builder "$ARG"
}

cmd_checks() {
  need_branch
  local pr
  pr=$(pr_number)
  [ -n "$pr" ] || die "no PR for $BRANCH"
  gh_lead pr checks "$pr" --watch --interval 120
}

cmd_cleanup() {
  need_branch
  local state head tip

  # Only after the merge: the builder pane stays open until then.
  state=$(gh_lead pr view "$BRANCH" --json state -q .state 2>/dev/null || echo NONE)
  [ "$state" = MERGED ] || die "the PR for $BRANCH is $state, not MERGED"

  # 1. Worktree and session. Refused if the worktree has uncommitted work.
  run tuios worktree rm "$SESSION"

  # 2. S only: delete the brief copy if it is the same as the merged brief.
  run git -C "$LEAD" fetch origin "$BASE"
  if [ "$SIZE" = S ] && [ -f "$LEAD/$BRIEF_FILE" ]; then
    if git -C "$LEAD" show "origin/$BASE:$BRIEF_FILE" 2>/dev/null | cmp -s - "$LEAD/$BRIEF_FILE"; then
      run rm "$LEAD/$BRIEF_FILE"
    else
      say "kept $BRIEF_FILE: it is not the same as the merged brief. Compare them."
    fi
  fi

  # 3. Local branch: delete it only if its tip is the PR head, so no local commit is lost.
  if git -C "$LEAD" show-ref --verify --quiet "refs/heads/$BRANCH"; then
    head=$(gh_lead pr view "$BRANCH" --json headRefOid -q .headRefOid)
    tip=$(git -C "$LEAD" rev-parse "refs/heads/$BRANCH")
    if [ "$tip" = "$head" ]; then
      run git -C "$LEAD" branch -D "$BRANCH"
    else
      say "kept branch $BRANCH: it has commits that are not in the PR"
    fi
  fi

  # 4. Latest base branch, then the containers.
  cmd_start
  cmd_stack
}

cmd_stack() {
  local list others answer
  [ -n "$COMPOSE_PROJECT" ] || { say "COMPOSE_PROJECT is not set: no containers to check"; return; }
  list=$(docker ps -a --filter "label=com.docker.compose.project=$COMPOSE_PROJECT" --format '{{.Names}}') ||
    die "docker ps failed; ask before you start or stop containers"
  if [ -z "$list" ]; then say "no $COMPOSE_PROJECT containers"; return; fi
  echo "$list"
  [ -n "$STACK_STOP" ] || { say "STACK_STOP is not set: containers kept"; return; }
  # Offer STACK_STOP only when every container is a test service.
  others=$(printf '%s\n' "$list" | grep -Ev "${STACK_SERVICES:-^$}" || true)
  if [ -n "$others" ]; then say "other $COMPOSE_PROJECT containers run: leave them"; return; fi
  [ -t 0 ] || { say "no terminal: not asking about $STACK_STOP"; return; }
  printf 'Only test services run. Does no other session use them? Run %s? [y/N] ' "$STACK_STOP"
  read -r answer
  if [ "$answer" = y ]; then run_sh_in "$LEAD" "$STACK_STOP"; else say "containers kept"; fi
}

cmd_attach() {
  local s=${ARG:-}
  [ -n "$s" ] || { [ -n "$BRANCH" ] && s=$SESSION || s=$LEAD_SESSION; }
  tuios attach "$s"
}

cmd_config() {
  local k
  echo "LEAD=$LEAD"
  echo "CONFIG=${CONFIG:-none}"
  for k in BASE BRIEFS_DIR LEAD_SESSION ENV_FILE BOOTSTRAP COMPOSE_PROJECT STACK_SERVICES \
    STACK_STOP MODEL_LIGHT MODEL_STRONG AGENT_SETTINGS BRIEF_TEMPLATE; do
    eval "echo \"$k=\${$k}\""
  done
  [ -z "$BRANCH" ] || printf 'BRANCH=%s\nBRIEF_FILE=%s\nSESSION=%s\nMODEL=%s\n' \
    "$BRANCH" "$BRIEF_FILE" "$SESSION" "$MODEL"
}

# ---- arguments -------------------------------------------------------------

REPO=. CONFIG='' BRANCH='' SIZE=S TIER=T2 BRIEF='' SESSION='' BOOT=0 DRY=0 CMD='' ARG=''
OPT_MODEL='' OPT_BASE='' OPT_LEAD=''
while [ $# -gt 0 ]; do
  case $1 in
    -C | --repo) REPO=${2:?--repo needs a folder}; shift 2 ;;
    -c | --config) CONFIG=${2:?--config needs a file}; shift 2 ;;
    -b | --branch) BRANCH=${2:?--branch needs a name}; shift 2 ;;
    -s | --size) SIZE=${2:?--size needs S, M or L}; shift 2 ;;
    -t | --tier) TIER=${2:?--tier needs T1, T2 or T3}; shift 2 ;;
    -m | --model) OPT_MODEL=${2:?--model needs an id}; shift 2 ;;
    --base) OPT_BASE=${2:?--base needs a branch}; shift 2 ;;
    --brief) BRIEF=${2:?--brief needs an id}; shift 2 ;;
    --session) SESSION=${2:?--session needs a name}; shift 2 ;;
    --lead) OPT_LEAD=${2:?--lead needs a name}; shift 2 ;;
    --bootstrap) BOOT=1; shift ;;
    -n | --dry-run) DRY=1; shift ;;
    -h | --help) usage; exit 0 ;;
    -*) die "unknown option $1 (see --help)" ;;
    *) if [ -z "$CMD" ]; then CMD=$1; else ARG="${ARG:+$ARG }$1"; fi; shift ;;
  esac
done
[ -n "$CMD" ] || { usage; exit 1; }

case $SIZE in S | M | L) ;; *) die "--size must be S, M or L" ;; esac
case $TIER in T1 | T2 | T3) ;; *) die "--tier must be T1, T2 or T3" ;; esac
if [ -n "$BRANCH" ]; then
  printf '%s' "$BRANCH" | grep -Eq '^[a-z][a-z0-9]*-[0-9]+-[a-z0-9-]+$' ||
    die "--branch must look like <key>-<n>-<slug>, for example pa-123-fix-name"
fi

# The lead checkout: the main worktree, where .git is a folder.
LEAD=$(git -C "$REPO" rev-parse --show-toplevel 2>/dev/null) || die "$REPO is not in a git checkout"
[ -d "$LEAD/.git" ] || die "$LEAD is a linked worktree; give the lead checkout"

# Defaults, then the settings file, then the options.
BASE=$(git -C "$LEAD" symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's|^origin/||' || true)
BASE=${BASE:-main}
BRIEFS_DIR=docs/briefs LEAD_SESSION=$(basename "$LEAD") ENV_FILE=.env BOOTSTRAP=''
COMPOSE_PROJECT='' STACK_SERVICES='' STACK_STOP='' AGENT_SETTINGS=.claude/settings.json
BRIEF_TEMPLATE=docs/templates/BRIEF.md
MODEL_LIGHT=claude-sonnet-5-5 MODEL_STRONG=claude-opus-5-5
if [ -z "$CONFIG" ] && [ -f "$LEAD/.factory.conf" ]; then CONFIG="$LEAD/.factory.conf"; fi
if [ -n "$CONFIG" ]; then
  [ -f "$CONFIG" ] || die "no settings file $CONFIG"
  load_config "$CONFIG"
fi
[ -z "$OPT_BASE" ] || BASE=$OPT_BASE
[ -z "$OPT_LEAD" ] || LEAD_SESSION=$OPT_LEAD

# tuios names a worktree session <lead folder>-<branch at creation>.
[ -n "$SESSION" ] || SESSION="$(basename "$LEAD")-$BRANCH"
[ -n "$BRIEF" ] || BRIEF=$(printf '%s' "$BRANCH" | cut -d- -f1,2 | tr '[:lower:]' '[:upper:]')
BRIEF_FILE="$BRIEFS_DIR/$BRIEF.md"
if [ -n "$OPT_MODEL" ]; then MODEL=$OPT_MODEL
elif [ "$TIER" = T1 ]; then MODEL=$MODEL_LIGHT
else MODEL=$MODEL_STRONG; fi

case $CMD in
  start | launch | worktree | bootstrap | builder | status | send | checks | cleanup | stack | attach | config)
    "cmd_$CMD" ;;
  *) die "unknown command $CMD (see --help)" ;;
esac
