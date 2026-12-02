# Bash grc wrappers. The shared list and enablement check live in ../grc.sh.
#
# Aliases are the native bash integration and keep completions working.

if [ -n "${SHELL_GRC_COMMANDS:-}" ]; then
  for _grc_target in $SHELL_GRC_COMMANDS; do
    # The wrapper is expanded here on purpose; it does not change per command.
    # shellcheck disable=SC2139
    _have "$_grc_target" && alias "$_grc_target=$SHELL_GRC_WRAPPER $_grc_target"
  done
  unset _grc_target
fi
