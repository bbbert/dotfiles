-- Load the LSP stack before the first buffer's FileType event. With
-- "VeryLazy" the initial buffer (e.g. `nvim foo.lua`) is already past its
-- FileType event by the time these load, so no server attaches to it.
local lsp_event = { "BufReadPre", "BufNewFile" }

return {
  {
    "mason-org/mason.nvim",
    event = lsp_event,
    opts = {},
  },

  -- Auto-install language servers
  {
    "mason-org/mason-lspconfig.nvim",
    event = lsp_event,
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    opts = {
      ensure_installed = {
        "lua_ls",
        "pyright",
        "ruff",
        "ts_ls",
        "eslint",
        "emmet_language_server",
        "jsonls",
        "yamlls",
        "html",
        "cssls",
        "bashls",
        "clangd",
        "rust_analyzer",
        "marksman",
      },
    },
  },

  -- Enabling stays with mason-lspconfig (automatic_enable). This wires
  -- capabilities (from blink.cmp), diagnostics, and keymaps from lua/lsp/.
  -- Per-server config belongs in lsp/<server>.lua.
  {
    "neovim/nvim-lspconfig",
    event = lsp_event,
    dependencies = { "saghen/blink.cmp" },
    config = function()
      require("lsp").setup()
    end,
  },

  -- Auto-install other tools (formatters, linters, etc.)
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    event = "VeryLazy",
    dependencies = {
      "mason-org/mason.nvim",
    },
    opts = {
      ensure_installed = {
        "stylua",
        "shfmt",
        "eslint_d",
        "prettier",
        "clang-format",
        "taplo",
      },
    },
  },
}
