local M = {}

local function tmux_available()
  return vim.env.TMUX and vim.fn.executable("tmux") == 1
end

-- Mirror text into tmux's paste buffer. Used after a real yank, which Neovim
-- has already put on the system clipboard.
function M.sync_tmux(text)
  if not text or text == "" or not tmux_available() then
    return
  end

  vim.fn.system({ "tmux", "load-buffer", "-" }, text)
end

-- Put text on the system clipboard without touching the buffer. setreg()
-- does not fire TextYankPost, so sync tmux explicitly as well.
function M.copy(text)
  if not text or text == "" then
    return
  end

  vim.fn.setreg("+", text)
  M.sync_tmux(text)
end

return M
