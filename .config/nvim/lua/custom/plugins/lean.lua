-- Lean 4: language server (`lake serve` from elan), infoview with the goals and
-- unicode abbreviations (\a → α). Open files from inside the Lake project so the
-- project's toolchain (lean-toolchain) and dependencies are used.
-- Maps live under <localleader> (\): \i toggles the infoview (`:h lean.nvim`).
return {
  "Julian/lean.nvim",
  event = { "BufReadPre *.lean", "BufNewFile *.lean" },
  dependencies = {
    "nvim-telescope/telescope.nvim", -- Lean-specific pickers
  },
  init = function()
    ---@type lean.Config
    vim.g.lean_config = {
      mappings = true,
    }
  end,
}
