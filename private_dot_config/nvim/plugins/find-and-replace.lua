return {
  -- Find and replace
  {
    "MagicDuck/grug-far.nvim",
    cmd = "GrugFar",
    keys = {
      { "<Leader>fr", "<Cmd>GrugFar<CR>", mode = "n" },
      { "<Leader>fr", "<Cmd>GrugFarWithin<CR>", mode = "v" },
    },
  },
}
