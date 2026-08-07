use os
use path

use vars


# fetch gcp service-account credentials from secrets vault (bitwarden) and save
# to designated location for eha dev credentials
fn init-creds {
  var names = ["gcp-db-cred_dev.json" "gcp-db-cred_gdb.json"]

  # ensure base dir exists
  if (not (os:is-dir $vars:conf-dir)) {
    os:mkdir-all $vars:conf-dir
    echo (styled 'created' green) (styled $vars:conf-dir" folder" yellow)
  }

  # save credential files that don't already exist
  for name $names {
    var cred-file = (path:join $vars:conf-dir $name)
    if (not (os:exists $cred-file)) {
      rbw get $name > $cred-file 
      echo (styled 'created' green) (styled $name yellow)
    }
  }

  echo (styled "> done" green)
}

