-- Python: basedpyright (types, completion) + ruff (lint, format, imports), iron REPL
return {
  parsers = { "python", "requirements" },
  servers = {
    basedpyright = {},
    ruff = {
      on_attach = function(client)
        client.server_capabilities.hoverProvider = false -- hover comes from basedpyright
      end,
    },
  },
  formatters = { python = { "ruff_organize_imports", "ruff_format" } },
  mason = { "basedpyright", "ruff" },
  plugins = {
    {
      -- REPL (ipython). Loaded on the first Python buffer, so its <leader>r
      -- maps (global in iron) only exist once Python is in use.
      "Vigemus/iron.nvim",
      ft = "python",
      config = function()
        require("iron.core").setup({
          config = {
            scratch_repl = true, -- the REPL is discarded when closed
            repl_definition = {
              python = {
                command = { "ipython", "--no-autoindent" },
                format = require("iron.fts.common").bracketed_paste_python,
                block_dividers = { "# %%", "#%%" }, -- cell separators
              },
            },
            repl_open_cmd = require("iron.view").bottom(40),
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
  },
}
