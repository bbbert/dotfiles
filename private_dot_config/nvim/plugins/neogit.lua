return {
  -- Neogit
  {
    "NeogitOrg/neogit",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "esmuellert/codediff.nvim",
      "ibhagwan/fzf-lua",
    },
    cmd = "Neogit",
    keys = {
      { "<leader>gg", "<cmd>Neogit<cr>", desc = "Neogit" },
    },
    init = function()
      -- Neogit spawns pty jobs with a fixed 80x24 size, so programs running in
      -- them (prek during a commit, for example) wrap their output to 80
      -- columns even when the console window is wider. Use Neovim's size.
      local jobstart = vim.fn.jobstart
      vim.fn.jobstart = function(cmd, opts)
        if type(opts) == "table" and opts.pty and opts.width == 80 and opts.height == 24 then
          opts.width = vim.o.columns
          opts.height = vim.o.lines
        end
        return opts == nil and jobstart(cmd) or jobstart(cmd, opts)
      end
    end,
  },
}
