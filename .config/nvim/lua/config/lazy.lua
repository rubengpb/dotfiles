-- lazy.nvim bootstrap and setup. See `:help lazy.nvim.txt`.

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local repo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", repo, lazypath })
  if vim.v.shell_error ~= 0 then
    error("Error cloning lazy.nvim:\n" .. out)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    { import = "plugins" },
    require("langs").list("plugins"),
  },
  rocks = { enabled = false }, -- no plugin here needs luarocks
  install = { colorscheme = { "tokyonight-night" } },
  change_detection = { notify = false },
})
