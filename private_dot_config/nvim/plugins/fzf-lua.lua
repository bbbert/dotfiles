return {
  {
    "ibhagwan/fzf-lua",
    dependencies = {
      "nvim-tree/nvim-web-devicons",
      "folke/trouble.nvim",
    },
    cmd = "FzfLua",
    opts = function()
      local actions = require("fzf-lua.actions")
      local troubleFzfActions = require("trouble.sources.fzf").actions

      return {
        keymap = {
          builtin = {
            true,
            ["<S-k>"] = "preview-page-up",
            ["<S-j>"] = "preview-page-down",
          },
        },
        actions = {
          files = {
            ["enter"] = actions.file_edit_or_qf,
            ["ctrl-s"] = actions.file_split,
            ["ctrl-v"] = actions.file_vsplit,
            ["ctrl-t"] = actions.file_tabedit,
            ["ctrl-i"] = actions.toggle_ignore,
            ["ctrl-h"] = actions.toggle_hidden,
            ["ctrl-q"] = troubleFzfActions.open,
          },
        },
      }
    end,
    keys = function()
      local fzf = require("fzf-lua")
      return {
        { "<Leader>fb", fzf.buffers, mode = "n", desc = "Find buffers" },
        { "<Leader>ff", fzf.files, mode = "n", desc = "Find files" },
        { "<Leader>fF", fzf.live_grep_native, mode = "n", desc = "Find in files" },
        { "<Leader>fg", fzf.git_files, mode = "n", desc = "Find git files" },
        { "<Leader>fh", fzf.helptags, mode = "n", desc = "Find help tags" },
        { "<Leader>fw", fzf.grep_cword, mode = "n", desc = "Find word under cursor" },
        { "<Leader>p", fzf.global, mode = "n", desc = "Find" },
      }
    end,
  },
}
