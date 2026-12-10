-- LaTeX: vimtex (compile, view in zathura, motions; maps under \l), texlab
-- (completion, references), ltex_plus (grammar), latexindent (format, from TeX
-- Live: texlive-scheme-full; Mason's build needs libcrypt.so.1).
return {
  parsers = { "bibtex" }, -- .tex highlighting is vimtex's, not treesitter's
  servers = {
    texlab = {},
    ltex_plus = { filetypes = { "tex" } }, -- heavy JVM: LaTeX only, not markdown/text
  },
  formatters = { tex = { "latexindent" } },
  formatter_opts = {
    latexindent = { prepend_args = { "-g", "/dev/null" } }, -- no indent.log in the cwd
  },
  mason = { "texlab", "ltex-ls-plus" },
  plugins = {
    {
      "lervag/vimtex",
      lazy = false, -- vimtex must not be lazy loaded
      init = function()
        vim.g.vimtex_view_method = "zathura"
      end,
    },
  },
}
