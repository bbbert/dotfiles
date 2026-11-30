return {
  -- Surround text
  { "kylechui/nvim-surround", version = "^3.0.0", event = "VeryLazy", opts = {} },

  -- Subversive
  { "tpope/vim-abolish" },
  {
    "svermeulen/vim-subversive",
    dependencies = { "tpope/vim-abolish" },
    event = "VeryLazy",
    keys = {
      {
        "<leader>s",
        "<plug>(SubversiveSubstituteRange)",
        mode = "n",
        remap = true,
        desc = "Substitute range",
      },
      {
        "<leader>s",
        "<plug>(SubversiveSubstituteRange)",
        mode = "x",
        remap = true,
        desc = "Substitute range (visual)",
      },
      {
        "<leader>ss",
        "<plug>(SubversiveSubstituteWordRange)",
        mode = "n",
        remap = true,
        desc = "Substitute word range",
      },
      {
        "<leader><leader>s",
        "<plug>(SubversiveSubvertRange)",
        mode = "n",
        remap = true,
        desc = "Subvert range",
      },
      {
        "<leader><leader>s",
        "<plug>(SubversiveSubvertRange)",
        mode = "x",
        remap = true,
        desc = "Subvert range (visual)",
      },
      {
        "<leader><leader>ss",
        "<plug>(SubversiveSubvertWordRange)",
        mode = "n",
        remap = true,
        desc = "Subvert word range",
      },
    },
  },

  -- Text objects
  { "kana/vim-textobj-user" },
  { "Julian/vim-textobj-brace", dependencies = { "kana/vim-textobj-user" }, event = "VeryLazy" },
  { "beloglazov/vim-textobj-quotes", dependencies = { "kana/vim-textobj-user" }, event = "VeryLazy" },
  { "kana/vim-textobj-datetime", dependencies = { "kana/vim-textobj-user" }, event = "VeryLazy" },
  { "kana/vim-textobj-indent", dependencies = { "kana/vim-textobj-user" }, event = "VeryLazy" },
  { "kana/vim-textobj-line", dependencies = { "kana/vim-textobj-user" }, event = "VeryLazy" },
  { "kana/vim-textobj-entire", dependencies = { "kana/vim-textobj-user" }, event = "VeryLazy" },
  { "whatyouhide/vim-textobj-xmlattr", dependencies = { "kana/vim-textobj-user" }, event = "VeryLazy" },

  -- Treesitter-assisted text goodies
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    event = "VeryLazy",
    config = function()
      require("nvim-treesitter-textobjects").setup({
        select = {
          lookahead = true,
          include_surrounding_whitespace = false,
        },
      })

      local select = require("nvim-treesitter-textobjects.select")
      vim.keymap.set({ "x", "o" }, "af", function()
        select.select_textobject("@function.outer", "textobjects")
      end)
      vim.keymap.set({ "x", "o" }, "if", function()
        select.select_textobject("@function.inner", "textobjects")
      end)
      vim.keymap.set({ "x", "o" }, "ac", function()
        select.select_textobject("@class.outer", "textobjects")
      end)
      vim.keymap.set({ "x", "o" }, "ic", function()
        select.select_textobject("@class.inner", "textobjects")
      end)
    end,
  },

  -- REMOVED: nvim-treesitter-textsubjects (RRethy) currently has no branch
  -- compatible with nvim-treesitter's main/0.12 rewrite. It relied on the old
  -- `nvim-treesitter.configs` module system which no longer exists. Neovim 0.12
  -- provides built-in incremental selection (`:help v_in`) as a replacement.
  -- If upstream updates, restore it here.
  -- {
  --   "RRethy/nvim-treesitter-textsubjects",
  --   dependencies = { "nvim-treesitter/nvim-treesitter" },
  --   event = "VeryLazy",
  -- },

  -- Alignment and tables
  {
    "godlygeek/tabular",
    cmd = { "Tabularize" },
    keys = {
      { "<Leader>a=", ":<C-u>Tabularize /=<CR>", desc = "Align around =" },
    },
  },
  { "dhruvasagar/vim-table-mode", ft = { "markdown", "text" } },

  -- Yank highlight
  {
    "machakann/vim-highlightedyank",
    event = "VeryLazy",
    init = function()
      vim.g.highlightedyank_highlight_duration = 50
    end,
  },

  -- Better * behavior with pulse
  {
    "inside/vim-search-pulse",
    event = "VeryLazy",
    dependencies = { "haya14busa/vim-asterisk" },
    init = function()
      vim.g.vim_search_pulse_duration = 100
      vim.g.vim_search_pulse_disable_auto_mappings = 1
      vim.g["asterisk#keeppos"] = 1
    end,
    keys = {
      { "n", "n<Plug>Pulse", mode = "n" },
      { "N", "N<Plug>Pulse", mode = "n" },
      { "*", "<Plug>(asterisk-z*)<Plug>Pulse", mode = "n" },
      { "#", "<Plug>(asterisk-z#)<Plug>Pulse", mode = "n" },
      { "g*", "<Plug>(asterisk-gz*)<Plug>Pulse", mode = "n" },
      { "g#", "<Plug>(asterisk-gz#)<Plug>Pulse", mode = "n" },
      { "<CR>", "search_pulse#PulseFirst()", mode = "c", expr = true, silent = true },
    },
  },
}
