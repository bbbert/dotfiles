-- In-buffer Markdown rendering (markview.nvim) {{{1
-- --------------------------------------------
--
-- markview renders Markdown (and HTML, LaTeX, Typst, YAML, AsciiDoc) directly
-- in the buffer using extmarks and conceal. Nothing opens in a browser or a
-- floating window, so navigation and editing keep working.
--
-- Behaviour to know:
-- - Insert mode hides the preview for the whole buffer, so typing happens
--   against the raw text. `preview.modes` omits "i" for this reason.
-- - Hybrid mode reveals only the tree-sitter node under the cursor while the
--   rest stays rendered. It is enabled for normal mode below.
-- - Rendering toggles at runtime via the <leader>m keymaps.
--
-- Wrapping: the FileType autocmd below sets `wrap` for these filetypes.
-- markview's soft-wrap support stays off because it inserts hanging-indent
-- virtual text at computed wrap columns and misplaces it on multi-wrap lines.
--
-- MDX: `.mdx` support (filetype, markdown parser, JSX highlighting) comes from
-- plugins/mdx.lua. `"mdx"` is in `markdown_ft` below. markview renders the
-- Markdown portions; JSX and `import` lines are highlighted but not previewed.
--
-- Requirements: the `markdown` and `markdown_inline` treesitter parsers, plus
-- an icon provider for code block language labels (nvim-web-devicons).
--
-- Lazy loading: markview attaches already-open buffers when it loads, so
-- loading on `ft` is safe.
--
-- }}}
local markdown_ft = { "markdown", "mdx", "quarto", "rmd", "typst", "asciidoc" }

return {
  {
    "OXY2DEV/markview.nvim",

    ft = markdown_ft,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
      { "<leader>m", group = "markdown (markview)" },

      { "<leader>mt", "<cmd>Markview toggle<CR>", ft = markdown_ft, desc = "Toggle render (buffer)" },
      { "<leader>mT", "<cmd>Markview<CR>", ft = markdown_ft, desc = "Toggle render (global)" },
      {
        "<leader>mh",
        "<cmd>Markview hybridToggle<CR>",
        ft = markdown_ft,
        desc = "Toggle hybrid mode (raw node under cursor)",
      },
      { "<leader>ml", "<cmd>Markview linewiseToggle<CR>", ft = markdown_ft, desc = "Toggle linewise hybrid mode" },
      { "<leader>ms", "<cmd>Markview splitToggle<CR>", ft = markdown_ft, desc = "Toggle split preview" },
      { "<leader>mr", "<cmd>Markview render<CR>", ft = markdown_ft, desc = "Re-render buffer" },
      { "<leader>mc", "<cmd>Markview clear<CR>", ft = markdown_ft, desc = "Clear render" },
    },

    opts = {
      preview = {
        filetypes = markdown_ft,
        icon_provider = "devicons",
        hybrid_modes = { "n" },
        modes = { "n", "no", "c" },
      },
    },

    config = function(_, opts)
      require("markview").setup(opts)
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("MarkviewWrap", { clear = true }),
        pattern = markdown_ft,
        callback = function()
          vim.wo.wrap = true
        end,
      })
    end,
  },
}
