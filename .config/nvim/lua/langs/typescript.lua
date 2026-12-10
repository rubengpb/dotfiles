-- JavaScript and TypeScript: vtsls (types, completion), eslint (only in projects
-- with an eslint config), prettierd (format; uses the project's prettier config).
local prettier = { "prettierd" }

return {
  parsers = { "javascript", "typescript", "tsx", "jsdoc" },
  servers = { vtsls = {}, eslint = {} },
  formatters = {
    javascript = prettier,
    javascriptreact = prettier,
    typescript = prettier,
    typescriptreact = prettier,
  },
  mason = { "vtsls", "eslint-lsp", "prettierd" },
}
