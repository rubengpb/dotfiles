# language toolchains: ghcup (haskell); with --extras: asdf (erlang/elixir), rustup (rust), opam (ocaml)

zshrc_before="$(zshrc_snapshot)"

# asdf (packages/asdf-extras.txt, with --extras): pinned to the 0.14 shell
# version that .zshrc sources (asdf.sh). Without entries to install, asdf
# itself is not cloned either.
# Read the whole list first: in a `while read` loop, asdf install would eat
# the remaining lines from stdin and only the first entry would be installed.
mapfile -t entries < <(packages asdf)
if ((${#entries[@]})) && [[ ! -f "$HOME/.asdf/asdf.sh" ]]; then
  run git clone https://github.com/asdf-vm/asdf.git "$HOME/.asdf" --branch v0.14.0
fi
if ((${#entries[@]})) && [[ -f "$HOME/.asdf/asdf.sh" ]]; then
  # shellcheck source=/dev/null
  source "$HOME/.asdf/asdf.sh"
  for entry in "${entries[@]}"; do
    read -r plugin version <<<"$entry"
    asdf plugin list 2>/dev/null | grep -qx "$plugin" || run asdf plugin add "$plugin"
    if asdf list "$plugin" 2>/dev/null | tr -d ' *' | grep -qx "$version"; then
      ok "$plugin $version"
    else
      log "building $plugin $version (erlang takes a while)"
      run asdf install "$plugin" "$version"
    fi
  done
fi

# ghcup: non-interactive mode does not touch the shell rc unless asked to.
if [[ -x "$HOME/.ghcup/bin/ghcup" ]]; then
  ok ghcup
else
  run_installer https://get-ghcup.haskell.org env BOOTSTRAP_HASKELL_NONINTERACTIVE=1 sh
fi

# rustup comes from dnf-extras.txt; .zshrc sources ~/.cargo/env.
if have rustup-init; then
  if [[ -x "$HOME/.cargo/bin/rustup" ]]; then ok rustup; else run rustup-init -y --no-modify-path -c rust-analyzer; fi
fi

# jdtls (Java language server for nvim) from Eclipse's milestones, not Mason:
# Mason's registry pins a snapshot URL that Eclipse deletes after a few weeks.
# Bump the version with its timestamp and sha256 from
# https://download.eclipse.org/jdtls/milestones/<version>/
jdtls_version=1.64.0-202612071418
jdtls_sha256=3621cbc4649c676873676bfde8bcf07bf3ed08da19e04bd98ab8aff5debdf6fd
jdtls_dir="$HOME/.local/share/jdtls"
if have javac; then
  if [[ -f "$jdtls_dir/.version" && "$(<"$jdtls_dir/.version")" == "$jdtls_version" ]]; then
    ok "jdtls $jdtls_version"
  else
    log "installing jdtls $jdtls_version"
    run_sh "tmp=\$(mktemp) && trap 'rm -f \$tmp' EXIT \
      && curl --proto '=https' --tlsv1.2 -fsSL -o \"\$tmp\" \
         https://download.eclipse.org/jdtls/milestones/${jdtls_version%-*}/jdt-language-server-$jdtls_version.tar.gz \
      && echo '$jdtls_sha256  '\"\$tmp\" | sha256sum -c --quiet \
      && rm -rf '$jdtls_dir' && mkdir -p '$jdtls_dir' && tar -xzf \"\$tmp\" -C '$jdtls_dir' \
      && echo '$jdtls_version' > '$jdtls_dir/.version' \
      && mkdir -p '$HOME/.local/bin' && ln -sf '$jdtls_dir/bin/jdtls' '$HOME/.local/bin/jdtls'"
  fi
fi

# opam comes from dnf-extras.txt; .zshrc already loads opam-init when present.
if have opam; then
  if [[ -d "$HOME/.opam" ]]; then ok opam; else run opam init -y --no-setup; fi
fi

check_zshrc_untouched "$zshrc_before"
