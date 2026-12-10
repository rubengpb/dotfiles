-- Rust: rust-analyzer and rustfmt from rustup (`rustup component add …`),
-- clippy as the on-save check.
return {
  parsers = { "rust" },
  servers = {
    rust_analyzer = {
      settings = {
        ["rust-analyzer"] = { check = { command = "clippy" } },
      },
    },
  },
  formatters = { rust = { "rustfmt" } },
}
