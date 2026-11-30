# zsh line-editor integrations. Must be sourced last: syntax highlighting wraps
# the ZLE widgets installed by everything before it.

[[ -o interactive ]] && [[ -o zle ]] && [[ -t 0 ]] || return 0

## fzf
if [ -f "$HOME/.fzf.zsh" ]; then
  . "$HOME/.fzf.zsh"
elif _have fzf && fzf --zsh >/dev/null 2>&1; then
  eval "$(fzf --zsh)"
else
  _fzf_completion="$(_first_file \
    /usr/share/fzf/completion.zsh \
    /usr/share/doc/fzf/examples/completion.zsh \
    /opt/homebrew/opt/fzf/shell/completion.zsh \
    /usr/local/opt/fzf/shell/completion.zsh)"
  [ -n "$_fzf_completion" ] && . "$_fzf_completion"

  _fzf_keys="$(_first_file \
    /usr/share/fzf/key-bindings.zsh \
    /usr/share/doc/fzf/examples/key-bindings.zsh \
    /opt/homebrew/opt/fzf/shell/key-bindings.zsh \
    /usr/local/opt/fzf/shell/key-bindings.zsh)"
  [ -n "$_fzf_keys" ] && . "$_fzf_keys"

  unset _fzf_completion _fzf_keys
fi

## autosuggestions
_autosuggestions="$(_first_file \
  /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh \
  /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
  /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
  /usr/local/share/zsh-autosuggestions/zsh-autosuggestions.zsh)"
[ -n "$_autosuggestions" ] && . "$_autosuggestions"
unset _autosuggestions

## vi mode
[ -r "$HOME/.config/shell/zsh/vi.zsh" ] && . "$HOME/.config/shell/zsh/vi.zsh"

## syntax highlighting (keep last)
_syntax_highlighting="$(_first_file \
  /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  /usr/local/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh)"
[ -n "$_syntax_highlighting" ] && . "$_syntax_highlighting"
unset _syntax_highlighting
