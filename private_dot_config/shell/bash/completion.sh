# Bash completion. Keep this shell-specific: zsh uses compinit.

if ! shopt -oq posix; then
  _bash_completion="$(_first_file \
    /usr/share/bash-completion/bash_completion \
    /etc/bash_completion \
    /opt/homebrew/share/bash-completion/bash_completion \
    /usr/local/share/bash-completion/bash_completion \
    /opt/homebrew/etc/profile.d/bash_completion.sh \
    /usr/local/etc/profile.d/bash_completion.sh)"
  [ -n "$_bash_completion" ] && . "$_bash_completion"
  unset _bash_completion
fi
