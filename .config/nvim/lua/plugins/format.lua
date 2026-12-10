-- Formatting with conform.nvim: formatters from lua/langs/*.lua (`formatters`,
-- `formatter_opts`); languages without one fall back to their LSP.
-- Every language formats on save; <leader>f formats on demand.

return {
  "stevearc/conform.nvim",
  event = "BufWritePre",
  cmd = "ConformInfo",
  keys = {
    {
      "<leader>f",
      function()
        require("conform").format({ async = true, lsp_format = "fallback" })
      end,
      mode = { "n", "x" },
      desc = "[F]ormat buffer",
    },
  },
  opts = function()
    local langs = require("langs")
    return {
      notify_on_error = false,
      format_on_save = { timeout_ms = 1000, lsp_format = "fallback" },
      formatters_by_ft = langs.map("formatters"),
      formatters = langs.map("formatter_opts"),
    }
  end,
}
