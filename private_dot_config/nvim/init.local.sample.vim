" Machine-local Neovim configuration.
"
" Copy this file to init.local.vim in the config directory, or create
" init.local.lua there. init.lua sources either one if it exists. Both are
" ignored by chezmoi (`*.local.vim`, `*.local.lua`), so each machine can differ.
"
" Use it for host-specific paths, providers, and feature toggles.

" Silence optional providers this machine does not have.
" let g:loaded_perl_provider = 0
" let g:loaded_ruby_provider = 0
" let g:loaded_node_provider = 0

" Point a provider at this machine's interpreter.
" let g:node_host_prog = '/usr/local/bin/node'

" Force OSC 52 clipboard where no local clipboard tool exists, for example on a
" remote host.
" let g:clipboard = 'osc52'

" Skip format-on-save on a shared or slow machine. conform honors this.
" let g:disable_autoformat = 1

" Override the colorscheme for this machine only.
" colorscheme tokyonight
