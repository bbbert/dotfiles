-- Terminal {{{1
-- --------

-- Open a new terminal window
vim.keymap.set("n", "<C-t>", ":below vnew<CR>:terminal<CR>i", { noremap = true, desc = "Open terminal below" })

-- Exit terminal mode
vim.keymap.set("t", "<Esc>", "<C-\\><C-n>", { noremap = true, desc = "Exit terminal mode" })

-- Close terminal window
vim.keymap.set("t", "<C-w>", "<C-\\><C-n>:bd!<CR>", { noremap = true, desc = "Close terminal window" })

-- }}}

-- Make it easier to quit {{{1
-- ----------------------

local util = require("util")

util.once("abbrev", function()
  -- Remap case combinations of w, wq, qa, wqa to their lowercase versions
  local abbrevs = { "w", "wq", "qa", "wqa" }
  for _, target_abbrev in ipairs(abbrevs) do
    for _, abbrev in ipairs(util.all_case_combinations(target_abbrev)) do
      if abbrev ~= target_abbrev then
        if abbrev:sub(1, 1):match("%u") then
          vim.cmd("command " .. abbrev .. " " .. target_abbrev)
        end
        vim.cmd("cabbrev " .. abbrev .. "! " .. target_abbrev .. "!")
      end
    end
  end
end)

-- }}}

-- Buffer navigation {{{1
-- ----------------

-- Previous and next buffer
vim.keymap.set("n", "<leader>-", ":bprevious<CR>", { noremap = true, desc = "Previous buffer" })
vim.keymap.set("n", "<leader>=", ":bnext<CR>", { noremap = true, desc = "Next buffer" })

-- Buffer number keymaps
local buffer_keymaps = {}

local function setup_buffer_keymaps()
  for _, lhs in ipairs(buffer_keymaps) do
    pcall(vim.keymap.del, "n", lhs)
  end
  buffer_keymaps = {}

  local buffers = vim.fn.getbufinfo({ buflisted = 1 })
  for i, buf in ipairs(buffers) do
    local lhs = "<leader>" .. i
    vim.keymap.set("n", lhs, ":b" .. buf.bufnr .. "<CR>", {
      noremap = true,
      desc = "Switch to buffer " .. i .. ": " .. buf.name,
    })
    buffer_keymaps[#buffer_keymaps + 1] = lhs
  end

  if #buffers > 0 then
    local last_buf = buffers[#buffers]
    vim.keymap.set("n", "<leader>0", ":b" .. last_buf.bufnr .. "<CR>", {
      noremap = true,
      desc = "Switch to the last buffer: " .. last_buf.name,
    })
    buffer_keymaps[#buffer_keymaps + 1] = "<leader>0"
  end
end

setup_buffer_keymaps()
vim.api.nvim_create_autocmd({ "BufAdd", "BufDelete", "BufWipeout" }, {
  group = vim.api.nvim_create_augroup("BufferKeymaps", { clear = true }),
  -- BufDelete and BufAdd fire around the buffer-list update, so defer the
  -- rebuild until the list reflects the change.
  callback = function()
    vim.schedule(setup_buffer_keymaps)
  end,
})

-- }}}
