#!/usr/bin/env bash
# The checks this repository makes on its own tree, on every pull request,
# because it is public: carried over from gpicart/gleaming-crystal.
#
#   tools/public_check.sh [--no-release] [<repository>]    (default: this one)
#
# What is checked is the files git would commit: the tracked ones and the
# untracked ones not ignored (git ls-files --cached --others
# --exclude-standard).  An ignored file (.upstream/, dist/, a ROM) is the
# developer's own and never seen.
#
# It fails (exit 1) on a finding:
#   * the English scan (tools/english_scan.py, with the tree's own
#     tools/english_allow.txt): everything here is in English;
#   * the author's nickname, as a whole word in any case: the public name
#     is gpicart;
#   * a ROM, save, state, cartridge or extracted data by path;
#   * a file over 1 MiB;
#   * tools/release.sh not building every mod's zip: the released ones by
#     the plain build, the development-only ones (the debug menu) by --dev
#     and never by the plain build.  --no-release skips it.
set -euo pipefail
TOOLS="$(cd "$(dirname "$0")" && pwd)"
RELEASE=1
if [ "${1:-}" = "--no-release" ]; then RELEASE=0; shift; fi
REPO="${1:-$TOOLS/..}"
REPO="$(cd "$REPO" && git rev-parse --show-toplevel)"
cd "$REPO"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
TREE="$WORK/tree"
mkdir -p "$TREE"
# A tracked file deleted in the working tree is listed but gone: skipped.
git ls-files -z --cached --others --exclude-standard \
  | python3 -I -c 'import os, sys
names = sorted(set(n for n in sys.stdin.buffer.read().split(b"\0") if n and os.path.isfile(n)))
sys.stdout.buffer.write(b"\0".join(names))' \
  | tar -c --null -T - -f - | tar -x -C "$TREE"
echo "checking $(find "$TREE" -type f | wc -l) files of $REPO"

FAIL=0
echo "== English"
ALLOW="$TREE/tools/english_allow.txt"
[ -f "$ALLOW" ] || ALLOW="$TOOLS/english_allow.txt"
python3 -I "$TOOLS/english_scan.py" --allow "$ALLOW" "$TREE" || FAIL=1

echo "== The author's nickname (the public name is gpicart)"
NICK="ca""pi"  # split, so this line does not match itself
nick="$(cd "$TREE" && grep -rnIiw "$NICK" . | sed 's|^\./||' || true)"
if [ -n "$nick" ]; then echo "$nick"; FAIL=1; else echo "none"; fi

echo "== ROMs, saves and extracted data by path"
DATA='\.(gb|gbc|gba|sgb|sav|srm|sgm|state|ss[0-9]|g1rcart)$|(^|/)(baseroms|data/generated|mod_cache)/'
hits="$(cd "$TREE" && find . -type f | sed 's|^\./||' | awk -v re="$DATA" 'tolower($0) ~ re')"
if [ -n "$hits" ]; then echo "$hits"; FAIL=1; else echo "none"; fi

echo "== Files over 1 MiB"
big="$(cd "$TREE" && find . -type f -size +1024k | sed 's|^\./||')"
if [ -n "$big" ]; then echo "$big"; FAIL=1; else echo "none"; fi

echo "== tools/release.sh"
if [ "$RELEASE" = 1 ] && [ ! -x tools/release.sh ]; then
  echo "skipped (no tools/release.sh yet)"
elif [ "$RELEASE" = 1 ]; then
  if tools/release.sh --github "$WORK/dist" >"$WORK/release.log" 2>&1 \
      && tools/release.sh --dev "$WORK/dev" >>"$WORK/release.log" 2>&1; then
    missing=""
    for m in */manifest.json; do
      id="$(basename "$(dirname "$m")")"
      ls "$WORK/dist/$id"-*.zip >/dev/null 2>&1 || ls "$WORK/dev/$id"-*.zip >/dev/null 2>&1 \
        || missing="$missing $id"
    done
    leaked=""
    for z in "$WORK"/dev/*.zip; do
      [ -e "$z" ] || continue
      id="$(basename "$z" | sed 's/-[0-9][^-]*\.zip$//')"
      ls "$WORK/dist/$id"-*.zip >/dev/null 2>&1 && leaked="$leaked $id"
    done
    if [ -n "$missing" ]; then echo "no zip for:$missing"; FAIL=1
    elif [ -n "$leaked" ]; then echo "development-only mod in the Release:$leaked"; FAIL=1
    else echo "ok: $(cd "$WORK/dist" && ls *.zip | tr '\n' ' ')+ dev: $(cd "$WORK/dev" && ls *.zip | tr '\n' ' ')"; fi
  else
    echo "release.sh failed:"; tail -20 "$WORK/release.log"; FAIL=1
  fi
else
  echo "skipped (--no-release)"
fi

if [ "$FAIL" = 1 ]; then
  echo "public_check: FAILED" >&2
  exit 1
fi
echo "public_check: ok"
