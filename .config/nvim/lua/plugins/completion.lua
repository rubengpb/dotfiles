-- Completion with blink.cmp and snippets with LuaSnip.
-- Keys (preset "default"): <C-y> accept · <C-n>/<C-p> next/previous · <C-space> menu/docs
-- <C-e> close · <Tab>/<S-Tab> snippet jump · <C-k> signature help

return {
  "saghen/blink.cmp",
  event = "VimEnter",
  version = "1.*",
  dependencies = {
    {
      "L3MON4D3/LuaSnip",
      version = "2.*",
      build = vim.fn.executable("make") == 1 and "make install_jsregexp" or nil,
      opts = {},
    },
    "folke/lazydev.nvim", -- lua/langs/lua.lua
  },
  opts = {
    keymap = { preset = "default" },
    appearance = { nerd_font_variant = "mono" },
    completion = {
      documentation = { auto_show = false, auto_show_delay_ms = 500 },
    },
    sources = {
      default = { "lsp", "path", "snippets", "lazydev" },
      providers = {
        lazydev = { module = "lazydev.integrations.blink", score_offset = 100 },
      },
    },
    snippets = { preset = "luasnip" },
    fuzzy = { implementation = "lua" },
    signature = { enabled = true },
  },
}
