# Shared environment for bash and zsh.
#
# Sourced from ~/.bashrc and from ~/.zshenv (for every zsh process). Keep it
# cheap and side-effect free beyond environment variables.

# Homebrew on macOS. Homebrew's own shellenv is loaded by ~/.zprofile for login
# shells; this makes non-login shells work too. The paths are harmless on Linux.
_add_path "/usr/local/bin" "/opt/homebrew/bin"

# User bin directories, added after Homebrew so ~/bin wins, then ~/.local/bin.
_add_path "$HOME/.local/bin" "$HOME/bin"

# Point sops at the platform key-store helper. Set SOPS_AGE_KEY_CMD in a
# machine-local shell file to use a different helper.
if [ -z "${SOPS_AGE_KEY_CMD:-}" ] && [ -x "$HOME/bin/sops-age-keychain" ]; then
  export SOPS_AGE_KEY_CMD="$HOME/bin/sops-age-keychain"
fi

for _editor in nvim vim nano; do
  if _have "$_editor"; then
    export EDITOR="$_editor"
    export VISUAL="$_editor"
    break
  fi
done
unset _editor

# Colored GCC diagnostics. Harmless where clang is used instead.
export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'
