return {
  -- Colorschemes come from tinty's current scheme.
  {
    "tinted-theming/tinted-nvim",
    priority = 1000,
    lazy = false,
    opts = {
      default_scheme = "base16-oceanicnext",
      -- The plugin's fs_event watcher multiplies on Linux when tinty replaces
      -- current_scheme (tinted-nvim #49/#50), so poll on focus/idle instead.
      selector = { enabled = true, watch = false },
    },
    config = function(_, opts)
      require("tinted-nvim").setup(opts)

      local function reload()
        local ok, lines = pcall(
          vim.fn.readfile,
          vim.fn.expand("~/.local/share/tinted-theming/tinty/current_scheme")
        )
        local name = ok and lines[1] and vim.fn.trim(lines[1]) or ""
        if name ~= "" and name ~= vim.g.colors_name then
          pcall(require("tinted-nvim").load, name)
        end
      end

      vim.api.nvim_create_autocmd(
        { "FocusGained", "TermLeave", "CursorHold", "CursorHoldI" },
        {
          group = vim.api.nvim_create_augroup("tinted_nvim_reload", { clear = true }),
          callback = function()
            vim.schedule(reload)
          end,
        }
      )
    end,
  },
}
