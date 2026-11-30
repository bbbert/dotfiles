# zsh prompt. The visual design mirrors ~/.config/shell/bash/prompt.sh.
#
# The palette numbers come from colors.sh; this file only turns them into zsh
# prompt escapes.

prompt_git_nogitstatus() {
  local s='' branchName=''

  git rev-parse --is-inside-work-tree &>/dev/null || return

  if [[ "$(git rev-parse --is-inside-git-dir 2>/dev/null)" == false ]]; then
    git diff --quiet --ignore-submodules --cached || s+='+'
    git diff-files --quiet --ignore-submodules -- || s+='!'
    [[ -n "$(git ls-files --others --exclude-standard)" ]] && s+='?'
    git rev-parse --verify refs/stash &>/dev/null && s+='$'
  fi

  branchName="$(git symbolic-ref --quiet --short HEAD 2>/dev/null || \
    git rev-parse --short HEAD 2>/dev/null || echo '(unknown)')"

  [[ -n "$s" ]] && s=" [${s}]"

  print -r -- "${1}${branchName//\%/%%}${blue}${s}"
}

prompt_git_gitstatus() {
  gitstatus_query MY || return
  [[ "$VCS_STATUS_RESULT" == ok-sync ]] || return

  local      clean="%{$(_theme_fg "$THEME_GIT_CLEAN")%}"
  local  untracked="%{$(_theme_fg "$THEME_GIT_UNTRACKED")%}"
  local   modified="%{$(_theme_fg "$THEME_GIT_MODIFIED")%}"
  local conflicted="%{$(_theme_fg "$THEME_GIT_CONFLICTED")%}"

  local p="${1}"

  local where
  if [[ -n "$VCS_STATUS_LOCAL_BRANCH" ]]; then
    where="$VCS_STATUS_LOCAL_BRANCH"
  elif [[ -n "$VCS_STATUS_TAG" ]]; then
    p+='#'
    where="$VCS_STATUS_TAG"
  else
    p+='@'
    where="${VCS_STATUS_COMMIT[1,8]}"
  fi

  (( $#where > 32 )) && where="${where[1,12]}…${where[-12,-1]}"
  p+="${where//\%/%%}"

  (( VCS_STATUS_COMMITS_BEHIND )) && p+=" ${clean}⇣${VCS_STATUS_COMMITS_BEHIND}"
  (( VCS_STATUS_COMMITS_AHEAD && !VCS_STATUS_COMMITS_BEHIND )) && p+=" "
  (( VCS_STATUS_COMMITS_AHEAD )) && p+="${clean}⇡${VCS_STATUS_COMMITS_AHEAD}"
  (( VCS_STATUS_PUSH_COMMITS_BEHIND )) && p+=" ${clean}⇠${VCS_STATUS_PUSH_COMMITS_BEHIND}"
  (( VCS_STATUS_PUSH_COMMITS_AHEAD && !VCS_STATUS_PUSH_COMMITS_BEHIND )) && p+=" "
  (( VCS_STATUS_PUSH_COMMITS_AHEAD )) && p+="${clean}⇢${VCS_STATUS_PUSH_COMMITS_AHEAD}"
  (( VCS_STATUS_STASHES )) && p+=" ${clean}*${VCS_STATUS_STASHES}"
  [[ -n "$VCS_STATUS_ACTION" ]] && p+=" ${conflicted}${VCS_STATUS_ACTION}"
  (( VCS_STATUS_NUM_CONFLICTED )) && p+=" ${conflicted}~${VCS_STATUS_NUM_CONFLICTED}"
  (( VCS_STATUS_NUM_STAGED )) && p+=" ${modified}+${VCS_STATUS_NUM_STAGED}"
  (( VCS_STATUS_NUM_UNSTAGED )) && p+=" ${modified}!${VCS_STATUS_NUM_UNSTAGED}"
  (( VCS_STATUS_NUM_UNTRACKED )) && p+=" ${untracked}?${VCS_STATUS_NUM_UNTRACKED}"

  print -r -- "$p"
}

prompt_shlvl() {
  (( SHLVL > 1 )) || return
  local level=$(( SHLVL - 1 ))
  local msg
  if (( level <= 5 )); then
    msg="$(printf '>%.0s' {1..$level})"
  else
    msg="nested $level"
  fi
  print -rn -- "${1}[${msg}]${2}"
}

prompt_git() {
  if (( $+functions[gitstatus_query] )); then
    prompt_git_gitstatus "$1"
  else
    prompt_git_nogitstatus "$1"
  fi
}

prompt_venv() {
  [[ -n "$VIRTUAL_ENV" ]] || return
  print -rn -- "${1}(${VIRTUAL_ENV:t})"
}

# Initialise gitstatus when its zsh bindings are installed and a line editor is
# available, since gitstatus_start registers a zle file-descriptor handler.
if [[ -o interactive ]] && [[ -t 0 ]] && [ -f "$HOME/.gitstatus/gitstatus.plugin.zsh" ]; then
  . "$HOME/.gitstatus/gitstatus.plugin.zsh"
  if (( $+functions[gitstatus_query] )); then
    gitstatus_stop MY 2>/dev/null
    gitstatus_start MY
  fi
fi

bold='%B'
reset='%b%f'

_prompt_load_colors() {
  black="%{$(_theme_fg "$THEME_BLACK")%}"
  blue="%{$(_theme_fg "$THEME_BLUE")%}"
  cyan="%{$(_theme_fg "$THEME_CYAN")%}"
  green="%{$(_theme_fg "$THEME_GREEN")%}"
  orange="%{$(_theme_fg "$THEME_ORANGE")%}"
  purple="%{$(_theme_fg "$THEME_PURPLE")%}"
  red="%{$(_theme_fg "$THEME_RED")%}"
  violet="%{$(_theme_fg "$THEME_VIOLET")%}"
  white="%{$(_theme_fg "$THEME_WHITE")%}"
  yellow="%{$(_theme_fg "$THEME_YELLOW")%}"

  if [[ "$USER" == root ]]; then
    userStyle="$red"
  else
    userStyle="$orange"
  fi

  if [[ -n "$SSH_TTY" ]]; then
    hostStyle="${bold}${red}"
  else
    hostStyle="$yellow"
  fi
}
_prompt_load_colors

typeset -g _prompt_first=1

prompt_precmd() {
  if (( $+functions[_theme_check] )) && _theme_check; then
    _prompt_load_colors
  fi

  local nl=''
  if (( _prompt_first )); then
    _prompt_first=0
  else
    nl=$'\n'
  fi

  print -Pn '\e]0;%~\a'

  PROMPT="${nl}${bold}"
  PROMPT+="$(prompt_shlvl "${green}" ' ')"
  PROMPT+="${userStyle}%n"
  PROMPT+="${white} at "
  PROMPT+="${hostStyle}%m"
  PROMPT+="${white} in "
  PROMPT+="${green}%~"
  PROMPT+="$(prompt_git " ${white}on ${violet}")"
  PROMPT+="$(prompt_venv " ${cyan}")"
  PROMPT+=$'\n'
  PROMPT+="${white}%# ${reset}"

  PS2="${yellow}→ ${reset}"
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd prompt_precmd
