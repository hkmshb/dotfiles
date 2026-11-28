use flag
use path
use str

use vars
use utils/main
use utils/tools

# run cloud-sql-proxy to connect to a database on GCP
# uses rbw-get to extract credentials from bitwarden
fn cloud-sql {|&server='gdb' &port=54320|
  if (not (has-value ['dev' 'gdb'] $server)) {
    echo (styled 'error:' red) 'unknown server - '$server
    return
  }

  var v-key = 'gcp-db_'$server
  var v-val = (tools:rbw-get $v-key)

  var gcs = $v-val[host]
  var cred-name = 'gcp-db-cred_'$server'.json'
  var cred-path = (path:join $vars:keys-dir'/eha' $cred-name)

  cloud-sql-proxy $gcs ^
               -c $cred-path ^
               -a (main:host-ip) ^
               -p $port
}

fn cloud-sql-cli {|@argz|
  try {
    var opts p-argz = (flag:parse $argz [
      [server '' 'target server']
      [port (num 54320) 'target port']
    ])

    call $cloud-sql~ $p-argz $opts
  } catch e {
    if (str:contains (to-string $e[reason]) "flag: help requested") {
      echo (styled "usage: cloud-sql [-server=(dev|gdb)] [-port=54320]" yellow)
    } else {
      fail $e
    }
  }
}

#----------------------------------------------------------------------
# agentic factory

fn factory {|&repo='' &jira='' &branch=''|
  var lead = ~/ws/code/eha/$repo

  try {
    jj -R $lead git fetch --remote origin --branch v2
    tuios worktree new $branch --repo $lead --base v2@origin --detach

    var WT = (jj -R $lead workspace root --name $branch)
    if (not (path:is-regular &follow-symlink=$true $WT/.git)) {
      fail $WT'./git is not a file'
    }

    echo "worktree "$WT
    mkdir -p $WT/docs/briefs
    cp $lead/docs/briefs/$jira".md" $WT/docs/briefs/

    tuios start-agent claude -s pf-$branch --cwd $WT --name builder ^
      --grants read,write --model claude-opus-5-5 --permission-mode auto ^
      --prompt "Read AGENTS.md, then docs/briefs"$jira".md. Commit the brief first if it isn't committed yet. Do only that brief. Run its PROOF. Push the branch and open a Draft PR against v2." ^
      -- --settings $WT/.claude/settings.json
    
    tuios list-agents -s pf-$branch
  } catch e {
    echo 'factory failed: ' >&2
    show $e >&2
  }
}

fn factory-lead {|&repo=|
  var lead = ~/ws/code/eha/$repo
  tuios start-agent claude -s $repo --cwd $lead --name lead --grants read,write,fan --model claude-opus-5-5
}

fn factory-cli {|@argz|
  try {
    var opts p-argz = (flag:parse $argz [
      [repo '' 'repo name in ~/ws/code/eha']
      [jira '' 'jira ticket-id ref e.g.: PA-776.md']
      [branch '' 'branch name to create e.g: pa-776-fix-logo-altname']
    ])
    
    call $factory~ $p-argz $opts
  } catch e {
    if (str:contains (to-string $e[reason]) "flag: help requested") {
      echo (styled "usage: factory [-repo=pf] [-jira=PA-776] [-branch=pa-776-fix-log-altname]" yellow)
    } else {
      fail $e
    }
  }
}

fn factory-lead-cli {|@argz|
  try {
    var opts p-argz = (flag:parse $argz [
      [repo '' 'repo name in ~/ws/code/eha']
    ])

    call $factory-lead~ $p-argz $opts
  } catch e {
    if (str:contains (to-string $e[reason]) "flag:help requested") {
      echo (styled "usage: factory-lead [-repo=pf]" yellow)
    } else {
      fail $e
    }
  }
}
