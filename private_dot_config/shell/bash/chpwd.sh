# chpwd hook plumbing for bash, shared by the toolchain fragments.
#
# One cd/pushd/popd dispatcher lets multiple fragments react to directory changes
# without clobbering each other's cd. Sourcing this file repeatedly is safe.

[ -n "${_CHPWD_INSTALLED:-}" ] && return 0
_CHPWD_INSTALLED=1

_CHPWD_HOOKS=()

_chpwd_run() {
  local _h
  for _h in "${_CHPWD_HOOKS[@]}"; do
    "$_h"
  done
}

_chpwd_register() {
  local _h
  for _h in "${_CHPWD_HOOKS[@]}"; do
    [ "$_h" = "$1" ] && return 0
  done
  _CHPWD_HOOKS+=("$1")
}

# Per-shell adapter used by the toolchain fragments.
_on_chpwd_register() {
  _chpwd_register "$1"
}

# Print the nearest ancestor of $PWD containing <filename>, otherwise return 1.
_chpwd_find_up() {
  local d="$PWD"
  while :; do
    if [ -f "$d/$1" ]; then
      printf '%s' "$d/$1"
      return 0
    fi
    [ "$d" = / ] && break
    d=${d%/*}
    [ -z "$d" ] && d=/
  done
  return 1
}

cd()    { builtin cd    "$@" || return $?; _chpwd_run; return 0; }
pushd() { builtin pushd "$@" || return $?; _chpwd_run; return 0; }
popd()  { builtin popd  "$@" || return $?; _chpwd_run; return 0; }
