# -------------------------------------------------
# FIXME: reconsider for exposure

# load-ini read ini formatted config data from a file
fn load-ini {|@path|
  if (not (os:exists $@path)) {
    echo (styled 'error: file not found "'$@path'"' red)
    exit 1
  }

  var data = [&]
  var lines = [(
    str:split "\n" (slurp < $@path) |
    each {|x| if (!=s $x '') { put $x }} |
    each {|line|
      if (not (str:has-prefix $line '#')) {
        var pair = [(str:split '=' $line | each {|x| put (str:trim-space $x)})]
        set data[$pair[0]] = $pair[1]
      }
    }
  )]

  put $data
}

