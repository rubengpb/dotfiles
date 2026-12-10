#!/usr/bin/env bash
# Check that every language in the Neovim config works: for each case in
# nvim-check.lua, open a throwaway project with the real config and verify that
# its language servers attach, treesitter highlights and formatting succeeds.
#   scripts/nvim-check.sh              all languages
#   scripts/nvim-check.sh rust go      only those
# TIMEOUT=<seconds> per language (default 90; the first run of jdtls/HLS is slow).
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
check="$here/nvim-check.lua"

if (($#)); then cases=("$@"); else mapfile -t cases < <(nvim -l "$check" --list); fi

failed=0
for c in "${cases[@]}"; do
  out=$(CASE="$c" nvim --headless -c "luafile $check" 2>/dev/null)
  status=$?
  printf '%s\n' "${out:-FAIL $c (nvim exited with $status and printed nothing)}"
  ((status == 0)) || failed=$((failed + 1))
done

echo
if ((failed)); then
  echo "$failed of ${#cases[@]} languages failed"
  exit 1
fi
echo "all ${#cases[@]} languages ok"
