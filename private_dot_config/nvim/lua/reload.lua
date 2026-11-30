local M = {}

M.pre_reload = {}
M.post_reload = {}

function M.pre_reload_hook(key, fn)
  if type(fn) ~= "function" then
    error("pre-reload hook must be a function")
  end
  M.pre_reload[key] = fn
end

function M.post_reload_hook(key, fn)
  if type(fn) ~= "function" then
    error("post-reload hook must be a function")
  end
  M.post_reload[key] = fn
end

function M.reload()
  for _, fn in pairs(M.pre_reload) do
    fn()
  end

  vim.cmd("source $MYVIMRC")

  for _, fn in pairs(M.post_reload) do
    fn()
  end
end

function M.setup()
  local config_dir = vim.fn.stdpath("config") .. "/"
  vim.api.nvim_create_autocmd("BufWritePost", {
    group = vim.api.nvim_create_augroup("reloadInit", { clear = true }),
    callback = function(args)
      local path = vim.api.nvim_buf_get_name(args.buf)
      if vim.startswith(path, config_dir) then
        M.reload()
      end
    end,
  })
end

return M
