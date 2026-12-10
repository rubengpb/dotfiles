-- Go: gopls (with staticcheck), goimports + gofumpt.
return {
  parsers = { "go", "gomod", "gosum", "gowork" },
  servers = {
    gopls = {
      settings = {
        gopls = { gofumpt = true, staticcheck = true },
      },
    },
  },
  formatters = { go = { "goimports", "gofumpt" } },
  mason = { "gopls", "goimports", "gofumpt" },
}
