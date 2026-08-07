use path
use re


# source scripts and have defined functions exposed in rc.elv
var lib-dir = ~/.config/elvish/lib
for dir [alias envs utils/-rc eha/-rc] {
  eval (slurp < $lib-dir/$dir.elv)
}


## ghostty integration 
## -------------------

# set titlebar with these
fn update-title { printf "\e]2;%s\a" (path:base $pwd) }
set after-chdir = (conj $after-chdir {|_| update-title })
update-title

# load ghostty shell integration (cwd reporting for tab/split inheritance,
# prompt marks, cursor shape, sudo terminfo)
if (has-env GHOSTTY_RESOURCES_DIR) {
  eval (slurp < $E:GHOSTTY_RESOURCES_DIR/shell-integration/elvish/lib/ghostty-integration.elv)
}


## mise integration
## ----------------
set paths = [~/.local/share/mise/shims $@paths]

# tool initializations
eval (direnv hook elvish | slurp)
eval (zoxide init elvish | slurp)
eval (starship init elvish)


# load local modules
# use git

# load completion modules from zzamboni/elvish-completions
use github.com/zzamboni/elvish-completions/builtins
use github.com/zzamboni/elvish-completions/cd
use github.com/zzamboni/elvish-completions/git
use github.com/zzamboni/elvish-completions/ssh

