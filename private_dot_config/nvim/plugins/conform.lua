return {
  -- Formatting
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo", "ConformFormat", "ConformAutoformat" },
    init = function()
      vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
    end,
    keys = {
      { "grf", "<cmd>ConformFormat<CR>", desc = "Format buffer", mode = "n" },
      { "grf", "<cmd>ConformFormat<CR>", desc = "Format selection", mode = "v" },
      { "<Leader>grf", "<cmd>ConformAutoformat!<CR>", desc = "Toggle format-on-save for this buffer", mode = "n" },
    },
    opts = {
      formatters_by_ft = {
        bash = { "shfmt" },
        c = { "clang-format" },
        cpp = { "clang-format" },
        css = { "prettier" },
        html = { "prettier" },
        javascript = { "eslint_d", "prettier" },
        javascriptreact = { "eslint_d", "prettier" },
        json = { "prettier" },
        jsonc = { "prettier" },
        lua = { "stylua" },
        markdown = { "prettier" },
        mdx = { "prettier" },
        python = { "ruff_fix", "ruff_format" },
        rust = { "rustfmt" },
        scss = { "prettier" },
        sh = { "shfmt" },
        toml = { "taplo" },
        typescript = { "eslint_d", "prettier" },
        typescriptreact = { "eslint_d", "prettier" },
        yaml = { "prettier" },
      },
      default_format_opts = {
        lsp_format = "fallback",
      },
      format_on_save = function(bufnr)
        -- Disable with a global or buffer-local variable
        if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
          return
        end
        return { timeout_ms = 1000, lsp_format = "fallback" }
      end,
    },
    config = function(_, opts)
      vim.api.nvim_create_user_command("ConformFormat", function(args)
        local range = nil
        if args.count ~= -1 then
          local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
          range = {
            start = { args.line1, 0 },
            ["end"] = { args.line2, end_line:len() },
          }
        end
        require("conform").format({ async = true, lsp_format = "fallback", range = range })
      end, { range = true })

      vim.api.nvim_create_user_command("ConformAutoformat", function(args)
        if args.bang then
          if vim.b.disable_autoformat then
            vim.b.disable_autoformat = nil
            vim.notify("Autoformat enabled for this buffer", vim.log.levels.INFO)
          else
            vim.b.disable_autoformat = true
            vim.notify("Autoformat disabled for this buffer", vim.log.levels.INFO)
          end
        else
          if vim.g.disable_autoformat then
            vim.g.disable_autoformat = nil
            vim.notify("Autoformat enabled", vim.log.levels.INFO)
          else
            vim.g.disable_autoformat = true
            vim.notify("Autoformat disabled", vim.log.levels.INFO)
          end
        end
      end, {
        desc = "Toggle autoformat-on-save",
        bang = true,
      })

      require("conform").setup(opts)
    end,
  },
}
