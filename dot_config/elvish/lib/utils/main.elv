use flag
use os
use re
use str


# get the host ip-address
# usage: host-ip
fn host-ip {
  var ip-pattern = '([0-9]{1,3}\.){3}[0-9]{1,3}'
  put (ifconfig | ^
    grep -E $ip-pattern | ^
    grep -v 127.0.0.1 | ^
    awk '{ print $2}' | ^
    cut -f2 -d: | ^
    head -n1)
}

#+----------------------------------------------------+
#| functions for multi-file processing
#+----------------------------------------------------+

# for-each $cb - calls $cb on each value input and returns list with
# original text and resulting text
fn for-each {|cb|
  each {|item|
    if (==s (kind-of $item) 'string') {
      var result = ($cb $item)
      put [$item $result]
    } else {
      var result = ($cb $item[1])
      put [$item[0] $result]
    }
  }
}

# mv-each $item - performs rename action with details in $item when
# a list `mv $item[0] $item[1]`; map `mv $item[src] $item[dst]`
fn mv-each {
  each {|item|
    if (==s (kind-of $item) 'list') {
      mv $item[0] $item[1]
    } elif (==s (kind-of $item) 'map') {
      mv $item[src] $item[dst]
    }
  }
}

fn replace-each {|@patterns|
  for-each {|item|
    var src = $item
    for p $@patterns {
      set src = (put (re:replace $p[0] $p[1] $src))
    }

    put $src
  }
}

#+----------------------------------------------------+
#| scaffold: create a new software project directory
#+----------------------------------------------------+

fn scaffold {|&lang='go' name|
  var target-langs = [&go=$true &ts=$true]
  if (not (has-key $target-langs $lang)) {
    var names = [(keys $target-langs)]
    echo (styled 'target lang not specified' yellow)
  }

  # ensure target folder/project doesn't already exist
  var proj-dir = (pwd)'/'$name
  if (os:exists $proj-dir) {
    echo (styled $proj-dir' already exist. operation aborted' yellow)
    return
  }
  
  # create project folder and necessary files
  echo (styled '... creating project scaffold' cyan)
  mkdir -p $proj-dir/{.tmp,docs}
  touch $proj-dir/{.gitignore,.editorconfig,.justfile,README.md}

  # set default contents for editorconfig & justfile
  echo (styled '... add content:.editorconfig' cyan)
  echo (str:join "\n" [
    "root = true\n"
    "[*]"
    "charset = utf-8"
    "indent_size = 2"
    "indent_style = space"
    "insert_final_newline = true"
    "trim_trailing_whitespace = true"
  ]) > $proj-dir/.editorconfig

  echo (styled '... add content: .justfile' cyan)
  echo (str:join "\n" [
    "default:"
    "  just -l\n"
    "init:"
    "  echo 'pending...'\n"
  ]) > $proj-dir/.justfile

  # init git
  echo (styled '... initializing git' cyan)
  jj git init $proj-dir

  # scaffold for target language
  if (==s $lang "go") {
    # set gitignore for go
    echo (styled '... set .gitignore for go' cyan)
    gibo dump go > $proj-dir/.gitignore
 
    # create go module
    echo (styled '... creating go module' cyan)
    go mod init -C $name 'hazeltek.net/p/'$name
  } elif (==s $lang "ts") {
    echo (styled '... set .gitignore for ts' cyan)
    gibo dump node > $proj-dir/.gitignore

    # create package 
    pnpm create vite $name
  }

  # done
  echo (styled 'scaffold created' cyan)
}

fn scaffold-cli {|@argz|
  try {
    var opts p-argz = (flag:parse $argz [
      [lang '' 'Target language']
    ])

    if (== (count $p-argz) 0) {
      echo (styled 'error: name required' red)
      echo (styled 'usage: scaffold [-lang] name' yellow)
      return
    }
    
    call $scaffold~ $p-argz $opts
  } catch e {
    if (str:contains (to-string $e[reason]) "flag: help requested") {
      echo (styled "usage: scaffold [-lang=(go|ts)] name" yellow)
    } else {
      fail $e
    }
  }
}
