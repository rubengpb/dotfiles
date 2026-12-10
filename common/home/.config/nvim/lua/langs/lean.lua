-- Lean 4: lean.nvim starts the server itself (`lake serve`, through elan), shows
-- the goals in the infoview and expands unicode abbreviations (\a → α).
-- Open files from inside the Lake project so its toolchain and dependencies are
-- used. Maps under \ (\i toggles the infoview); `:h lean.nvim`.
return {
  plugins = {
    {
      "Julian/lean.nvim",
      event = { "BufReadPre *.lean", "BufNewFile *.lean" },
      dependencies = { "nvim-telescope/telescope.nvim" }, -- Lean-specific pickers
      init = function()
        ---@type lean.Config
        vim.g.lean_config = { mappings = true }
      end,
    },
  },
}
