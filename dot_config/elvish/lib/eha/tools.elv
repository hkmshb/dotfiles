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
