-- Markdown: marksman (links, headings, references), markdownlint, prettierd,
-- browser preview with :MarkdownPreviewToggle.
return {
  parsers = { "markdown", "markdown_inline", "mermaid" },
  servers = { marksman = {} },
  formatters = { markdown = { "prettierd" } },
  linters = { markdown = { "markdownlint" } },
  mason = { "marksman", "markdownlint", "prettierd" },
  plugins = {
    {
      "iamcco/markdown-preview.nvim",
      cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
      ft = "markdown",
      build = function()
        vim.fn["mkdp#util#install"]()
      end,
    },
  },
}
