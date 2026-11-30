# Native zsh vi mode with the bindings that make it usable interactively.
# Sourced from plugins.zsh before syntax highlighting. Uses only ZLE helpers
# shipped with zsh.

bindkey -v
KEYTIMEOUT=20


## Backspace
#
# Use backward-delete-char, not vi-backward-delete-char: the vi variant
# refuses to delete past the point where insert mode was entered, so after
# Esc-i, Backspace appears to do nothing. Bind ^W the same way so word
# deletion also works past that point. In command mode Backspace moves
# left, as in vim.

bindkey -M viins '^?' backward-delete-char
bindkey -M viins '^H' backward-delete-char
bindkey -M viins '^W' backward-kill-word
bindkey -M vicmd '^?' vi-backward-char
bindkey -M vicmd '^H' vi-backward-char


## Mode indicator
#
# Replace the final "%#" prompt character with a one-character mode symbol,
# so the command always starts in the same column: the original "%#" escape
# in insert mode and ":" in normal mode (the vim command prompt, in the
# prompt's normal color). Visual mode keeps ":"; the selected region and
# block cursor already show it. The cursor shape reinforces the mode.
# zle-line-init captures the prompt for each new line; zle-keymap-select
# updates it on Esc and i.

function _vi_mode_update() {
  [[ -n ${_vi_base_prompt:-} ]] || _vi_base_prompt=$PROMPT

  local sym='%#'
  [[ $KEYMAP == vicmd || $KEYMAP == viopp ]] && sym=':'

  PROMPT="${_vi_base_prompt%\%\#*}${sym}${_vi_base_prompt##*\%\#}"

  case $KEYMAP in
    vicmd|viopp) print -n $'\e[2 q' ;;
    *)           print -n $'\e[6 q' ;;
  esac
}

function zle-keymap-select() {
  _vi_mode_update
  zle reset-prompt
}
zle -N zle-keymap-select

function zle-line-init() {
  _vi_base_prompt=$PROMPT
  _vi_mode_update
}
zle -N zle-line-init


## Escape
#
# jk is a common alternative to Esc. KEYTIMEOUT above keeps the delay short;
# remove this binding if the pause when typing "j" bothers you.

bindkey -M viins 'jk' vi-cmd-mode


## Text objects
#
# zsh ships select-quoted and select-bracketed, which give ci" di( ya[ and
# friends in the viopp and visual keymaps.

autoload -Uz select-quoted select-bracketed
zle -N select-quoted
zle -N select-bracketed
for _m in visual viopp; do
  for _c in {a,i}{\',\",\`}; do
    bindkey -M $_m $_c select-quoted
  done
  for _c in {a,i}${(s..)^:-'()[]{}<>bB'}; do
    bindkey -M $_m $_c select-bracketed
  done
done
unset _m _c


## Surround
#
# zsh also ships the vim-surround-style helper: cs"( ds( ys2W] and visual S<.

autoload -Uz surround
zle -N delete-surround surround
zle -N add-surround surround
zle -N change-surround surround
bindkey -a cs change-surround
bindkey -a ds delete-surround
bindkey -a ys add-surround
bindkey -M visual S add-surround


## External editor
#
# C-X C-E opens the current command line in $EDITOR (nvim here).

autoload -Uz edit-command-line
zle -N edit-command-line
bindkey -M viins '^X^E' edit-command-line
bindkey -M vicmd '^X^E' edit-command-line
