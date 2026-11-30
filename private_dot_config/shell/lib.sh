# Shared shell helpers. Sourced by interactive bash and zsh, and by ~/.zshenv.
#
# Keep this file portable between bash and zsh: no arrays, no shell-specific
# expansions, no external commands at source time.

[ -n "${_SHELL_LIB_LOADED:-}" ] && return 0
_SHELL_LIB_LOADED=1

_have() {
  command -v "$1" >/dev/null 2>&1
}

# Print the first readable file from the arguments, otherwise return 1.
_first_file() {
  local _f
  for _f in "$@"; do
    if [ -r "$_f" ]; then
      printf '%s\n' "$_f"
      return 0
    fi
  done
  return 1
}

# Source the first readable file from the arguments, otherwise return 1.
_source_first() {
  local _f
  for _f in "$@"; do
    if [ -r "$_f" ]; then
      . "$_f"
      return 0
    fi
  done
  return 1
}

# Move existing directories to the front of PATH, adding them if absent. Moving
# matters on macOS, where /etc/zprofile's path_helper reorders PATH after
# ~/.zshenv has run.
_add_path() {
  local _d _rest
  for _d in "$@"; do
    [ -d "$_d" ] || continue
    _rest=":$PATH:"
    _rest="${_rest//:"$_d":/:}"
    _rest="${_rest#:}"
    _rest="${_rest%:}"
    PATH="$_d${_rest:+:$_rest}"
  done
  export PATH
}

_is_darwin() {
  [ "$(uname -s)" = Darwin ]
}
