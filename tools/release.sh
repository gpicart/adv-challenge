#!/usr/bin/env bash
# Builds the Release's files from the committed tree:
#   <out>/<id>-<version>.zip   the mod's folder, without its tests, with
#                              LICENSE.md, README.md and CHANGELOG.md
#   <out>/sha256sums.txt       the zip's sha256, as sha256sum writes it
#   <out>/index-listing/mods/gpicart@<id>/   (--github) the mod index's
#                              entry: docs/dev/index-listing/<id>/ plus the
#                              manifest's values
#
#   tools/release.sh [--github] [<out dir>]     (default: dist/)
#   tools/release.sh --dev [<out dir>]          the development-only mods'
#                                               zips alone (none here;
#                                               default: dist-dev/)
#
# The files come from HEAD (git archive, core.autocrlf off), so a Windows
# clone packs the same content.  Nothing is tagged, uploaded or published:
# docs/dev/releasing.md.
set -euo pipefail
cd "$(dirname "$0")/.."
MODE=plain
DEFAULT_OUT=dist
case "${1:-}" in
  --github) MODE=listing; shift ;;
  --dev) MODE=dev; DEFAULT_OUT=dist-dev; shift ;;
esac
OUT="${1:-$DEFAULT_OUT}"
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"
if [ -n "$(git status --porcelain)" ]; then
  echo "warning: uncommitted changes; the zip is built from HEAD without them" >&2
fi
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
git -c core.autocrlf=false archive --format=tar HEAD | tar -x -C "$WORK"
PYTHON="$(command -v python3 || command -v python)"
"$PYTHON" -I tools/release.py "$WORK" "$OUT" "$(git log -1 --format=%ct HEAD)" "$MODE"
echo "from $(git rev-parse HEAD)"
