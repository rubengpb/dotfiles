-- Look and feel: colorscheme, statusline, keymap hints, TODO highlighting.

return {
  {
    "folke/tokyonight.nvim",
    priority = 1000, -- before every other start plugin
    config = function()
      require("tokyonight").setup({
        styles = { comments = { italic = false } },
      })
      vim.cmd.colorscheme("tokyonight-night") -- own colours: lua/config/autocmds.lua
    end,
  },
  {
    -- Small modules: around/inside textobjects, surround, statusline
    "echasnovski/mini.nvim",
    config = function()
      require("mini.ai").setup({ n_lines = 500 }) -- va) yinq ci'
      require("mini.surround").setup() -- saiw) sd' sr)'
      local statusline = require("mini.statusline")
      statusline.setup({ use_icons = vim.g.have_nerd_font })
      statusline.section_location = function()
        return "%2l:%-2v"
      end
    end,
  },
  {
    "folke/which-key.nvim",
    event = "VimEnter",
    opts = {
      delay = 0,
      icons = { mappings = vim.g.have_nerd_font },
      -- <leader> groups (convention: init.lua)
      spec = {
        { "<leader>s", group = "[S]earch" },
        { "<leader>t", group = "[T]oggle" },
        { "<leader>h", group = "Git [H]unk", mode = { "n", "v" } },
        { "<leader>r", group = "[R]EPL", mode = { "n", "v" } },
        { "gr", group = "LSP" },
      },
    },
  },
  {
    "folke/todo-comments.nvim",
    event = "VimEnter",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = { signs = false },
  },
}
