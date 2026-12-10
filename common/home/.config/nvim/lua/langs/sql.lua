-- SQL: sqruff (lint + format, any dialect; set it in a .sqruff file) and
-- postgres-language-server, which only starts in projects that have a
-- postgres-language-server.jsonc (it can then check against the database).
return {
  parsers = { "sql" },
  servers = { postgres_lsp = {} },
  formatters = { sql = { "sqruff" } },
  linters = { sql = { "sqruff" } },
  mason = { "postgres-language-server", "sqruff" },
}
