return {
  -- Seamless tmux navigation
  {
    "christoomey/vim-tmux-navigator",
    event = "VeryLazy",
    init = function()
      vim.g.tmux_navigator_no_mappings = 1
    end,
    keys = {
      { "<C-w>h", ":TmuxNavigateLeft<CR>", desc = "tmux Left" },
      { "<C-w>j", ":TmuxNavigateDown<CR>", desc = "tmux Down" },
      { "<C-w>k", ":TmuxNavigateUp<CR>", desc = "tmux Up" },
      { "<C-w>l", ":TmuxNavigateRight<CR>", desc = "tmux Right" },
      { "`h", ":TmuxNavigateLeft<CR>", desc = "tmux Left (`h)" },
      { "`j", ":TmuxNavigateDown<CR>", desc = "tmux Down (`j)" },
      { "`k", ":TmuxNavigateUp<CR>", desc = "tmux Up (`k)" },
      { "`l", ":TmuxNavigateRight<CR>", desc = "tmux Right (`l)" },
      { "<C-w>|", "<C-w><C-v>", desc = "Split vertical" },
      { "<C-w>-", "<C-w><C-s>", desc = "Split horizontal" },
    },
  },
}
