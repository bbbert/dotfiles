-- Global LSP keymap registry.
--
-- The `vim.lsp.buf.*` functions fan out to every capable client and merge
-- their results, so a single buffer-local keymap set stays consistent across
-- languages. `apply` computes the capability union across the clients attached
-- to the buffer: a map exists while any client serves its method, and is
-- removed once none does.

local M = {}

---@class LspKeymap
---@field [1] string lhs
---@field [2] string|function rhs
---@field [3] string desc
---@field mode? string|string[]
---@field method? string LSP method that must be supported for the map to exist

---@type LspKeymap[]
M.defaults = {
  { "gd", vim.lsp.buf.definition, "Goto definition", method = "textDocument/definition" },
  { "gD", vim.lsp.buf.declaration, "Goto declaration", method = "textDocument/declaration" },
  { "gi", vim.lsp.buf.implementation, "Goto implementation", method = "textDocument/implementation" },
  { "gt", vim.lsp.buf.type_definition, "Goto type definition", method = "textDocument/typeDefinition" },
  { "gr", vim.lsp.buf.references, "References", method = "textDocument/references" },
  { "K", vim.lsp.buf.hover, "Hover", method = "textDocument/hover" },
  { "<leader>cr", vim.lsp.buf.rename, "Rename symbol", method = "textDocument/rename" },
  { "<leader>ca", vim.lsp.buf.code_action, "Code action", mode = { "n", "x" }, method = "textDocument/codeAction" },
  {
    "<leader>ih",
    function()
      local bufnr = vim.api.nvim_get_current_buf()
      local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr })
      vim.lsp.inlay_hint.enable(not enabled, { bufnr = bufnr })
    end,
    "Toggle inlay hints",
    method = "textDocument/inlayHint",
  },
  {
    "[d",
    function()
      vim.diagnostic.jump({ count = -1 })
    end,
    "Previous diagnostic",
  },
  {
    "]d",
    function()
      vim.diagnostic.jump({ count = 1 })
    end,
    "Next diagnostic",
  },
}

---@type table<string, LspKeymap[]>
M.by_ft = {}

local function any_supports(bufnr, method)
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
    if client:supports_method(method, bufnr) then
      return true
    end
  end
  return false
end

function M.apply(bufnr)
  local specs = {}
  vim.list_extend(specs, M.defaults)
  vim.list_extend(specs, M.by_ft[vim.bo[bufnr].filetype] or {})

  for _, m in ipairs(specs) do
    local mode = m.mode or "n"
    if not m.method or any_supports(bufnr, m.method) then
      vim.keymap.set(mode, m[1], m[2], { buffer = bufnr, desc = m[3] })
    else
      pcall(vim.keymap.del, mode, m[1], { buffer = bufnr })
    end
  end
end

return M
