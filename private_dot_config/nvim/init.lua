-- bbbert's nvim/init.lua
-- ----------------------

-- Configuration {{{1
-- -------------

local util = require("util")

-- Source options before plugins to avoid issues
util.source("editor/options.lua")

-- }}}

-- Plugins (lazy.nvim) {{{1
-- -------------------

util.once("lazy.nvim", function()
  -- Bootstrap lazy.nvim
  local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
  ---@diagnostic disable-next-line: undefined-field -- (vim.uv is defined poorly)
  if not vim.uv.fs_stat(lazypath) then
    vim.fn.system({
      "git",
      "clone",
      "--filter=blob:none",
      "https://github.com/folke/lazy.nvim.git",
      "--branch=stable",
      lazypath,
    })
  end
  vim.opt.rtp:prepend(lazypath)

  -- Initialize lazy with a dynamic spec
  local spec = require("spec")
  require("lazy").setup(spec, {
    defaults = { lazy = true },
    change_detection = { notify = false },
  })
end)

-- }}}

-- Configuration {{{1
-- ------------------

util.source("editor/colorscheme.lua")
util.source("editor/keymaps.lua")
util.source("editor/yank.lua")

-- Source local configuration files if they exist
util.source_if_present("init.local.vim")
util.source_if_present("init.local.lua")

-- Reload init.lua automatically after writing to it
require("reload").setup()

-- }}}
