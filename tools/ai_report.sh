#!/usr/bin/env bash
# The trainer AI report (docs/dev/challenge-plan.md, "AI"): plays every
# single-battle trainer of a Gen 3 game against a stock team with
# tools/ai_audit.lua, on the real game through tools/driver.sh, once per
# TRAINER AI level, then prints tools/ai_report.py's numbers.  About a
# minute in the cloud per game and seed.
#
#   tools/ai_report.sh [--game emerald|ruby|sapphire|firered|leafgreen] [--ai game,improved,sharp]
#                      [--seed N] [--only CLASS] [--limit N]
#                      [--out FILE.tsv] [--base BEFORE.tsv]
#                      [--report-only FILE.tsv]
#
# --game         VERSION for tools/driver.sh (default emerald)
# --ai           TRAINER AI levels to run (default game,improved,sharp)
# --seed         DRIVER_SEED (default 1)
# --only         a Lua pattern on the trainer class name (LEADER, ...)
# --limit        at most this many trainers
# --out          where the TSV goes (default /tmp/ai_report.tsv)
# --base         a TSV from an earlier run: every number reads before -> after
# --report-only  skip the run, report FILE.tsv
#
# EMERALD_ROM, RUBY_ROM and the others as tools/driver.sh reads them
# (the first run of a game imports it).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
GAME=emerald AI=game,improved,sharp SEED=1 ONLY="" LIMIT="" OUT=/tmp/ai_report.tsv BASE="" RUN=1
while [ $# -gt 0 ]; do
  case "$1" in
    --game) GAME="$2"; shift 2 ;;
    --ai) AI="$2"; shift 2 ;;
    --seed) SEED="$2"; shift 2 ;;
    --only) ONLY="$2"; shift 2 ;;
    --limit) LIMIT="$2"; shift 2 ;;
    --out) OUT="$2"; shift 2 ;;
    --base) BASE="$2"; shift 2 ;;
    --report-only) OUT="$2"; RUN=0; shift 2 ;;
    -h|--help) sed -n 2,23p "$0"; exit 0 ;;
    *) echo "ai_report: unknown option $1" >&2; exit 2 ;;
  esac
done
if [ "$RUN" = 1 ]; then
  log="$(mktemp)"
  VERSION="$GAME" AUDIT_OUT="$OUT" AUDIT_AI="$AI" AUDIT_ONLY="$ONLY" AUDIT_LIMIT="$LIMIT" DRIVER_SEED="$SEED" \
    DRIVER_MODS="adv_difficulty adv_scaling adv_exp" "$ROOT/tools/driver.sh" "$ROOT/tools/ai_audit.lua" >"$log" 2>&1 || true
  grep -E "\[ai_audit\] (mods|trainers|stats|PASS|FAIL|ERROR)" "$log" || { tail -20 "$log"; rm -f "$log"; exit 1; }
  if ! grep -q "\[ai_audit\] PASS" "$log"; then rm -f "$log"; exit 1; fi
  rm -f "$log"
fi
args=("$OUT")
[ -n "$BASE" ] && args+=(--base "$BASE")
python3 "$ROOT/tools/ai_report.py" "${args[@]}"
