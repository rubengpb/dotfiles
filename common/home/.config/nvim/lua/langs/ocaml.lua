-- OCaml: ocaml-lsp, ocamlformat (only formats projects with an .ocamlformat file).
return {
  parsers = { "ocaml", "ocaml_interface" },
  servers = { ocamllsp = {} },
  formatters = { ocaml = { "ocamlformat" } },
  mason = { "ocaml-lsp", "ocamlformat" },
}
