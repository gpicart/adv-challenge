#!/usr/bin/env bash
# Runs the mod's tests (adv_challenge/tests/*_test.lua) on LuaJIT, from the
# repository's root.  They need no ROM; a suite that reads the engine takes
# gen1recomp's modules from the pinned, unmodified checkout in .upstream/
# (tools/upstream.sh).
#
#   scripts/test.sh                   every suite
#   scripts/test.sh <file>...         only these
#
# LUA overrides the interpreter (luajit by default).  ENGINE overrides the
# gen1recomp checkout (.upstream by default).
set -uo pipefail
cd "$(dirname "$0")/.."
LUA=${LUA:-luajit}
export ENGINE=${ENGINE:-.upstream}
command -v "$LUA" >/dev/null 2>&1 || { echo "no lua interpreter '$LUA' (set LUA=...)" >&2; exit 2; }
[ -f "$ENGINE/src/core/game3/battle/types.lua" ] \
  || { echo "no gen1recomp checkout in $ENGINE: run tools/upstream.sh first" >&2; exit 2; }

if [ "$#" -gt 0 ]; then
  suites=("$@")
else
  mapfile -t suites < <(ls ./*/tests/*_test.lua 2>/dev/null | sed 's|^\./||' | sort)
fi
pass=0; fail=0; failed=()
for s in "${suites[@]}"; do
  if out="$("$LUA" "$s" 2>&1)"; then
    pass=$((pass + 1)); echo "ok   $s"
  else
    fail=$((fail + 1)); failed+=("$s"); echo "FAIL $s"; echo "$out" | sed 's/^/     /'
  fi
done
echo "$pass/$((pass + fail)) suites passed"
[ "$fail" = 0 ] || { printf 'failed: %s\n' "${failed[@]}"; exit 1; }
