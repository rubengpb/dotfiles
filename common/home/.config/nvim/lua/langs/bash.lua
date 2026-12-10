-- Bash/sh: bash-language-server (runs shellcheck, from dnf), shfmt.
return {
  parsers = { "bash" },
  servers = { bashls = {} },
  formatters = { sh = { "shfmt" }, bash = { "shfmt" } },
  formatter_opts = {
    -- Style of setup/: 2 spaces, indented case branches. An .editorconfig wins.
    shfmt = { prepend_args = { "-i", "2", "-ci" } },
  },
  mason = { "bash-language-server", "shfmt" },
}
