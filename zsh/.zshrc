plugins=(git zsh-syntax-highlighting zsh-autosuggestions)

alias git=/opt/homebrew/bin/git
alias ..='echo "cd .."; cd ..'
alias c="clear"
alias vim="nvim"
alias vi='nvim'
alias vin='nvim ~/.config/nvim/init.lua'
alias viz='nvim ~/.zshrc'
alias vid='nvim ~/.dotfiles'
alias ve='echo "source .venv/bin/activate"; source .venv/bin/activate'
alias de='echo "deactivate"; deactivate'
alias dev='zellij --layout $HOME/.config/zellij/layouts/server.kdl'
alias pomo='$HOME/scripts/pomo-mac.sh'
alias gi='lazygit'
alias got='go test ./...'
alias cr='cargo run -q'
alias ct='cargo test -q'
alias ls='eza -lh --git --group-directories-first --icons=auto'
alias ll='ls -a'
ignore() {
  local root
  root=$(jj root 2>/dev/null || git rev-parse --show-toplevel) || return
  printf '%s\n' "$@" >> "$root/.gitignore"
}


# git
alias gst='git status'
alias s='git status'
alias sw='git switch'
alias ga='git add'
alias gaa='git add -A'
alias gc='git commit'
alias gcm='git checkout main'
alias gd='git diff'
alias gdc='git diff --cached'
# [c]heck [o]ut
alias co='git checkout'
alias up='git push'
alias upf='git push --force'
alias pu='git pull'
alias pur='git pull --rebase'
alias fe='git fetch'
alias re='git rebase'
alias lr='git l -10'
alias cdr='cd "$(jj root 2>/dev/null || git rev-parse --show-toplevel)"' # cd to jj/git Root
alias hs='git rev-parse --short HEAD'

# jj
alias jn='jj new'
alias jc='jj commit'
alias js='jj status'
alias jf='jj git fetch'
alias jfnm="jj git fetch && jj new 'trunk()'"
jp() {
  local root
  root=$(jj root) || return
  if [[ -f "$root/.pre-commit-config.yaml" || -f "$root/.pre-commit-config.yml" ]]; then
    # Non-colocated safe: point git at jj's store and pass jj-tracked
    # files explicitly (the store is bare, so --all-files finds nothing).
    (
      cd "$root" || exit
      local -a files=("${(@f)$(jj file list)}")
      GIT_DIR=$(jj git root) GIT_WORK_TREE=$root prek run --files "${files[@]}"
    ) || return
  fi
  jj git push "$@"
}
alias jpp='jp -c @'
alias jd='jj diff'

# Misspelled once, never again
alias taks="task"
alias jsut="just"

# [f]ind and [r]eplace: fr oldword newword
fr() {
  if [[ $# -ne 2 ]]; then
    echo "usage: fr <old> <new>"
    return 1
  fi
  local -a sed_i=(-i)
  [[ $OSTYPE == darwin* ]] && sed_i=(-i '')
  # literal match: escape sed metachars (incl. "/") in pattern and replacement
  local old=$(printf '%s' "$1" | sed 's/[][\/.*^$]/\\&/g')
  local new=$(printf '%s' "$2" | sed 's/[\/&]/\\&/g')
  rg -lF0 -- "$1" | xargs -0 -r sed "${sed_i[@]}" "s/$old/$new/g"
}

# [f]ind and [r]eplace with rege[x]: frx 'old.*regex' 'new\1'
frx() {
  if [[ $# -ne 2 ]]; then
    echo "usage: frx <regex> <replacement>"
    return 1
  fi
  local -a sed_i=(-i)
  [[ $OSTYPE == darwin* ]] && sed_i=(-i '')
  # escape "/" so it does not terminate the sed expression
  rg -l0 -- "$1" | xargs -0 -r sed -E "${sed_i[@]}" "s/${1//\//\\/}/${2//\//\\/}/g"
}

function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
	rm -f -- "$tmp"
}

eval "$(starship init zsh)"
eval "$(zoxide init zsh)"
eval "$(fzf --zsh)"

chpwd() {
    if [ -f ".pre-commit-config.yaml" ] && [ -d ".git" ] && [ ! -f ".git/hooks/pre-commit" ]; then
        prek install
    fi
}

export GPG_TTY=$(tty)


export GOROOT=/usr/local/go
export GOPATH=$HOME/go
export PATH=$PATH:$GOROOT/bin
export PATH=$PATH:$GOPATH/bin
export EDITOR=nvim

export LESS_TERMCAP_mb=$(tput bold; tput setaf 1)
export LESS_TERMCAP_md=$(tput bold; tput setaf 1)
export LESS_TERMCAP_me=$(tput sgr0)
export LESS_TERMCAP_se=$(tput sgr0)
export LESS_TERMCAP_so=$(tput bold; tput setaf 3; tput setab 4)
export LESS_TERMCAP_ue=$(tput sgr0)
export LESS_TERMCAP_us=$(tput smul; tput bold; tput setaf 2)
export LESS_TERMCAP_mr=$(tput rev)
export LESS_TERMCAP_mh=$(tput dim)
export LESS_TERMCAP_ZN=$(tput ssubm)
export LESS_TERMCAP_ZV=$(tput rsubm)
export LESS_TERMCAP_ZO=$(tput ssupm)
export LESS_TERMCAP_ZW=$(tput rsupm)

. "$HOME/.local/bin/env"

_fix_cursor() { echo -ne '\e[2 q'; }
precmd_functions+=(_fix_cursor)
zle-line-init() { echo -ne '\e[2 q'; }
zle -N zle-line-init
fpath=(~/.zsh/completions $fpath)
autoload -U compinit && compinit -i
source <(COMPLETE=zsh jj)
bindkey -e
