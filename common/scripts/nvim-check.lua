-- Language check for the Neovim config, run by scripts/nvim-check.sh.
--
--   nvim -l nvim-check.lua --list          prints the case names
--   CASE=<name> nvim --headless -c "luafile nvim-check.lua"
--       builds a throwaway project for <name>, opens its main file with the
--       real config, waits for the expected language servers, formats the
--       buffer and prints one result line (exit code 0 = pass).

-- lsp: servers that must attach · fmt: true = formatting must succeed
-- ts: false where highlighting is deliberately not treesitter's (vimtex) or
-- there is no parser (Lean uses lean.nvim's own syntax)
local cases = {
  { name = "lua", file = "a.lua", text = "local x = 1\nprint(x)\n", lsp = { "lua_ls" }, fmt = true },
  {
    name = "python",
    file = "a.py",
    text = "import os\nx=1\nprint(os.name, x)\n",
    lsp = { "basedpyright", "ruff" },
    fmt = true,
  },
  {
    name = "haskell",
    file = "Main.hs",
    text = "main :: IO ()\nmain = print 1\n",
    lsp = { "hls" },
    fmt = true,
  },
  {
    name = "elixir",
    file = "lib/a.ex",
    text = "defmodule A do\n  def f, do: 1\nend\n",
    files = {
      ["mix.exs"] = 'defmodule A.MixProject do\n  use Mix.Project\n  def project, do: [app: :a, version: "0.1.0"]\nend\n',
      [".tool-versions"] = "erlang 27.3.4.3\nelixir 1.17.3-otp-27\n",
    },
    lsp = { "elixirls" },
    fmt = true,
  },
  {
    name = "java",
    file = "src/main/java/A.java",
    text = "public class A {\n  public static void main(String[] a) {}\n}\n",
    files = {
      ["pom.xml"] = "<project><modelVersion>4.0.0</modelVersion><groupId>a</groupId><artifactId>a</artifactId><version>1</version></project>\n",
    },
    lsp = { "jdtls" },
    fmt = true,
  },
  {
    name = "javascript",
    file = "a.js",
    text = "const x = {a:1}\nconsole.log(x)\n",
    lsp = { "vtsls" },
    fmt = true,
  },
  {
    name = "typescript",
    file = "a.ts",
    text = "const x: number = 1\nconsole.log(x)\n",
    files = { ["package.json"] = '{ "name": "a" }\n', ["tsconfig.json"] = "{}\n" },
    lsp = { "vtsls" },
    fmt = true,
  },
  { name = "html", file = "a.html", text = "<p>hi</p>\n", lsp = { "html" }, fmt = true },
  { name = "css", file = "a.css", text = "a{color:red}\n", lsp = { "cssls" }, fmt = true },
  {
    name = "latex",
    file = "a.tex",
    text = "\\documentclass{article}\n\\begin{document}\nhi\n\\end{document}\n",
    lsp = { "texlab", "ltex_plus" },
    fmt = true,
    ts = false,
  },
  { name = "markdown", file = "a.md", text = "# Hi\n\ntext\n", lsp = { "marksman" }, fmt = true },
  {
    name = "rust",
    file = "src/main.rs",
    text = 'fn main() { println!("hi"); }\n',
    files = { ["Cargo.toml"] = '[package]\nname = "a"\nversion = "0.1.0"\nedition = "2024"\n' },
    lsp = { "rust_analyzer" },
    fmt = true,
  },
  {
    name = "go",
    file = "main.go",
    text = 'package main\nimport "fmt"\nfunc main() { fmt.Println("hi") }\n',
    files = { ["go.mod"] = "module a\n\ngo 1.22\n" },
    lsp = { "gopls" },
    fmt = true,
  },
  {
    name = "sql",
    file = "a.sql",
    text = "select 1;\n",
    files = { ["postgres-language-server.jsonc"] = "{}\n" },
    lsp = { "postgres_lsp" },
    fmt = true,
  },
  {
    name = "bash",
    file = "a.sh",
    text = "#!/usr/bin/env bash\nif true; then\necho hi\nfi\n",
    lsp = { "bashls" },
    fmt = true,
  },
  { name = "json", file = "package.json", text = '{"name":"a"}\n', lsp = { "jsonls" }, fmt = true },
  { name = "yaml", file = "a.yaml", text = "a:   1\n", lsp = { "yamlls" }, fmt = true },
  { name = "toml", file = "a.toml", text = "a =   1\n", lsp = { "taplo" }, fmt = true },
  { name = "ocaml", file = "a.ml", text = "let x = 1\n", lsp = { "ocamllsp" }, fmt = false },
  {
    name = "lean",
    file = "A.lean",
    text = "theorem t : 1 + 1 = 2 := rfl\n",
    files = { ["lean-toolchain"] = "leanprover/lean4:stable\n" },
    lsp = { "leanls" },
    fmt = false,
    ts = false,
  },
}

if arg and arg[1] == "--list" then
  for _, c in ipairs(cases) do
    io.stdout:write(c.name, "\n")
  end
  return
end

local case
for _, c in ipairs(cases) do
  if c.name == os.getenv("CASE") then
    case = c
  end
end
assert(case, "unknown CASE")

local function finish(ok, detail)
  io.stdout:write(("%s %-11s %s\n"):format(ok and "ok  " or "FAIL", case.name, detail))
  io.stdout:flush()
  -- Do not wait for servers to shut down cleanly: a stuck one would hang the exit
  for _, client in ipairs(vim.lsp.get_clients()) do
    client:stop(true)
  end
  -- os.exit skips nvim's own cleanup of its temp dir, which holds the project
  vim.fn.delete(vim.fs.dirname(vim.fn.tempname()), "rf")
  os.exit(ok and 0 or 1)
end

-- Servers that ask a question (window/showMessageRequest) would block headless
-- nvim on a prompt: answer nothing and report the question as a failure.
local server_questions = {}
vim.lsp.handlers["window/showMessageRequest"] = function(_, params, ctx)
  local client = vim.lsp.get_client_by_id(ctx.client_id)
  server_questions[#server_questions + 1] = (client and client.name or "?") .. ": " .. params.message
  return vim.NIL
end

-- Throwaway project
local dir = vim.fn.tempname()
local function write(rel, text)
  local path = dir .. "/" .. rel
  vim.fn.mkdir(vim.fs.dirname(path), "p")
  local f = assert(io.open(path, "w"))
  f:write(text)
  f:close()
end
for rel, text in pairs(case.files or {}) do
  write(rel, text)
end
write(case.file, case.text)
vim.fn.chdir(dir)
vim.cmd.edit(case.file)

local buf = vim.api.nvim_get_current_buf()
local timeout = tonumber(os.getenv("TIMEOUT") or "90") * 1000

local function attached()
  local names = {}
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
    if client.initialized and not client:is_stopped() then
      names[client.name] = true
    end
  end
  return names
end

local all = vim.wait(timeout, function()
  local names = attached()
  for _, want in ipairs(case.lsp) do
    if not names[want] then
      return false
    end
  end
  return true
end, 200)

if #server_questions > 0 then
  return finish(false, "server asked: " .. server_questions[1]:gsub("\n", " "):sub(1, 160))
end

local got = vim.tbl_keys(attached())
table.sort(got)
if not all then
  return finish(false, ("lsp: want %s, got [%s]"):format(table.concat(case.lsp, ","), table.concat(got, ",")))
end

local detail = "lsp=" .. table.concat(got, ",")

if case.ts ~= false then
  if not vim.treesitter.highlighter.active[buf] then
    return finish(false, detail .. " · no treesitter highlighting")
  end
  detail = detail .. " · ts"
end

if case.fmt then
  -- Some servers (jdtls) register formatting only after importing the project
  vim.wait(60000, function()
    if #require("conform").list_formatters_to_run(buf) > 0 then
      return true
    end
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
      if client:supports_method("textDocument/formatting", buf) then
        return true
      end
    end
    return false
  end, 200)
  local done, fmt_err
  require("conform").format({ bufnr = buf, async = true, timeout_ms = 20000, lsp_format = "fallback" }, function(err)
    done, fmt_err = true, err
  end)
  vim.wait(25000, function()
    return done
  end, 100)
  if not done or fmt_err then
    return finish(false, detail .. " · format: " .. tostring(fmt_err or "timeout"))
  end
  local names = vim.tbl_map(function(f)
    return f.name
  end, require("conform").list_formatters_to_run(buf))
  detail = detail .. " · fmt=" .. (#names > 0 and table.concat(names, ",") or "lsp")
end

-- Any error message printed while opening/formatting is a failure
local messages = vim.api.nvim_exec2("messages", { output = true }).output
for line in messages:gmatch("[^\n]+") do
  if line:match("^E%d+:") or line:match("[Ee]rror") then
    return finish(false, detail .. " · message: " .. line:sub(1, 120))
  end
end

finish(true, detail)
