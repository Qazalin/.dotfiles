shopt -s expand_aliases

g() { git add . && git status -v && git diff --stat=,,10 upstream/master...HEAD; }
alias b="git branch"
alias gg="git add . && git status -v | riff"

v() {
  local tmp rc
  tmp=$(mktemp) || return
  cp "$(git rev-parse --git-path index)" "$tmp" || { rm -f "$tmp"; return 1; }
  GIT_INDEX_FILE="$tmp" git add . &&
    GIT_INDEX_FILE="$tmp" git status -v &&
    git diff --stat=,,10 upstream/master...HEAD
  rc=$?
  rm -f "$tmp"
  return "$rc"
}

vv() {
  local tmp rc
  tmp=$(mktemp) || return
  cp "$(git rev-parse --git-path index)" "$tmp" || { rm -f "$tmp"; return 1; }
  GIT_INDEX_FILE="$tmp" git add . &&
    GIT_INDEX_FILE="$tmp" git status -v | riff
  rc=$?
  rm -f "$tmp"
  return "$rc"
}
alias gm="git checkout master"
alias ghr="git fetch upstream master && git reset --hard upstream/master"
alias sghr="git read-tree --reset -u upstream/master"
alias gmr="git fetch upstream master && git merge upstream/master --no-edit"
alias gmc="git merge --continue"
alias grc="git rebase --continue"
alias gr="git rebase -i HEAD~2"
alias gs="git status"
alias gca="git commit --amend"
alias gcae="git commit --amend --no-edit"
alias bd="git branch | rg -v 'master' | xargs git branch -D"
alias up="git pull upstream master --rebase"
alias d="git diff upstream/master..HEAD | riff"
alias dt="riff /tmp/k0 /tmp/k1"
alias prune="git remote prune origin && git remote prune o"
gd() {
  repo="$(git remote get-url upstream | sed -E 's#^(git@github.com:|https://github.com/)##; s#\.git$##')"
  url="https://github.com/$repo/compare/master...qazalin:$(git branch --show-current)"
  if [ "$(uname)" = "Darwin" ]; then open "$url"; else echo "$url"; fi
}

PATH="/opt/homebrew/sbin:/opt/homebrew/opt/python@3.14/libexec/bin:$HOME/bin:/usr/local/bin:/opt/homebrew/bin:/usr/local/sbin:$HOME/.cargo/bin:/sbin:/opt/homebrew/opt/llvm@21/bin:/usr/lib/llvm/bin/:$HOME/.fzf/bin:$HOME/code/kernel/bin:/opt/homebrew/opt/gnu-sed/libexec/gnubin:$HOME/.local/bin:$HOME/.opencode/bin:$PATH"

export BASH_SILENCE_DEPRECATION_WARNING=1

[[ $- != *i* ]] && return

PS1='$(if [[ $? == 0 ]]; then echo "\w"; else echo "\[\e[31m\]\w\[\e[0m\]"; fi)$(git branch 2>/dev/null | grep \* | sed "s/* / (/" | sed "s/$/) /")> '

export TERM=tmux-256color
export COLORTERM=truecolor
stty -ixon
bind -x '"\C-s": "~/tmux-sessionizer.sh"'
bind -x '"\C-f": "~/tmux-sessionfinder.sh"'
HISTSIZE=10000
unset HISTFILESIZE
HISTTIMEFORMAT='%F %T '
shopt -s histappend
PROMPT_COMMAND='history -a; history -n; '"$PROMPT_COMMAND"

cpc() {
  tail -n 1 -- "$HISTFILE" | awk '{ printf "%s", $0 }' | pbcopy
}

fzf_search_history() {
  local found
  found=$(cat "$HISTFILE" | awk '/^#[0-9]+$/ {next} {sub(/^[[:space:]]*[0-9]+[[:space:]]*/,""); gsub(/^[[:space:]]+|[[:space:]]+$/,""); gsub(/[[:space:]]+/," "); lines[++n]=$0} END {for(i=n;i>=1;i--) if(!seen[lines[i]]++) print lines[i]}' | fzf -e +s --height 20%)
  if [[ -n $found ]]; then
    READLINE_LINE=$found
    READLINE_POINT=0x7fffffff
  fi
}
bind -x '"\C-r": fzf_search_history'
bind -m vi-command -x '"\C-r": fzf_search_history'
bind -m vi-insert -x '"\C-r": fzf_search_history'
