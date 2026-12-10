-- Global autocommands.

local group = vim.api.nvim_create_augroup("config", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  desc = "Highlight yanked text",
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Own colours on top of any colorscheme (re-applied when it changes)
vim.api.nvim_create_autocmd("ColorScheme", {
  group = group,
  desc = "Line number and colorcolumn colours",
  callback = function()
    vim.api.nvim_set_hl(0, "LineNr", { fg = "#ff8800", bg = "NONE" }) -- relative numbers
    vim.api.nvim_set_hl(0, "CursorLineNr", { fg = "#ffff00", bg = "NONE", bold = true }) -- current line
    vim.api.nvim_set_hl(0, "ColorColumn", { bg = "#5f0000" })
  end,
})
