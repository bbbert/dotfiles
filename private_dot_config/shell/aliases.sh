# Portable aliases and small helpers shared by bash and zsh.
#
# Keep this file free of shell-specific syntax. OS-specific behaviour is selected
# at runtime so one managed file works on Linux and macOS.

# Let aliases expand after sudo.
alias sudo='sudo '

# cd shortcuts. Keep these static so bash and zsh cannot drift.
alias cd..='cd ..'
alias ..='cd ..'
alias ..2='cd ../../'
alias ..3='cd ../../../'
alias ..4='cd ../../../../'
alias ..5='cd ../../../../../'
alias ...='cd ../../'
alias ....='cd ../../../'
alias .....='cd ../../../../'
alias ......='cd ../../../../../'

# ls
alias ll='ls -lAF'
alias la='ls -A'
alias l='ls -CF'
alias lh='ls -lAFH'
alias llr='ls -lAR'

# vim
if _have nvim; then
  alias vim='nvim'
  alias svim='sudo -E nvim'
else
  alias svim='sudo -E vim'
fi

# tmuxp
_have tmuxp && alias t='tmuxp load -y'

# Package managers.
if _have apt && _have sudo; then
  alias apts='apt search'
  alias aptsh='apt show'
  alias apti='sudo apt install'
  alias aptiy='sudo apt install -y'
  alias aptr='sudo apt remove'
  alias apta='sudo apt autoremove'
  alias aptu='sudo apt update'
elif _have apt-get && _have apt-cache && _have sudo; then
  alias apts='apt-cache search'
  alias aptsh='apt-cache show'
  alias apti='sudo apt-get install'
  alias aptiy='sudo apt-get install -y'
  alias aptr='sudo apt-get remove'
  alias apta='sudo apt-get autoremove'
  alias aptu='sudo apt-get update'
fi

if _have brew; then
  alias brews='brew search'
  alias brewi='brew install'
  alias brewu='brew update && brew upgrade'
  alias brewc='brew cleanup'
fi

# macOS already has open(1); only add the xdg-open wrapper elsewhere.
if ! _is_darwin && _have xdg-open; then
  if _have nohup; then
    open() { nohup xdg-open "$@" >/dev/null 2>&1 & }
  else
    open() { xdg-open "$@" >/dev/null 2>&1 & }
  fi
fi

# Show a desktop notification when the previous command finishes, e.g.
#   sleep 10; alert
_alert_last_command() {
  if [ -n "${ZSH_VERSION:-}" ]; then
    fc -ln -1
    return
  fi
  local _h
  _h="$(HISTTIMEFORMAT='' builtin history 1 2>/dev/null)" || return 0
  _h="${_h#"${_h%%[![:space:]]*}"}"
  _h="${_h#*[0-9]  }"
  printf '%s\n' "$_h"
}

_alert_applescript_escape() {
  printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'
}

alert() {
  local _status=$?
  local _cmd _icon
  _cmd="$(_alert_last_command 2>/dev/null | sed -e 's/^[[:space:]]*//' -e 's/[;&|][[:space:]]*alert$//')"
  if [ "$_status" -eq 0 ]; then
    _icon=terminal
  else
    _icon=error
  fi

  if _have notify-send; then
    notify-send --urgency=low -i "$_icon" "$_cmd"
  elif _have osascript; then
    osascript -e "display notification \"$(_alert_applescript_escape "$_cmd")\" with title \"Command finished\" subtitle \"exit $_status\""
  fi
}

# Flush the DNS cache on Linux or macOS.
flush_dns() {
  if _is_darwin; then
    sudo dscacheutil -flushcache
    sudo killall -HUP mDNSResponder
  elif _have systemd-resolve; then
    sudo systemd-resolve --flush-caches
  elif _have systemctl && systemctl cat nscd >/dev/null 2>&1; then
    sudo systemctl restart nscd
  fi
}

# misc
alias histgrep='history | grep'
