local M = {}

local config_path = vim.fn.stdpath("config")

-- Source a file and error if it does not exist
function M.source(config_subpath)
  local path = config_path .. "/" .. config_subpath
  vim.cmd("source " .. vim.fn.fnameescape(path))
end

-- Source a file only if it exists
function M.source_if_present(config_subpath)
  local path = config_path .. "/" .. config_subpath
  if vim.fn.filereadable(path) == 1 then
    vim.cmd("source " .. vim.fn.fnameescape(path))
  end
end

-- Deep copy a table
function M.deepcopy(orig)
  local orig_type = type(orig)
  local copy
  if orig_type == "table" then
    copy = {}
    for orig_key, orig_value in next, orig, nil do
      copy[M.deepcopy(orig_key)] = M.deepcopy(orig_value)
    end
    setmetatable(copy, M.deepcopy(getmetatable(orig)))
  else
    copy = orig
  end
  return copy
end

-- Only run this once, if sourcing the file multiple times
function M.once(key, fn)
  local actual_key = "__util_once_" .. key
  if not vim.g[actual_key] then
    vim.g[actual_key] = true
    fn()
  end
end

-- Generate all case combinations of a string iteratively
-- "wq" -> "wq", "wQ", "Wq", "WQ"
function M.all_case_combinations(s)
  local bit = require("bit")
  local n = #s
  local combinations = {}
  for i = 0, 2 ^ n - 1 do
    local combo = {}
    for j = 0, n - 1 do
      local char = string.lower(s:sub(j + 1, j + 1))
      if bit.band(i, bit.lshift(1, j)) ~= 0 then
        char = string.upper(char)
      end
      table.insert(combo, char)
    end
    table.insert(combinations, table.concat(combo))
  end
  return combinations
end

return M
