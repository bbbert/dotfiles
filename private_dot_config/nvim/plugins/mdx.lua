-- MDX support {{{1
-- -----------
--
-- Neovim ships no filetype for `.mdx` and nvim-treesitter has no `mdx` parser.
-- This tiny plugin fills the gap by:
--   * registering an `mdx` filetype for the `.mdx` extension,
--   * pointing that filetype at the bundled `markdown` treesitter parser and
--     starting it, and
--   * adding tsx/typescript injections + highlights, so the JSX, `import` and
--     `export` parts are highlighted too.
--
-- Having the filetype + parser is all markview.nvim needs to render `.mdx`
-- buffers (see plugins/markview.lua), and it is also what gives `.mdx` treesitter
-- highlighting/folds/indent in general.
--
-- Loaded at startup on purpose (`lazy = false`): the filetype has to be
-- registered before a `.mdx` buffer is read, so `ft`/`BufEnter` lazy loading
-- would already be too late for the first file that is opened. The plugin is
-- trivial (one `after/plugin` file + query files), so this costs nothing.
--
-- The JSX injections need the `typescript` + `tsx` parsers (already installed).
--
-- }}}

return {
  {
    "davidmh/mdx.nvim",
    lazy = false,
    dependencies = { "nvim-treesitter/nvim-treesitter" },
  },
}
