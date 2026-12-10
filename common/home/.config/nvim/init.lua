-- Neovim config
--
--   lua/config/   options, keymaps, autocmds and the lazy.nvim bootstrap
--   lua/plugins/  editor-wide plugins, one file per concern
--   lua/langs/    one file per language (parsers, LSP, formatters, linters,
--                 Mason tools, extra plugins); see lua/langs/init.lua
--
-- Keymap convention
--   <leader> (Space)  global actions, in groups:
--                     s search · t toggle · h git hunk · r REPL · f format · q diagnostics
--   <localleader> (\) language-specific actions, only in that filetype (vimtex, lean.nvim…)
--   LSP, same in every language: grd definition · grr references · gri implementation
--                     grt type · grD declaration · grn rename · gra code action
--                     gO document symbols · gW workspace symbols · K hover

-- Leaders must be set before any plugin is loaded
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.g.have_nerd_font = true -- 0xProto Nerd Font in every terminal

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.lazy")
