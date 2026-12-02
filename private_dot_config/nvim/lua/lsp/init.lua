-- LSP wiring: capabilities from blink.cmp, global diagnostics, and one
-- LspAttach/LspDetach pipeline driving the global keymap registry.
--
-- This module never enables servers. mason-lspconfig's automatic_enable owns
-- that, so a server installed a-la-carte starts without further configuration.
-- Per-server overrides live in lsp/<server>.lua and are discovered by Neovim.

local M = {}

function M.setup()
  vim.lsp.config("*", {
    capabilities = require("blink.cmp").get_lsp_capabilities(),
  })

  vim.diagnostic.config({
    virtual_text = { spacing = 2, prefix = "●" },
    severity_sort = true,
    underline = true,
    update_in_insert = false,
    float = { border = "rounded", source = true },
  })

  local keymaps = require("lsp.keymaps")
  local group = vim.api.nvim_create_augroup("UserLspKeymaps", { clear = true })

  local function apply(bufnr)
    if vim.api.nvim_buf_is_valid(bufnr) then
      keymaps.apply(bufnr)
    end
  end

  vim.api.nvim_create_autocmd("LspAttach", {
    group = group,
    callback = function(args)
      apply(args.buf)
    end,
  })
  -- A detached client is still listed during LspDetach, so defer the recompute
  -- until it is gone. Otherwise the maps it supported are not removed.
  vim.api.nvim_create_autocmd("LspDetach", {
    group = group,
    callback = function(args)
      vim.schedule(function()
        apply(args.buf)
      end)
    end,
  })
end

return M
