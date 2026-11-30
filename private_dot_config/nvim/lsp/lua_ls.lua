---@type vim.lsp.Config
return {
  settings = {
    Lua = {
      diagnostics = { globals = { "vim" } },
      runtime = { version = "LuaJIT" },
      telemetry = { enable = false },
    },
  },

  -- Pull in Neovim's runtime only for the config itself. The full runtimepath
  -- is slow for every Lua project (nvim-lspconfig#3189).
  on_init = function(client)
    local path = client.workspace_folders and client.workspace_folders[1].name
    if path == vim.fn.stdpath("config") then
      client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
        workspace = { library = vim.api.nvim_get_runtime_file("", true) },
      })
    end
  end,
}
