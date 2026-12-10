-- Treesitter (nvim-treesitter `main` branch: needs nvim ≥ 0.12 and tree-sitter-cli).
-- Parsers: the base list below plus every lua/langs/*.lua `parsers`.
-- Highlighting and indentation are started per buffer on FileType.

local base = {
  "c",
  "diff",
  "query",
  "regex",
  "vim",
  "vimdoc",
  -- git
  "git_config",
  "git_rebase",
  "gitattributes",
  "gitcommit",
  "gitignore",
  -- LSP hover and docs are rendered as markdown
  "markdown",
  "markdown_inline",
}

-- Filetypes highlighted by something else
local highlight_elsewhere = {
  tex = true, -- vimtex (math, environments, conceal)
}

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false, -- the plugin does not support lazy loading
  build = ":TSUpdate",
  config = function()
    local ts = require("nvim-treesitter")
    ts.install(vim.list_extend(vim.deepcopy(base), require("langs").list("parsers")))

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("config-treesitter", { clear = true }),
      callback = function(args)
        if highlight_elsewhere[args.match] then
          return
        end
        local lang = vim.treesitter.language.get_lang(args.match)
        if lang and pcall(vim.treesitter.start, args.buf, lang) then
          vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })
  end,
}
