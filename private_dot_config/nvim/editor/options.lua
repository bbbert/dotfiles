-- General configuration {{{1
-- ---------------------

vim.opt.termguicolors = true -- Use terminal colours

vim.opt.number = true -- Line numbers
vim.opt.cursorline = true -- Highlight current line
vim.opt.backspace = { "indent", "eol", "start" } -- Enable backspace
vim.opt.history = 1024 -- Many lines of history
vim.opt.autoread = true -- Reload files that have changed
vim.opt.modeline = true -- Respect modelines
vim.opt.timeoutlen = 500 -- Don't wait so long for prefix commands
vim.opt.updatetime = 250 -- Faster CursorHold (gitsigns, diagnostics)
vim.opt.confirm = true -- Ask to save instead of failing on :q

-- }}}

-- Mouse {{{1
-- -----

vim.opt.mouse = "a" -- Enable mouse in all modes

-- }}}

-- Clipboard {{{1
-- ---------
--
-- Use the system clipboard as the unnamed register. Neovim picks the provider
-- automatically (xsel/xclip locally, OSC52 over SSH). OSC52 paste needs
-- terminal read support, which the local kitty/foot configs do not enable, so
-- local paste goes through xsel.

vim.opt.clipboard = "unnamedplus"

-- }}}

-- Search {{{1
-- ------

vim.opt.incsearch = true -- Enable incremental searching
vim.opt.hlsearch = true -- Highlight searches
vim.opt.ignorecase = true -- Ignore case when searching
vim.opt.smartcase = true -- But only if the search pattern was lowercase

-- }}}

-- Swap & backup {{{1
-- -------------

vim.opt.swapfile = false -- Disable swapfiles

vim.opt.backup = true -- Keep a backup of file
vim.opt.writebackup = true
vim.opt.backupcopy = "auto" -- Do what's best to backup files
local backupdir = vim.fn.stdpath("state") .. "/backup"
vim.fn.mkdir(backupdir, "p")
vim.opt.backupdir = { backupdir }

-- }}}

-- Undo {{{1
-- ----

vim.opt.undofile = true -- Persist undo history across sessions
local undodir = vim.fn.stdpath("state") .. "/undo"
vim.fn.mkdir(undodir, "p")
vim.opt.undodir = { undodir }

-- }}}

-- Indentation & display {{{1
-- ---------------------

-- 2 spaces per indent level, replace tabs with spaces
vim.opt.autoindent = true
vim.opt.smartindent = true
vim.opt.smarttab = true
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.tabstop = 2
vim.opt.expandtab = true

vim.opt.list = true
vim.opt.listchars = { -- Show tabs and trailing spaces
  nbsp = "␣",
  tab = "|·",
  trail = "·",
}
vim.opt.wrap = false -- Don't wrap lines
vim.opt.textwidth = 0 -- Set textwidth to 0 to prevent hard wrapping
vim.opt.signcolumn = "yes" -- Keep the sign column stable

vim.opt.shortmess = "FilmnrxtToOFIc" -- Configure messages to be short

-- Don't change indentation settings for Markdown
vim.g.markdown_recommended_style = 0

-- }}}

-- Scrolling {{{1
-- ---------

vim.opt.scrolloff = 8 -- Start scrolling when getting close to borders
vim.opt.sidescroll = 1 -- Wrap is off, so scroll sideways too
vim.opt.sidescrolloff = 8 -- In case lines are really long

-- }}}

-- Windows {{{1
-- -------

vim.opt.splitright = true -- Split to the right
vim.opt.splitbelow = true -- Split below

-- }}}

-- Folding {{{1
-- -------

vim.opt.foldmethod = "marker" -- Fold according to marker

-- }}}

-- Completion {{{1
-- ----------

vim.opt.wildmode = { "longest", "full" } -- Complete it first, then show all matches
vim.opt.wildoptions = "pum" -- Use the popup menu
vim.opt.completeopt = {
  "menuone",
  "noselect",
  "popup",
}

-- }}}

-- Project-specific configuration {{{1
-- ------------------------------

vim.opt.exrc = true -- Enable project-specific configs (trust-gated)

-- }}}

-- Hover window display {{{1
-- ------------

vim.opt.winborder = "rounded"

-- }}}
