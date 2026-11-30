# zsh grc wrappers. The shared list and enablement check live in ../grc.sh.
#
# Functions are the native zsh integration here: they keep command completion
# tied to the wrapped command, without setting COMPLETE_ALIASES globally.

if [ -n "${SHELL_GRC_COMMANDS:-}" ]; then
  for _grc_target in ${=SHELL_GRC_COMMANDS}; do
    if (( $+commands[$_grc_target] )); then
      eval "${_grc_target}() { ${SHELL_GRC_WRAPPER} ${_grc_target} \"\$@\"; }"
    fi
  done
  unset _grc_target
fi
