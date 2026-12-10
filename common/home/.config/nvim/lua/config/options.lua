-- Editor options. See `:help option-list`.

local o = vim.o

-- Line numbers: absolute on the cursor line, relative elsewhere
o.number = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = "yes"
o.colorcolumn = "80,90,100"
o.termguicolors = true

o.mouse = "a"
o.showmode = false -- the statusline already shows it
o.confirm = true -- ask instead of failing on unsaved changes

-- Indentation: 2 spaces by default; guess-indent adapts per file
o.tabstop = 2
o.shiftwidth = 2
o.expandtab = true
o.breakindent = true

-- Search: case-insensitive unless there is a capital letter
o.ignorecase = true
o.smartcase = true
o.inccommand = "split" -- live preview of :s substitutions

-- Whitespace that would otherwise be invisible
o.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

o.splitright = true
o.splitbelow = true
o.scrolloff = 10
o.undofile = true
o.updatetime = 250
o.timeoutlen = 300
