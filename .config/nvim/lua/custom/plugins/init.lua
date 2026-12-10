-- Own plugins (imported by `{ import = "custom.plugins" }` in init.lua).
--
-- Keymap convention:
--   <leader>       global actions, grouped (s search, t toggle, h git hunk, r REPL, f format)
--   <localleader>  ("\") language-specific actions, only in that filetype (vimtex, lean.nvim…)
return {
  {
    "lervag/vimtex",
    lazy = false, -- VimTeX must not be lazy loaded
    init = function()
      vim.g.vimtex_view_method = "zathura"
    end,
  },
  {
    -- Python REPL. Loaded on the first Python buffer, so its <leader>r maps
    -- (global in iron) only exist once Python is in use.
    "Vigemus/iron.nvim",
    ft = "python",
    config = function()
      local iron = require("iron.core")
      local view = require("iron.view")
      local common = require("iron.fts.common")

      iron.setup({
        config = {
          scratch_repl = true, -- the REPL is discarded when closed
          repl_definition = {
            python = {
              command = { "ipython", "--no-autoindent" },
              format = common.bracketed_paste_python,
              block_dividers = { "# %%", "#%%" }, -- cell separators
            },
          },
          repl_open_cmd = view.bottom(40),
        },
        keymaps = {
          toggle_repl = "<leader>rr",
          send_line = "<leader>rl",
          send_motion = "<leader>rc",
          visual_send = "<leader>rc",
          send_code_block = "<leader>rb",
          send_code_block_and_move = "<leader>rn",
          send_file = "<leader>rf",
          interrupt = "<leader>ri",
          clear = "<leader>rx",
        },
      })
    end,
  },
  {
    "ThePrimeagen/vim-be-good",
    cmd = "VimBeGood",
  },
}
