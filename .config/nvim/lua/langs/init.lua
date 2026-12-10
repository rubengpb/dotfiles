-- Language support. Every other file in lua/langs/ describes one language and
-- returns a table with any of these fields (all optional):
--
--   parsers        treesitter parsers                 { "python" }
--   servers        LSP servers, merged over nvim-lspconfig's lsp/<name>.lua
--                  (a function value is called when the LSP is set up)
--                                                     { basedpyright = {} }
--   formatters     conform.nvim, by filetype          { python = { "ruff_format" } }
--   formatter_opts conform.nvim formatter overrides   { shfmt = { prepend_args = { "-i", "2" } } }
--   linters        nvim-lint, by filetype             { markdown = { "markdownlint" } }
--   mason          Mason packages to install          { "basedpyright", "ruff" }
--   plugins        extra lazy.nvim specs              { { "lervag/vimtex", … } }
--
-- Adding a language = adding a file. Tools tied to a compiler version come from
-- that toolchain's manager, never from Mason: rust-analyzer and rustfmt (rustup),
-- HLS (ghcup), Lean (elan), Elixir/Erlang (asdf).

local M = {}

local langs -- { { name = "python", spec = {...} }, ... } in alphabetical order

local function load()
  if langs then
    return langs
  end
  langs = {}
  local dir = vim.fn.stdpath("config") .. "/lua/langs"
  local names = {}
  for file, kind in vim.fs.dir(dir) do
    if kind == "file" and file:match("%.lua$") and file ~= "init.lua" then
      names[#names + 1] = file:sub(1, -5)
    end
  end
  table.sort(names)
  for _, name in ipairs(names) do
    langs[#langs + 1] = { name = name, spec = require("langs." .. name) }
  end
  return langs
end

--- Concatenation of a list field over every language, without duplicates.
---@param field "parsers"|"mason"|"plugins"
function M.list(field)
  local out, seen = {}, {}
  for _, lang in ipairs(load()) do
    for _, item in ipairs(lang.spec[field] or {}) do
      if not seen[item] then
        seen[item] = true
        out[#out + 1] = item
      end
    end
  end
  return out
end

--- Merge of a map field over every language. A key defined by two languages is a bug.
---@param field "servers"|"formatters"|"formatter_opts"|"linters"
function M.map(field)
  local out, owner = {}, {}
  for _, lang in ipairs(load()) do
    for key, value in pairs(lang.spec[field] or {}) do
      if owner[key] and owner[key] ~= lang.name then
        vim.notify(
          ("langs: %s.%s defined in both %s and %s"):format(field, key, owner[key], lang.name),
          vim.log.levels.WARN
        )
      end
      owner[key] = lang.name
      out[key] = value
    end
  end
  return out
end

return M
