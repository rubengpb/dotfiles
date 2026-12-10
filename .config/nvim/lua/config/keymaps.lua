-- Global keymaps. Plugin keymaps live with their plugin (lua/plugins/,
-- lua/langs/); LSP keymaps in lua/plugins/lsp.lua. Convention: see init.lua.

local map = vim.keymap.set

map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- Y: system clipboard (y stays on the unnamed register)
map({ "n", "v" }, "Y", '"+y', { desc = "Yank to system clipboard" })
map("n", "YY", '"+yy', { desc = "Yank line to system clipboard" })

map("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Diagnostics to [Q]uickfix list" })

map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- Arrow keys off in normal mode: hjkl
for key, hint in pairs({ ["<left>"] = "h", ["<right>"] = "l", ["<up>"] = "k", ["<down>"] = "j" }) do
  map("n", key, '<cmd>echo "Use ' .. hint .. ' to move!!"<CR>')
end

-- Window focus with Ctrl+hjkl is provided by vim-tmux-navigator (lua/plugins/editor.lua),
-- which also crosses into tmux panes.
