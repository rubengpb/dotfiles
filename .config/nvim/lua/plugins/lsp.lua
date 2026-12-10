-- LSP: servers come from lua/langs/*.lua (`servers`), installed by Mason
-- (`mason`) or by their toolchain. Keymaps are the same in every language.

-- Buffer-local keymaps and extras for any attached server
local function on_attach(event)
  local buf = event.buf
  local client = vim.lsp.get_client_by_id(event.data.client_id)
  local telescope = require("telescope.builtin")

  local function map(keys, func, desc, mode)
    vim.keymap.set(mode or "n", keys, func, { buffer = buf, desc = "LSP: " .. desc })
  end

  map("grd", telescope.lsp_definitions, "[G]oto [D]efinition")
  map("grr", telescope.lsp_references, "[G]oto [R]eferences")
  map("gri", telescope.lsp_implementations, "[G]oto [I]mplementation")
  map("grt", telescope.lsp_type_definitions, "[G]oto [T]ype definition")
  map("grD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
  map("grn", vim.lsp.buf.rename, "[R]e[n]ame")
  map("gra", vim.lsp.buf.code_action, "Code [A]ction", { "n", "x" })
  map("gO", telescope.lsp_document_symbols, "Document symbols")
  map("gW", telescope.lsp_dynamic_workspace_symbols, "Workspace symbols")

  if not client then
    return
  end

  -- Highlight other uses of the word under the cursor
  if client:supports_method("textDocument/documentHighlight", buf) then
    local hl = vim.api.nvim_create_augroup("config-lsp-highlight", { clear = false })
    vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
      buffer = buf,
      group = hl,
      callback = vim.lsp.buf.document_highlight,
    })
    vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
      buffer = buf,
      group = hl,
      callback = vim.lsp.buf.clear_references,
    })
    vim.api.nvim_create_autocmd("LspDetach", {
      buffer = buf,
      group = hl,
      callback = function()
        vim.lsp.buf.clear_references()
        vim.api.nvim_clear_autocmds({ group = hl, buffer = buf })
      end,
    })
  end

  if client:supports_method("textDocument/inlayHint", buf) then
    map("<leader>th", function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = buf }))
    end, "[T]oggle inlay [H]ints")
  end
end

return {
  "neovim/nvim-lspconfig", -- default server configs (lsp/<name>.lua)
  dependencies = {
    { "mason-org/mason.nvim", opts = {} },
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    { "j-hui/fidget.nvim", opts = {} }, -- LSP progress
    "saghen/blink.cmp", -- broadcasts its completion capabilities to every server
  },
  config = function()
    local langs = require("langs")

    vim.api.nvim_create_autocmd("LspAttach", {
      group = vim.api.nvim_create_augroup("config-lsp-attach", { clear = true }),
      callback = on_attach,
    })

    vim.diagnostic.config({
      severity_sort = true,
      float = { border = "rounded", source = "if_many" },
      underline = { severity = vim.diagnostic.severity.ERROR },
      signs = vim.g.have_nerd_font and {
        text = {
          [vim.diagnostic.severity.ERROR] = "󰅚 ",
          [vim.diagnostic.severity.WARN] = "󰀪 ",
          [vim.diagnostic.severity.INFO] = "󰋽 ",
          [vim.diagnostic.severity.HINT] = "󰌶 ",
        },
      } or {},
      virtual_text = { source = "if_many", spacing = 2 },
    })

    -- Missing tools are installed in the background; a server whose binary is
    -- still being installed starts the next time a file of its language is opened.
    require("mason-tool-installer").setup({ ensure_installed = langs.list("mason") })

    -- Only the servers declared in lua/langs/ are enabled
    local servers = langs.map("servers")
    for name, config in pairs(servers) do
      if type(config) == "function" then
        config = config()
      end
      vim.lsp.config(name, config)
    end
    vim.lsp.enable(vim.tbl_keys(servers))
  end,
}
