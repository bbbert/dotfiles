# fzf key bindings for bash. The preview option itself is shared in tools.sh.

if [ -f "$HOME/.fzf.bash" ]; then
  . "$HOME/.fzf.bash"
elif _have fzf && fzf --bash >/dev/null 2>&1; then
  eval "$(fzf --bash)"
else
  _fzf_completion="$(_first_file \
    /usr/share/bash-completion/completions/fzf \
    /usr/share/fzf/completion.bash \
    /opt/homebrew/opt/fzf/shell/completion.bash \
    /usr/local/opt/fzf/shell/completion.bash)"
  [ -n "$_fzf_completion" ] && . "$_fzf_completion"

  _fzf_keys="$(_first_file \
    /usr/share/doc/fzf/examples/key-bindings.bash \
    /usr/share/fzf/key-bindings.bash \
    /opt/homebrew/opt/fzf/shell/key-bindings.bash \
    /usr/local/opt/fzf/shell/key-bindings.bash)"
  [ -n "$_fzf_keys" ] && . "$_fzf_keys"

  unset _fzf_completion _fzf_keys
fi
