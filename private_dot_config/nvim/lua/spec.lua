local M = {}

local function load_list(filepath)
  local ok, value = pcall(dofile, filepath)
  if not ok or type(value) ~= "table" or not vim.islist(value) then
    return {}
  end
  return value
end

-- Build a lazy.nvim spec dynamically from lua files in plugins/
-- that are all expected to return a list of plugins.
function M.build()
  local spec = {}
  local config_root = vim.fn.stdpath("config")
  local plugins_root = config_root .. "/plugins"
  if vim.fn.isdirectory(plugins_root) ~= 1 then
    return spec
  end

  local files = vim.fn.globpath(plugins_root, "**/*.lua", false, true)
  local base_files = {}
  local local_files = {}

  for _, f in ipairs(files) do
    local rel = f:sub(#plugins_root + 2)
    if rel:sub(-10) == ".local.lua" then
      local key = rel:sub(1, -11) -- strip .local.lua
      local_files[key] = f
    else
      local key = rel:sub(1, -5) -- strip .lua
      base_files[key] = f
    end
  end

  local keys_set = {}
  for k in pairs(base_files) do
    keys_set[k] = true
  end
  for k in pairs(local_files) do
    keys_set[k] = true
  end
  local keys = {}
  for k in pairs(keys_set) do
    table.insert(keys, k)
  end
  table.sort(keys)

  for _, key in ipairs(keys) do
    local base_path = base_files[key]
    local local_path = local_files[key]

    if base_path then
      vim.list_extend(spec, load_list(base_path))
    end
    if local_path then
      vim.list_extend(spec, load_list(local_path))
    end
  end

  return spec
end

return M.build()
