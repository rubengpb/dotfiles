" Minimal vim for servers: no plugins, same keys and options as the desktop nvim
" (common/home/.config/nvim/lua/config/).
set nocompatible
syntax on
filetype plugin indent on

let mapleader = " "
let maplocalleader = "\\"

set number relativenumber cursorline signcolumn=yes colorcolumn=80,90,100
set mouse=a noshowmode confirm
set tabstop=2 shiftwidth=2 expandtab autoindent breakindent
set ignorecase smartcase incsearch hlsearch
set list listchars=tab:»\ ,trail:·,nbsp:␣
set splitright splitbelow scrolloff=10
set updatetime=250 timeoutlen=300
set hidden wildmenu laststatus=2 backspace=indent,eol,start
set clipboard=

" Undo history survives closing the file
if has('persistent_undo')
  silent! call mkdir($HOME . '/.vim/undo', 'p')
  set undodir=~/.vim/undo undofile
endif

nnoremap <silent> <Esc> :nohlsearch<CR>
" Y: system clipboard (only where vim has +clipboard; on a plain server it yanks normally)
nnoremap Y "+y
vnoremap Y "+y
nnoremap YY "+yy
" Splits with Ctrl+hjkl (on the desktop vim-tmux-navigator does this)
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l
" Files and buffers without plugins
nnoremap <leader>sf :find **/*
nnoremap <leader><leader> :ls<CR>:b<Space>
nnoremap <leader>e :Explore<CR>
set path+=**
