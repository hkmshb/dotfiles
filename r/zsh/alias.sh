alias reload!='source ~/.zshrc'

alias cat='bat'
alias cz='chezmoi'
alias h='herdr'
alias ls='lsd --icon=never --group-directories-first'
alias t='dstask'
alias vi='nvim'


## aliases
## -------------------------------------------------
alias d='docker'
alias dc='docker compose'
alias dc-b='docker compose build'
alias dc-r='docker compose run'
alias dc-ps='docker compose ps'

alias di='docker image'
alias dr='docker run'
alias dv='docker volume'


## git
## -------------------------------------------------
alias gb='git branch'
alias gs='git status -sb'

alias gc='git commit'
alias gco='git checkout'

alias gd='git diff'
alias gds='git diff --staged'

alias glo='git log --oneline --decorate'
alias glog='git log --oneline --decorate --graph'

alias gcdev='git checkout dev'
alias gcdev!='git checkout dev && git pull'

alias gcd='git checkout develop'
alias gcd!='git checkout develop && git pull'

alias gcm='git checkout main'
alias gcm!='git checkout main && git pull'

alias gcmaster='git checkout master'
alias gcmaster!='git checkout master && git pull'

alias gcs='git checkout staging'
alias gcs!='git checkout staging && git pull'

alias gb-prune='git remote prune origin'

## jj
## -------------------------------------------------
alias jj.d='jj desc'
alias jj.df='jj diff'

alias jj.e='jj edit'
alias jj-='jj edit @-'
alias jj+='jj edit @+'

alias jj.l='jj log -r "all()" -n 10'
alias jj.ll='jj log -r "all()"'
alias jj.lb='jj log -r "root()..@"'
alias jj.n='jj new'
alias jj.ig='jj file untrack'

alias jj.s='jj status'
alias jj.='jj status'
alias jj,='jj split'


