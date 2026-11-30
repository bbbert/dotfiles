# Bash prompt. The visual design mirrors ~/.config/shell/zsh/prompt.zsh.
#
# The palette numbers come from colors.sh; this file only turns them into bash
# escape sequences.

prompt_git_nogitstatus() {
  local s=''
  local branchName=''

  git rev-parse --is-inside-work-tree &>/dev/null || return

  if [ "$(git rev-parse --is-inside-git-dir 2>/dev/null)" == 'false' ]; then
    git diff --quiet --ignore-submodules --cached || s+='+'
    git diff-files --quiet --ignore-submodules -- || s+='!'
    [ -n "$(git ls-files --others --exclude-standard)" ] && s+='?'
    git rev-parse --verify refs/stash &>/dev/null && s+='$'
  fi

  branchName="$(git symbolic-ref --quiet --short HEAD 2>/dev/null || \
    git rev-parse --short HEAD 2>/dev/null || echo '(unknown)')"

  [ -n "$s" ] && s=" [${s}]"

  printf '%s' "${1}${branchName}${blue}${s}"
}

prompt_git_gitstatus() {
  gitstatus_query || return
  [ "$VCS_STATUS_RESULT" == ok-sync ] || return

  local      clean=$(_theme_fg "$THEME_GIT_CLEAN")
  local  untracked=$(_theme_fg "$THEME_GIT_UNTRACKED")
  local   modified=$(_theme_fg "$THEME_GIT_MODIFIED")
  local conflicted=$(_theme_fg "$THEME_GIT_CONFLICTED")

  local p="${1}"

  local where
  if [ -n "$VCS_STATUS_LOCAL_BRANCH" ]; then
    where="$VCS_STATUS_LOCAL_BRANCH"
  elif [ -n "$VCS_STATUS_TAG" ]; then
    p+="#"
    where="$VCS_STATUS_TAG"
  else
    p+="@"
    where="${VCS_STATUS_COMMIT:0:8}"
  fi

  (( ${#where} > 32 )) && where="${where:0:12}…${where: -12}"
  p+="${where}"

  (( VCS_STATUS_COMMITS_BEHIND )) && p+=" ${clean}⇣${VCS_STATUS_COMMITS_BEHIND}"
  (( VCS_STATUS_COMMITS_AHEAD && !VCS_STATUS_COMMITS_BEHIND )) && p+=" "
  (( VCS_STATUS_COMMITS_AHEAD )) && p+="${clean}⇡${VCS_STATUS_COMMITS_AHEAD}"
  (( VCS_STATUS_PUSH_COMMITS_BEHIND )) && p+=" ${clean}⇠${VCS_STATUS_PUSH_COMMITS_BEHIND}"
  (( VCS_STATUS_PUSH_COMMITS_AHEAD && !VCS_STATUS_PUSH_COMMITS_BEHIND )) && p+=" "
  (( VCS_STATUS_PUSH_COMMITS_AHEAD )) && p+="${clean}⇢${VCS_STATUS_PUSH_COMMITS_AHEAD}"
  (( VCS_STATUS_STASHES )) && p+=" ${clean}*${VCS_STATUS_STASHES}"
  [ -n "$VCS_STATUS_ACTION" ] && p+=" ${conflicted}${VCS_STATUS_ACTION}"
  (( VCS_STATUS_NUM_CONFLICTED )) && p+=" ${conflicted}~${VCS_STATUS_NUM_CONFLICTED}"
  (( VCS_STATUS_NUM_STAGED )) && p+=" ${modified}+${VCS_STATUS_NUM_STAGED}"
  (( VCS_STATUS_NUM_UNSTAGED )) && p+=" ${modified}!${VCS_STATUS_NUM_UNSTAGED}"
  (( VCS_STATUS_NUM_UNTRACKED )) && p+=" ${untracked}?${VCS_STATUS_NUM_UNTRACKED}"

  printf '%s' "$p"
}

prompt_shlvl() {
  [ "${SHLVL:-1}" -gt 1 ] || return
  local level=$((SHLVL - 1))
  local msg=''
  local i
  if [ "$level" -le 5 ]; then
    for ((i = 0; i < level; i++)); do
      msg+='>'
    done
  else
    msg="nested $level"
  fi
  printf '%s' "${1}[${msg}]${2}"
}

prompt_git() {
  if [ "$(type -t gitstatus_query)" == "function" ]; then
    prompt_git_gitstatus "$1"
  else
    prompt_git_nogitstatus "$1"
  fi
}

prompt_venv() {
  [ -n "${VIRTUAL_ENV:-}" ] || return
  printf '%s' "${1}(${VIRTUAL_ENV##*/})"
}

# Initialise gitstatus if it is installed.
if [ -f "$HOME/.gitstatus/gitstatus.plugin.sh" ]; then
  . "$HOME/.gitstatus/gitstatus.plugin.sh"
  [ "$(type -t gitstatus_query)" == "function" ] && gitstatus_stop && gitstatus_start
fi

bold=$'\e[1m'
reset=$'\e(B\e[m'

_prompt_load_colors() {
  black=$(_theme_fg "$THEME_BLACK")
  blue=$(_theme_fg "$THEME_BLUE")
  cyan=$(_theme_fg "$THEME_CYAN")
  green=$(_theme_fg "$THEME_GREEN")
  orange=$(_theme_fg "$THEME_ORANGE")
  purple=$(_theme_fg "$THEME_PURPLE")
  red=$(_theme_fg "$THEME_RED")
  violet=$(_theme_fg "$THEME_VIOLET")
  white=$(_theme_fg "$THEME_WHITE")
  yellow=$(_theme_fg "$THEME_YELLOW")

  if [ "${USER:-$(id -un)}" == root ]; then
    userStyle="$red"
  else
    userStyle="$orange"
  fi

  if [ -n "${SSH_TTY:-}" ]; then
    hostStyle="${bold}${red}"
  else
    hostStyle="$yellow"
  fi
}
_prompt_load_colors

IS_FIRST_COMMAND=1

custom_prompt() {
  if type -t _theme_check >/dev/null 2>&1 && _theme_check; then
    _prompt_load_colors
  fi

  PS1="\[\033]0;\w\007\]"

  if [ "${IS_FIRST_COMMAND}" == "0" ]; then
    PS1+="\n"
  fi
  IS_FIRST_COMMAND=0

  PS1+="\[${bold}\]"
  PS1+="\$(prompt_shlvl \"${green}\" \" \")"
  PS1+="\[${userStyle}\]\u"
  PS1+="\[${white}\] at "
  PS1+="\[${hostStyle}\]\h"
  PS1+="\[${white}\] in "
  PS1+="\[${green}\]\w"
  PS1+="\$(prompt_git \" ${white}on ${violet}\")"
  PS1+="\$(prompt_venv \" ${cyan}\")"
  PS1+="\n"
  PS1+="\[${white}\]\$ \[${reset}\]"
  export PS1

  PS2="\[${yellow}\]→ \[${reset}\]"
  export PS2
}

PROMPT_COMMAND=custom_prompt
