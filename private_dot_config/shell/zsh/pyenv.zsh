# pyenv fragment for zsh. Sourced from ~/.zshrc when pyenv is present and
# DISABLE_PYENV_HOOK is unset.
#
# The shims directory is added to PATH directly, so python and pip resolve with
# no startup cost, and `pyenv init` runs only on the first interactive pyenv
# command.
#
# The shims resolve .python-version on their own, so plain versions need no cd
# handling. When .python-version names a pyenv-virtualenv, the chpwd hook
# activates that venv so VIRTUAL_ENV is set. Activation calls the plugin's
# sh-activate directly, which avoids forcing `pyenv init`.

export PYENV_ROOT="${PYENV_ROOT:-$HOME/.pyenv}"
export PYENV_VIRTUALENV_DISABLE_PROMPT=1

if [[ -d "$PYENV_ROOT" ]]; then
  case ":$PATH:" in
    *":$PYENV_ROOT/shims:"*) ;;
    *) path=("$PYENV_ROOT/shims" $path) ;;
  esac
  [[ -d "$PYENV_ROOT/bin" ]] && path=("$PYENV_ROOT/bin" $path)
fi

_pyenv_chpwd() {
  local f v
  f="$(_chpwd_find_up .python-version)" || f=
  [[ "$f" == "${_PYENV_WANT:-}" ]] && return 0
  _PYENV_WANT="$f"

  [[ -n "$VIRTUAL_ENV" ]] \
    && eval "$(command pyenv sh-deactivate 2>/dev/null)" >/dev/null 2>&1

  [[ -n "$f" ]] || return 0
  IFS= read -r v < "$f" || return 0
  [[ -n "$v" ]] || return 0
  case "$v" in system) return 0 ;; esac

  # The shims resolve plain versions; only a virtualenv needs activating.
  if [[ -f "$PYENV_ROOT/versions/$v/pyvenv.cfg" ]]; then
    eval "$(command pyenv sh-activate "$v" 2>/dev/null)" >/dev/null 2>&1
  fi
  return 0
}

_on_chpwd_register _pyenv_chpwd

_pyenv_lazy_init() {
  unset -f pyenv _pyenv_lazy_init
  eval "$(pyenv init -)"
}
pyenv() { _pyenv_lazy_init; pyenv "$@"; }

_pyenv_chpwd
