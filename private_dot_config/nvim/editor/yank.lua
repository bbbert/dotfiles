-- Keep tmux's paste buffer in sync with Neovim yanks
-- ------------------------------------------------

-- Neovim already handles the system clipboard via 'clipboard=unnamedplus'
-- (xsel/xclip locally, OSC52 over SSH). Inside tmux we additionally push each
-- yank into tmux's paste buffer so that `prefix + ]` pastes the same text.
--
-- Only real yanks (operator "y") are synced. Deletes and changes also fire
-- TextYankPost and update the unnamed register, but spawning a process for
-- every edit would be wasteful.

require("util").once("tmux_yank", function()
  if not vim.env.TMUX or vim.fn.executable("tmux") ~= 1 then
    return
  end

  vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "Copy yanked text into the tmux paste buffer",
    callback = function()
      if vim.v.event.operator ~= "y" then
        return
      end

      require("clipboard").sync_tmux(table.concat(vim.v.event.regcontents or {}, "\n"))
    end,
  })
end)

-- Copy the current file path {{{1
-- ---------------------------

local function copy_path(modifier)
  local path = vim.fn.expand("%" .. modifier)
  if path == "" then
    vim.notify("Buffer has no file name", vim.log.levels.WARN)
    return
  end

  require("clipboard").copy(path)
  vim.notify("Copied " .. path)
end

vim.api.nvim_create_user_command("CopyPath", function(opts)
  local modifier = opts.args
  if modifier ~= "" then
    modifier = ":" .. modifier:gsub("^:", "")
  end
  copy_path(modifier)
end, {
  nargs = "?",
  force = true,
  complete = function()
    return { "p", "p:h", "h", "t", ".", "~" }
  end,
  desc = "Copy the current file path to the system clipboard",
})

-- }}}
