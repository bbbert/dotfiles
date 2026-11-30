# Optional tool integration shared by bash and zsh.
#
# fzf options are shared; the key bindings themselves are shell-specific and are
# loaded by each shell's completion/fzf module. grc is handled separately in
# grc.sh (shared list) plus each shell's grc module (native wrappers).

if _have bat; then
  export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:256 {}'"
else
  export FZF_CTRL_T_OPTS="--preview 'head -n256 {}'"
fi
