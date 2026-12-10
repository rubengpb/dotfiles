-- Config and data files. JSON and YAML get schemas from SchemaStore (package.json,
-- tsconfig, GitHub Actions, docker-compose…), TOML from taplo's catalogue
-- (Cargo.toml, pyproject.toml). The rest only need highlighting.
local prettier = { "prettierd" }

return {
  parsers = {
    "json",
    "yaml",
    "toml",
    -- highlighting only
    "csv",
    "dockerfile",
    "hyprlang",
    "ini",
    "just",
    "ssh_config",
    "xml",
  },
  servers = {
    jsonls = function()
      return {
        settings = {
          json = { schemas = require("schemastore").json.schemas(), validate = { enable = true } },
        },
      }
    end,
    yamlls = function()
      return {
        settings = {
          yaml = {
            schemaStore = { enable = false, url = "" }, -- SchemaStore.nvim instead
            schemas = require("schemastore").yaml.schemas(),
          },
        },
      }
    end,
    taplo = {},
  },
  formatters = {
    json = prettier,
    jsonc = prettier,
    yaml = prettier,
    toml = { "taplo" },
  },
  mason = { "json-lsp", "yaml-language-server", "taplo", "prettierd" },
  plugins = {
    { "b0o/SchemaStore.nvim", lazy = true },
  },
}
