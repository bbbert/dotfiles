# zsh completion. Uses a per-version cache instead of ~/.zcompdump.

typeset -U fpath
fpath=(
  "$HOME/.zfunc"
  "${XDG_DATA_HOME:-$HOME/.local/share}/zsh/site-functions"
  "$HOME/.config/shell/zsh/functions"
  "${fpath[@]}"
)

autoload -Uz compinit
_compdump="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump-${ZSH_VERSION}"
mkdir -p "${_compdump:h}"
compinit -d "$_compdump"
unset _compdump

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
[[ -n "${LS_COLORS:-}" ]] && zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'
