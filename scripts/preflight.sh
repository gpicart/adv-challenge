#!/usr/bin/env bash
# Every check the CI makes on a pull request, run locally against the
# newest main, in one command: what to run before opening a pull request
# and again before asking for it to be merged.
#
#   scripts/preflight.sh [--no-merge] [--title <text>] [--body-file <file> | --pr <number>]
#
# In order, stopping at the first failure:
#   1. LuaJIT and luacheck are there; on a Debian/Ubuntu machine without
#      them it installs them with apt (the CI's own packages).
#   2. main is fetched and merged into the branch (never rebased: the
#      branch's history stays as it is), so the checks see what the merge
#      will be, not what main was when the branch started.  --no-merge only
#      reports how far behind main the branch is, and stops if it is.
#   3. tools/upstream.sh, then luacheck over the whole tree (.luacheckrc).
#   4. scripts/test.sh: every suite.
#   5. tools/public_check.sh.
#   6. tools/identity_check.sh origin/main..HEAD, with the pull request's
#      title and body when given: --title and --body-file for one not yet
#      opened, --pr <number> to read an open one from GitHub (gh).
#
# Exit 0 when everything passes; otherwise the failing step's exit code.
set -uo pipefail
cd "$(dirname "$0")/.."

MERGE=1 TITLE="" BODY="" BODY_SET=0 PR=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    --no-merge) MERGE=0 ;;
    --title) TITLE="${2:?--title needs a text}"; shift ;;
    --body-file) BODY="$(cat "${2:?--body-file needs a file}")" || exit 2; BODY_SET=1; shift ;;
    --pr) PR="${2:?--pr needs a number}"; shift ;;
    -h|--help) sed -n '2,26p' "$0"; exit 0 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
  shift
done

step() { printf '\n== %s\n' "$*"; }
fail() { printf '\npreflight FAILED at: %s\n' "$1" >&2; exit "${2:-1}"; }

step "tools"
missing=()
command -v luajit >/dev/null 2>&1 || missing+=(luajit)
command -v luacheck >/dev/null 2>&1 || missing+=(lua-check)
if [ "${#missing[@]}" -gt 0 ]; then
  command -v apt-get >/dev/null 2>&1 \
    || fail "install ${missing[*]} (no apt-get here)" 2
  SUDO=""; [ "$(id -u)" = 0 ] || SUDO=sudo
  echo "installing ${missing[*]}"
  { $SUDO apt-get update -qq && $SUDO apt-get install -y -qq "${missing[@]}"; } >/dev/null \
    || fail "apt-get install ${missing[*]}" 2
fi
echo "luajit and luacheck present"

step "the branch against the newest main"
git fetch -q origin main || fail "git fetch origin main" 2
behind="$(git rev-list --count HEAD..origin/main)"
if [ "$behind" = 0 ]; then
  echo "up to date with origin/main"
elif [ "$MERGE" = 0 ]; then
  fail "$behind commit(s) behind origin/main (run without --no-merge to merge it)"
else
  git diff --quiet && git diff --cached --quiet \
    || fail "uncommitted changes: commit or stash them before merging main" 2
  echo "merging $behind commit(s) of origin/main"
  git merge --no-edit -q origin/main \
    || fail "merging origin/main: resolve the conflicts, commit, and run again"
fi

step "gen1recomp at the pinned commit"
tools/upstream.sh >/dev/null || fail "tools/upstream.sh" 2

step "luacheck"
luacheck . -q || fail "luacheck"

step "every suite"
# Braces: a bare `|| true` would run on a failing suite and reset PIPESTATUS.
scripts/test.sh | { grep -v '^ok ' || true; }
[ "${PIPESTATUS[0]}" = 0 ] || fail "scripts/test.sh"

step "the public tree"
tools/public_check.sh || fail "tools/public_check.sh"

step "identity"
if [ -n "$PR" ]; then
  command -v gh >/dev/null 2>&1 || fail "--pr needs gh" 2
  repo="$(git remote get-url origin | sed -E 's#(\.git)?$##; s#^.*github\.com[:/]##')"
  TITLE="$(gh api "repos/$repo/pulls/$PR" --jq .title)" || fail "reading pull request #$PR" 2
  BODY="$(gh api "repos/$repo/pulls/$PR" --jq .body)" || fail "reading pull request #$PR" 2
  BODY_SET=1
fi
if [ -n "$TITLE" ] || [ "$BODY_SET" = 1 ]; then
  PR_TITLE="$TITLE" PR_BODY="$BODY" tools/identity_check.sh origin/main..HEAD || fail "identity (commits, title or body)"
else
  echo "WARNING: no --title/--body-file/--pr: only the commits are checked, and the"
  echo "pull request's body is where most identity failures come from."
  tools/identity_check.sh origin/main..HEAD || fail "identity (commits)"
fi

printf '\npreflight passed: the CI will see what this run saw, unless main moves again.\n'
