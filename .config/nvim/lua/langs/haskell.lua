-- Haskell: HLS from ghcup (it must match the project's GHC: `ghcup tui`).
-- HLS also formats (ormolu) and runs hlint.
return {
  parsers = { "haskell" },
  servers = { hls = {} },
}
