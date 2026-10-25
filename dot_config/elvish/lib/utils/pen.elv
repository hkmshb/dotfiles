# utility to transform design tokens in .pen files to css

use file
use flag
use path
use str
use os


# reads file containing json data
fn -read-json-file {|filename|
  var f = (file:open $filename)
  var data = (echo (cat < $f) | from-json)
  file:close $f

  put $data
}

# reads pen.dev json file and extracts theme & variables
fn -extract-design-tokens {|json|
  var colors = []
  var numbers = []
  var themes = [&]

  # extract defined themes names (if any)
  if (and (has-key $json "themes") (has-key $json[themes] "mode")) {
    for theme-name $json[themes][mode] {
      set themes = (assoc $themes $theme-name [])
    }
  }

  # extract colors & numbers
  for name [(order [(keys $json[variables])])] {
    var var-item = $json[variables][$name]
    var val = $var-item[value]
    var val-kind = (kind-of $val)

    if (==s $var-item[type] "color") {
      if (==s $val-kind "string") {
        set colors = (conj $colors "--color-"$name": "$val";")
      } elif (==s $val-kind "list") {
        for val-item $val {
          var theme-name = $val-item[theme][mode]
          var theme-list = $themes[$theme-name]
          set theme-list = (conj $theme-list "--color-"$name": "$val-item[value]";")
          set themes[$theme-name] = $theme-list
        }
      }
    } elif (==s $var-item[type] "number") {
      set numbers = (conj $numbers "--"$name": "$val"px;")
    }
  }

  put [&themes=$themes &colors=$colors &numbers=$numbers]
}

# transform design tokens into tailwindcss @theme and @plugin blocks
# targetting daisyui
fn -format-tokens-for-daisy {|tokens|
  var themes = $tokens[themes]
  var colors = $tokens[colors]
  var numbers = $tokens[numbers]
  
  echo "@theme {\n  "(str:join "\n  " $colors)"\n  "(str:join "\n  " $numbers)"\n}"
  for name [(keys $themes)] {
    echo "@plugin 'daisyui/theme' {\n  name: '"$name"'\n  "(str:join "\n  " $themes[$name])"\n}"
  }
}

fn -usage {
  echo (styled 'usage: pen [-fmt=(daisy)] filename' yellow)
}

#
fn css {|&fmt='daisy' filename|
  var target-formats = [&daisy=$true]
  if (not (has-key $target-formats $fmt)) {
    var names = [(keys $target-formats)]
    echo (styled 'target fmt not specified' yellow)
  }
  
  # ensure filename exists
  if (not (os:exists $filename)) {
    echo (styled 'error: file not found - '$filename red)
    return
  }

  # load json, process and transform
  var json = (-read-json-file $filename)
  var tokens = (-extract-design-tokens $json)

  if (==s $fmt "daisy") {
    -format-tokens-for-daisy $tokens
  }
}

fn css-cli {|@argz|
  try {
    var opts p-argz = (flag:parse $argz [
      [fmt '' 'target css format']
    ])

    if (== (count $p-argz) 0) {
      echo (styled 'error: filename require' red)
      -usage
      return
    }

    call $css~ $p-argz $opts
  } catch e {
    if (str:contains (to-string $e[reason]) "flag: help requested") {
      -usae
    } else {
      fail $e
    }
  }
}

