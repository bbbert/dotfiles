# chpwd helpers for zsh. zsh fires its native chpwd hook on cd, pushd, and
# popd, so fragments register with _on_chpwd_register instead of wrapping cd.

[ -n "${_CHPWD_HELPERS:-}" ] && return 0
_CHPWD_HELPERS=1

_on_chpwd_register() {
  autoload -Uz add-zsh-hook
  add-zsh-hook chpwd "$1"
}

# Print the nearest ancestor of $PWD containing <filename>, otherwise return 1.
_chpwd_find_up() {
  local d="$PWD"
  while :; do
    if [ -f "$d/$1" ]; then
      print -r -- "$d/$1"
      return 0
    fi
    [ "$d" = / ] && break
    d=${d%/*}
    [ -z "$d" ] && d=/
  done
  return 1
}
