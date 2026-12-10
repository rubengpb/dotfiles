-- Lua (this config, scripts)
return {
  parsers = { "lua", "luadoc" },
  servers = {
    lua_ls = {
      settings = {
        Lua = { completion = { callSnippet = "Replace" } },
      },
    },
  },
  formatters = { lua = { "stylua" } }, -- style: .config/nvim/.stylua.toml
  mason = { "lua-language-server", "stylua" },
  plugins = {
    {
      -- lua_ls knows the Neovim API while editing this config
      "folke/lazydev.nvim",
      ft = "lua",
      opts = {
        library = { { path = "${3rd}/luv/library", words = { "vim%.uv" } } },
      },
    },
  },
}
