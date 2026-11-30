return {
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      animate = {
        enabled = true,
        easing = "expo",
        duration = 100,
      },
      notifier = {
        enabled = false,
      },
      indent = {
        enabled = true,
      },
      input = {},
      picker = {
        ui_select = true,
      },
    },
    keys = {
      {
        "<Leader>q",
        function()
          require("snacks").bufdelete()
        end,
        desc = "Close buffer",
      },
    },
  },
}
