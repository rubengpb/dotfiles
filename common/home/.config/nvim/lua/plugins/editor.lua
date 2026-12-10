-- Editing and navigation: fuzzy finder, git signs, pairs, indentation, tmux.

return {
  {
    "nvim-telescope/telescope.nvim",
    event = "VimEnter",
    dependencies = {
      "nvim-lua/plenary.nvim",
      {
        "nvim-telescope/telescope-fzf-native.nvim",
        build = "make",
        cond = function()
          return vim.fn.executable("make") == 1
        end,
      },
      "nvim-telescope/telescope-ui-select.nvim",
      { "nvim-tree/nvim-web-devicons", enabled = vim.g.have_nerd_font },
    },
    config = function()
      local telescope = require("telescope")
      telescope.setup({
        extensions = { ["ui-select"] = { require("telescope.themes").get_dropdown() } },
      })
      pcall(telescope.load_extension, "fzf")
      pcall(telescope.load_extension, "ui-select")

      local builtin = require("telescope.builtin")
      local map = vim.keymap.set
      map("n", "<leader>sf", builtin.find_files, { desc = "[S]earch [F]iles" })
      map("n", "<leader>sg", builtin.live_grep, { desc = "[S]earch by [G]rep" })
      map("n", "<leader>sw", builtin.grep_string, { desc = "[S]earch current [W]ord" })
      map("n", "<leader>sd", builtin.diagnostics, { desc = "[S]earch [D]iagnostics" })
      map("n", "<leader>sh", builtin.help_tags, { desc = "[S]earch [H]elp" })
      map("n", "<leader>sk", builtin.keymaps, { desc = "[S]earch [K]eymaps" })
      map("n", "<leader>ss", builtin.builtin, { desc = "[S]earch [S]elect Telescope" })
      map("n", "<leader>sr", builtin.resume, { desc = "[S]earch [R]esume" })
      map("n", "<leader>s.", builtin.oldfiles, { desc = '[S]earch recent files ("." for repeat)' })
      map("n", "<leader>s/", function()
        builtin.live_grep({ grep_open_files = true, prompt_title = "Live Grep in Open Files" })
      end, { desc = "[S]earch [/] in open files" })
      map("n", "<leader>sn", function()
        builtin.find_files({ cwd = vim.fn.stdpath("config") })
      end, { desc = "[S]earch [N]eovim config" })
      map("n", "<leader><leader>", builtin.buffers, { desc = "[ ] Find open buffers" })
      map("n", "<leader>/", function()
        builtin.current_buffer_fuzzy_find(require("telescope.themes").get_dropdown({
          winblend = 10,
          previewer = false,
        }))
      end, { desc = "[/] Fuzzy search in buffer" })
    end,
  },
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      signs = {
        add = { text = "+" },
        change = { text = "~" },
        delete = { text = "_" },
        topdelete = { text = "‾" },
        changedelete = { text = "~" },
      },
      on_attach = function(buf)
        local gs = require("gitsigns")
        local function map(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
        end

        map("n", "]c", function()
          if vim.wo.diff then
            vim.cmd.normal({ "]c", bang = true })
          else
            gs.nav_hunk("next")
          end
        end, "Next git [c]hange")
        map("n", "[c", function()
          if vim.wo.diff then
            vim.cmd.normal({ "[c", bang = true })
          else
            gs.nav_hunk("prev")
          end
        end, "Previous git [c]hange")

        local function lines()
          return { vim.fn.line("."), vim.fn.line("v") }
        end
        map("v", "<leader>hs", function()
          gs.stage_hunk(lines())
        end, "[S]tage/unstage hunk")
        map("v", "<leader>hr", function()
          gs.reset_hunk(lines())
        end, "[R]eset hunk")
        map("n", "<leader>hs", gs.stage_hunk, "[S]tage/unstage hunk")
        map("n", "<leader>hr", gs.reset_hunk, "[R]eset hunk")
        map("n", "<leader>hS", gs.stage_buffer, "[S]tage buffer")
        map("n", "<leader>hR", gs.reset_buffer, "[R]eset buffer")
        map("n", "<leader>hp", gs.preview_hunk, "[P]review hunk")
        map("n", "<leader>hb", gs.blame_line, "[B]lame line")
        map("n", "<leader>hd", gs.diffthis, "[D]iff against index")
        map("n", "<leader>hD", function()
          gs.diffthis("@")
        end, "[D]iff against last commit")
        map("n", "<leader>tb", gs.toggle_current_line_blame, "[T]oggle line [b]lame")
        map("n", "<leader>tD", gs.preview_hunk_inline, "[T]oggle [D]eleted lines")
      end,
    },
  },
  { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },
  "NMAC427/guess-indent.nvim", -- tabstop/shiftwidth from the file's content
  {
    -- <C-h/j/k/l> moves between nvim windows and tmux panes alike
    "christoomey/vim-tmux-navigator",
    lazy = false,
  },
  { "ThePrimeagen/vim-be-good", cmd = "VimBeGood" },
}
