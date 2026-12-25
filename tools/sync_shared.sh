#!/usr/bin/env bash
# Copies shared/*.lua to the mods that use them, as <mod>/src/shared/*.lua.
# The source is shared/: change a file there, run this, commit both.
# shared/tests/sync_test.lua fails when a copy differs.
#
#   tools/sync_shared.sh                      bring every copy up to date
#   tools/sync_shared.sh <mod> <File>...      give <mod> those files too
#                                             (names without .lua)
set -euo pipefail
cd "$(dirname "$0")/.."
if [ "$#" -gt 0 ]; then
  mod="$1"; shift
  [ -f "$mod/manifest.json" ] || { echo "no mod $mod" >&2; exit 2; }
  mkdir -p "$mod/src/shared"
  for name in "$@"; do cp "shared/$name.lua" "$mod/src/shared/$name.lua"; done
fi
for copy in */src/shared/*.lua; do
  source="shared/$(basename "$copy")"
  [ -f "$source" ] || { echo "$copy has no source in shared/" >&2; exit 1; }
  cmp -s "$source" "$copy" || { cp "$source" "$copy"; echo "updated $copy"; }
done
