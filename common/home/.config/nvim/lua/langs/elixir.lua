-- Elixir: elixir-ls (also formats with `mix format`).
return {
  parsers = { "elixir", "heex", "eex" },
  servers = {
    elixirls = {
      -- elixir-ls runs `elixir` through asdf, which has no global version on
      -- purpose (each project pins it in .tool-versions): outside a Mix project it
      -- can only crash, so attach only below a mix.exs (the umbrella root if any).
      root_dir = function(bufnr, on_dir)
        local fname = vim.api.nvim_buf_get_name(bufnr)
        local found = vim.fs.find({ "mix.exs" }, { upward = true, limit = 2, path = fname })
        if #found > 0 then
          on_dir(vim.fs.dirname(found[#found]))
        end
      end,
    },
  },
  mason = { "elixir-ls" },
}
