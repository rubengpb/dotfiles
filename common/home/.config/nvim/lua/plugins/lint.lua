-- Linting with nvim-lint, for tools that are not language servers.
-- Linters come from lua/langs/*.lua (`linters`).

return {
  "mfussenegger/nvim-lint",
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    local lint = require("lint")
    lint.linters_by_ft = require("langs").map("linters")

    vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
      group = vim.api.nvim_create_augroup("config-lint", { clear = true }),
      callback = function()
        -- Only real, editable buffers (not LSP hover popups)
        if vim.bo.modifiable then
          lint.try_lint()
        end
      end,
    })
  end,
}
