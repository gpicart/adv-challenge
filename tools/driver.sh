#!/usr/bin/env bash
# Runs a game driver: unmodified gen1recomp (.upstream/, see tools/upstream.sh)
# boots a Gen 3 game headless with this repository's mod installed, and the
# driver (a Lua file returning function(game), run a frame at a time by the
# engine's POKEPORT_DRIVER) plays and checks.
#
#   tools/driver.sh <driver.lua> [<extra mod folder>...]
#
# The mod's folder (every top-level folder holding a manifest.json) is copied
# into .upstream/mods/ for the run and taken out after it; extra folders
# (another mod, unpacked from its own Release, never committed here) are
# installed beside it the same way.  Shared as it is with gpicart/adv-challenge.
#
# Environment:
#   VERSION          the game to boot: emerald (default), firered,
#                    leafgreen, ruby or sapphire.  The driver reads it as
#                    os.getenv("ADV_DRIVER_VERSION").
#   EMERALD_ROM      the player's own Emerald ROM,
#   FIRERED_ROM      FireRed 1.1's,
#   LEAFGREEN_ROM    LeafGreen 1.1's,
#   RUBY_ROM         any English Ruby's,
#   SAPPHIRE_ROM     any English Sapphire's: the one for VERSION is imported into
#                    the identity below the first time.  Each game keeps its
#                    own import, so importing one never touches another's.
#   DRIVER_IDENTITY  the LOVE identity (save folder) the runs use
#                    (default adv-mods-drivers).
#   SHOT_DIR         where the driver writes screenshots (default
#                    /tmp/adv-mods-shots).
#   DRIVER_SPEED     logic steps per drawn frame (default 10).
#   DRIVER_MODS      only these of this repository's mods, a space list of
#                    ids (default all of them; "none" for none).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DIR="$ROOT/.upstream"
DRIVER="${1:?usage: tools/driver.sh <driver.lua> [<extra mod folder>...]}"
shift
DRIVER="$(cd "$(dirname "$DRIVER")" && pwd)/$(basename "$DRIVER")"
[ -d "$DIR/.git" ] || { echo "no .upstream checkout: run tools/upstream.sh first" >&2; exit 2; }

VERSION="${VERSION:-emerald}"
case "$VERSION" in
  emerald)   ROM_VAR=EMERALD_ROM;   GAME="Emerald" ;;
  firered)   ROM_VAR=FIRERED_ROM;   GAME="FireRed" ;;
  leafgreen) ROM_VAR=LEAFGREEN_ROM; GAME="LeafGreen" ;;
  ruby)      ROM_VAR=RUBY_ROM;      GAME="Ruby" ;;
  sapphire)  ROM_VAR=SAPPHIRE_ROM;  GAME="Sapphire" ;;
  *) echo "error: VERSION must be emerald, firered, leafgreen, ruby or sapphire (got \"$VERSION\")" >&2; exit 2 ;;
esac
ROM="${!ROM_VAR:-}"

IDENTITY="${DRIVER_IDENTITY:-adv-mods-drivers}"
export SDL_AUDIODRIVER="${SDL_AUDIODRIVER:-dummy}"
export POKEPORT_SPEED="${DRIVER_SPEED:-10}"
export POKEPORT_IDENTITY="$IDENTITY"
export SHOT_DIR="${SHOT_DIR:-/tmp/adv-mods-shots}"
export POKEPORT_SHOT_DIR="$SHOT_DIR"
export ADV_MODS_ROOT="$ROOT"
export ADV_DRIVER_VERSION="$VERSION"
mkdir -p "$SHOT_DIR"

installed=()
cleanup() {
  for d in "${installed[@]}"; do rm -rf "$DIR/mods/$d"; done
}
trap cleanup EXIT
install_mod() {
  local src="$1" id
  id="$(basename "$src")"
  if git -C "$DIR" ls-files --error-unmatch "mods/$id" >/dev/null 2>&1; then
    echo "error: mods/$id is one of gen1recomp's own folders" >&2; exit 2
  fi
  rm -rf "$DIR/mods/$id"
  mkdir -p "$DIR/mods/$id"
  (cd "$src" && tar -c --exclude=./tests .) | tar -x -C "$DIR/mods/$id"
  installed+=("$id")
}
for m in "$ROOT"/*/manifest.json; do
  [ -f "$m" ] || continue
  id="$(basename "$(dirname "$m")")"
  if [ -n "${DRIVER_MODS:-}" ] && [[ " $DRIVER_MODS " != *" $id "* ]]; then continue; fi
  install_mod "$(dirname "$m")"
done
for m in "$@"; do install_mod "$(cd "$m" && pwd)"; done
echo "mods installed for the run ($VERSION): ${installed[*]:-none}"

run_love() {
  local rc=0
  local xvfb=(xvfb-run -a -s "-screen 0 1280x960x24")
  command -v xvfb-run >/dev/null 2>&1 || xvfb=()
  (cd "$DIR" && "${xvfb[@]}" love . 2>&1) \
    | { grep -v -e '^ALSA lib' -e '^Could not open device' || true; } || rc=$?
  return "$rc"
}
SAVE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/love/$IDENTITY"
if [ ! -f "$SAVE_DIR/$VERSION/rom-cache.complete" ]; then
  [ -n "$ROM" ] || { echo "no $GAME import in $SAVE_DIR/$VERSION: set $ROM_VAR" >&2; exit 2; }
  [ -f "$ROM" ] || { echo "$ROM_VAR: no such file: $ROM" >&2; exit 2; }
  POKEPORT_VERSION="$VERSION" POKEPORT_IMPORT_ONLY=1 POKEPORT_IMPORT_ROM="$ROM" run_love
  # The importer names the game by the ROM's SHA-1, not by VERSION: another
  # game's ROM lands in that game's folder and leaves this one empty.
  [ -f "$SAVE_DIR/$VERSION/rom-cache.complete" ] || {
    echo "error: $ROM_VAR did not import as Pokemon $GAME (wrong ROM or revision?)" >&2; exit 2; }
fi
POKEPORT_VERSION="$VERSION" POKEPORT_DRIVER="$DRIVER" run_love
