return {
  -- Review
  {
    "georgeguimaraes/review.nvim",
    version = "*",
    dependencies = {
      "esmuellert/codediff.nvim",
      "MunifTanjim/nui.nvim",
    },
    event = "VeryLazy",
    keys = {
      { "<leader>rr", "<cmd>Review<cr>", desc = "Review working tree" },
      { "<leader>rc", "<cmd>Review commits<cr>", desc = "Review commits" },
      { "<leader>rb", "<cmd>Review branch<cr>", desc = "Review branch" },
      { "<leader>rn", ":Review note<cr>", mode = { "n", "v" }, desc = "Review: note here" },
      { "<leader>re", "<cmd>Review edit<cr>", desc = "Review: edit comment" },
      { "<leader>rd", "<cmd>Review delete<cr>", desc = "Review: delete comment" },
      { "<leader>rx", "<cmd>Review export<cr>", desc = "Review: export" },
      { "<leader>rL", "<cmd>Review list<cr>", desc = "Review: list comments" },
      { "<leader>rS", "<cmd>Review sidekick<cr>", desc = "Review: send to sidekick" },
      { "<leader>rC", "<cmd>Review clear<cr>", desc = "Review: clear comments" },
      {
        "]n",
        function()
          require("review.comments").goto_next()
        end,
        desc = "Review: next comment",
      },
      {
        "[n",
        function()
          require("review.comments").goto_prev()
        end,
        desc = "Review: previous comment",
      },
    },
    opts = {
      codediff = { readonly = false },
      keymaps = {
        -- Comments
        add_comment = "<leader>ra",
        add_note = "<leader>rn",
        add_suggestion = "<leader>rs",
        add_issue = "<leader>ri",
        add_praise = "<leader>rp",
        add_file_comment = "<leader>rf",
        toggle_reviewed = "<leader>rR",
        delete_comment = "<leader>rd",
        edit_comment = "<leader>re",
        -- Navigation
        next_comment = "]n",
        prev_comment = "[n",
        next_file = "<leader>rj",
        prev_file = "<leader>rk",
        toggle_file_panel = "<leader>rP",
        -- Actions
        list_comments = "<leader>rL",
        export_clipboard = "<leader>rx",
        send_sidekick = "<leader>rS",
        clear_comments = "<leader>rC",
        close = "<leader>rq",
        toggle_readonly = false,
        show_help = "<leader>r?",
      },
    },
  },
}
