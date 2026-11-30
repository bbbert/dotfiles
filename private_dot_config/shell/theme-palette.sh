# Normalise the active tinted-shell palette into the THEME_* names used by the
# prompts and the dircolors generator.
#
# The palette variables are cleared before and after loading so a shell that
# inherits BASE16_COLOR_* from its parent cannot keep using a stale palette
# after switching to base24 or tinted8.

_theme_clear_palette() {
  unset BASE16_THEME BASE24_THEME TINTED8_THEME

  _theme_i=0
  while [ "$_theme_i" -le 15 ]; do
    unset "BASE16_COLOR_$(printf '%02X' "$_theme_i")_HEX"
    _theme_i=$((_theme_i + 1))
  done

  _theme_i=0
  while [ "$_theme_i" -le 23 ]; do
    unset "BASE24_COLOR_$(printf '%02X' "$_theme_i")_HEX"
    _theme_i=$((_theme_i + 1))
  done

  for _theme_c in BLACK RED GREEN YELLOW BLUE MAGENTA CYAN WHITE; do
    for _theme_s in NORMAL BRIGHT DIM; do
      unset "TINTED8_COLOR_${_theme_c}_${_theme_s}_HEX"
    done
  done
  unset TINTED8_COLOR_BLACK_RED_HEX TINTED8_COLOR_BLACK_GREEN_HEX

  unset _theme_i _theme_c _theme_s
}

_theme_normalize_palette() {
  if [ -n "${BASE16_COLOR_00_HEX:-}" ]; then
    THEME_BLACK=$BASE16_COLOR_00_HEX
    THEME_RED=$BASE16_COLOR_08_HEX
    THEME_GREEN=$BASE16_COLOR_0B_HEX
    THEME_YELLOW=$BASE16_COLOR_0A_HEX
    THEME_BLUE=$BASE16_COLOR_0D_HEX
    THEME_PURPLE=$BASE16_COLOR_0E_HEX
    THEME_VIOLET=$BASE16_COLOR_0E_HEX
    THEME_CYAN=$BASE16_COLOR_0C_HEX
    THEME_WHITE=$BASE16_COLOR_05_HEX
    THEME_ORANGE=$BASE16_COLOR_09_HEX
    THEME_MUTED=$BASE16_COLOR_03_HEX

    THEME_GIT_CLEAN=$BASE16_COLOR_0B_HEX
    THEME_GIT_UNTRACKED=$BASE16_COLOR_0C_HEX
    THEME_GIT_MODIFIED=$BASE16_COLOR_0A_HEX
    THEME_GIT_CONFLICTED=$BASE16_COLOR_08_HEX

    THEME_NAME=${BASE16_THEME:-}
    THEME_SYSTEM=base16

  elif [ -n "${BASE24_COLOR_00_HEX:-}" ]; then
    THEME_BLACK=$BASE24_COLOR_00_HEX
    THEME_RED=$BASE24_COLOR_08_HEX
    THEME_GREEN=$BASE24_COLOR_0B_HEX
    THEME_YELLOW=$BASE24_COLOR_0A_HEX
    THEME_BLUE=$BASE24_COLOR_0D_HEX
    THEME_PURPLE=$BASE24_COLOR_0E_HEX
    THEME_VIOLET=$BASE24_COLOR_0E_HEX
    THEME_CYAN=$BASE24_COLOR_0C_HEX
    THEME_WHITE=$BASE24_COLOR_05_HEX
    THEME_ORANGE=$BASE24_COLOR_09_HEX
    THEME_MUTED=$BASE24_COLOR_03_HEX

    THEME_GIT_CLEAN=$BASE24_COLOR_0B_HEX
    THEME_GIT_UNTRACKED=$BASE24_COLOR_0C_HEX
    THEME_GIT_MODIFIED=$BASE24_COLOR_0A_HEX
    THEME_GIT_CONFLICTED=$BASE24_COLOR_08_HEX

    THEME_NAME=${BASE24_THEME:-}
    THEME_SYSTEM=base24

  elif [ -n "${TINTED8_COLOR_BLACK_NORMAL_HEX:-}" ]; then
    # tinted-shell's tinted8 template exports red/green normal as BLACK_RED and
    # BLACK_GREEN; accept either spelling in case that is fixed upstream.
    _theme_red=${TINTED8_COLOR_RED_NORMAL_HEX:-${TINTED8_COLOR_BLACK_RED_HEX:-}}
    _theme_green=${TINTED8_COLOR_GREEN_NORMAL_HEX:-${TINTED8_COLOR_BLACK_GREEN_HEX:-}}

    THEME_BLACK=$TINTED8_COLOR_BLACK_NORMAL_HEX
    THEME_RED=$_theme_red
    THEME_GREEN=$_theme_green
    THEME_YELLOW=$TINTED8_COLOR_YELLOW_NORMAL_HEX
    THEME_BLUE=$TINTED8_COLOR_BLUE_NORMAL_HEX
    THEME_PURPLE=$TINTED8_COLOR_MAGENTA_NORMAL_HEX
    THEME_VIOLET=$TINTED8_COLOR_MAGENTA_NORMAL_HEX
    THEME_CYAN=$TINTED8_COLOR_CYAN_NORMAL_HEX
    THEME_WHITE=$TINTED8_COLOR_WHITE_NORMAL_HEX
    THEME_ORANGE=$TINTED8_COLOR_YELLOW_NORMAL_HEX
    THEME_MUTED=$TINTED8_COLOR_BLACK_BRIGHT_HEX

    THEME_GIT_CLEAN=$_theme_green
    THEME_GIT_UNTRACKED=$TINTED8_COLOR_CYAN_NORMAL_HEX
    THEME_GIT_MODIFIED=$TINTED8_COLOR_YELLOW_NORMAL_HEX
    THEME_GIT_CONFLICTED=$_theme_red

    THEME_NAME=${TINTED8_THEME:-}
    THEME_SYSTEM=tinted8

    unset _theme_red _theme_green
  fi

  if [ -n "${THEME_NAME:-}" ]; then
    THEME_TINTY_SCHEME=$THEME_SYSTEM-$THEME_NAME
  fi
}

_theme_load_palette() {
  # tinted-shell writes OSC colour escapes to $TTY, and kitty keeps an
  # escape-set background across config reloads, so discard them.
  local TTY=/dev/null

  _theme_clear_palette

  TINTED_SHELL_ENABLE_BASE16_VARS=1
  TINTED_SHELL_ENABLE_BASE24_VARS=1
  TINTED_SHELL_ENABLE_TINTED8_VARS=1
  . "$1"
  unset TINTED_SHELL_ENABLE_BASE16_VARS TINTED_SHELL_ENABLE_BASE24_VARS \
    TINTED_SHELL_ENABLE_TINTED8_VARS

  _theme_normalize_palette
  _theme_clear_palette
}

# Reload the palette if tinty has applied a different scheme. Intended to run
# from the shell prompt hook; returns 0 when the theme changed, 1 otherwise.
# Missing files mean no theme has been applied yet, which is not an error.
_theme_check() {
  _theme_scheme_file=${XDG_DATA_HOME:-$HOME/.local/share}/tinted-theming/tinty/current_scheme
  _theme_theme=${XDG_CONFIG_HOME:-$HOME/.config}/shell/theme.sh
  _theme_check_status=1

  if [ -r "$_theme_scheme_file" ] && [ -r "$_theme_theme" ]; then
    _theme_scheme=
    IFS= read -r _theme_scheme < "$_theme_scheme_file" || true

    if [ -n "$_theme_scheme" ] &&
      [ "$_theme_scheme" != "${THEME_TINTY_SCHEME:-}" ]; then
      _theme_load_palette "$_theme_theme"
      if [ -n "${THEME_WHITE:-}" ]; then
        THEME_TINTY_SCHEME=$_theme_scheme
        _theme_check_status=0
      fi
    fi
  fi

  unset _theme_scheme_file _theme_theme _theme_scheme
  return $_theme_check_status
}
