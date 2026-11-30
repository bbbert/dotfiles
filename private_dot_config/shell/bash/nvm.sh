# nvm fragment for bash. Sourced from ~/.bashrc when nvm is present and
# DISABLE_NVM_HOOK is unset.
#
# nvm.sh is not sourced at startup. It is loaded with --no-use, which disables
# nvm's own auto-use hook; version selection is handled here instead. When it
# loads depends on NVM_HOOK_MODE (set in ~/.shellrc.local):
#
#   command (default)  The first node-family command (node, npm, npx, nvm, ...)
#                      loads nvm. Those commands are wrapped in shell functions.
#   nvmrc              Entering a directory with an ancestor .nvmrc loads nvm.
#                      Only `nvm` is wrapped, leaving npm/npx/yarn/pnpm free for
#                      other wrappers such as safe-chain. Outside .nvmrc
#                      projects, node resolves from PATH until nvm is loaded.
#
# Once loaded, the nearest ancestor .nvmrc is applied, falling back to nvm's
# default version when there is none.

export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"

# Prefer the user install, fall back to the system package.
_NVM_SH="${_NVM_SH:-}"
if [ -z "$_NVM_SH" ]; then
  for _c in "$NVM_DIR/nvm.sh" /usr/share/nvm/nvm.sh; do
    [ -s "$_c" ] && { _NVM_SH="$_c"; break; }
  done
fi
_NVM_COMPLETION="${_NVM_COMPLETION:-}"
if [ -z "$_NVM_COMPLETION" ]; then
  for _c in "$NVM_DIR/bash_completion" /usr/share/nvm/bash_completion; do
    [ -s "$_c" ] && { _NVM_COMPLETION="$_c"; break; }
  done
fi
unset _c

# Records the target only, and is deliberately free of nvm calls.
_nvm_update_want() {
  [ -n "${_NVM_APPLYING:-}" ] && return 0
  _NVM_WANT="$(_chpwd_find_up .nvmrc)" || _NVM_WANT=
}

_nvm_apply() {
  local v=''
  [ -n "$_NVM_WANT" ] && { IFS= read -r v < "$_NVM_WANT" || v=''; }
  local ok=''
  [ -n "$v" ] && nvm use --silent "$v" >/dev/null 2>&1 && ok=1
  if [ -z "$ok" ]; then
    local def
    def="$(nvm version default 2>/dev/null)"
    [ -n "$def" ] && [ "$def" != "N/A" ] && nvm use --silent "$def" >/dev/null 2>&1 && ok=1
  fi
  [ -n "$ok" ] && _NVM_ACTIVE="$_NVM_WANT"
  return 0
}

# nvm.sh shells out to `cd` and node, so guard against re-entering through the
# chpwd hook or the command wrappers until _NVM_ACTIVE is updated.
_nvm_ensure() {
  [ -n "${_NVM_APPLYING:-}" ] && return 0
  _NVM_APPLYING=1
  local fresh=0
  if [ -z "${_NVM_LOADED:-}" ]; then
    [ -s "$_NVM_SH" ] && . "$_NVM_SH" --no-use
    [ -s "$_NVM_COMPLETION" ] && . "$_NVM_COMPLETION"
    _NVM_LOADED=1
    fresh=1
  fi
  # --no-use leaves no version active, so apply on the first load even when the
  # wanted version is the default (empty _NVM_WANT).
  if [ "$fresh" = 1 ] || [ "${_NVM_WANT:-}" != "${_NVM_ACTIVE:-}" ]; then
    _nvm_apply
  fi
  unset _NVM_APPLYING
  return 0
}

_nvm_on_cd_nvmrc() {
  [ -n "${_NVM_APPLYING:-}" ] && return 0
  _nvm_update_want
  { [ -n "$_NVM_WANT" ] || [ -n "${_NVM_LOADED:-}" ]; } && _nvm_ensure
  return 0
}

nvm() { _nvm_ensure; nvm "$@"; }

case "${NVM_HOOK_MODE:-command}" in
  command)
    node()     { _nvm_ensure; command node     "$@"; }
    npm()      { _nvm_ensure; command npm      "$@"; }
    npx()      { _nvm_ensure; command npx      "$@"; }
    corepack() { _nvm_ensure; command corepack "$@"; }
    yarn()     { _nvm_ensure; command yarn     "$@"; }
    pnpm()     { _nvm_ensure; command pnpm     "$@"; }
    _on_chpwd_register _nvm_update_want
    _nvm_update_want
    ;;
  nvmrc)
    _on_chpwd_register _nvm_on_cd_nvmrc
    _nvm_on_cd_nvmrc
    ;;
  *)
    printf 'Unknown NVM_HOOK_MODE %q, expected command or nvmrc; nvm hook not installed\n' "$NVM_HOOK_MODE" >&2
    unset -f nvm
    ;;
esac
