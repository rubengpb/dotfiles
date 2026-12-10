-- HTML and CSS
local prettier = { "prettierd" }

return {
  parsers = { "html", "css" },
  servers = { html = {}, cssls = {} },
  formatters = { html = prettier, css = prettier, scss = prettier },
  mason = { "html-lsp", "css-lsp", "prettierd" },
}
