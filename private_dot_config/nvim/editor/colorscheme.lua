-- The active scheme is managed by tinted-nvim (see plugins/colorschemes.lua).
-- If the plugin is unavailable, for example before lazy.nvim finishes its
-- first install, fall back to a bundled scheme so Neovim stays readable.
if vim.g.colors_name == nil then
  pcall(vim.cmd, "colorscheme desert")
end
