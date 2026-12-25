-- The knock-out first (src/Finish.lua): run from the repository's root with
-- luajit adv_difficulty/tests/finish_test.lua.
package.path = "./?.lua;" .. package.path
local Finish = require("adv_difficulty.src.Finish")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- Moves by number: what they do to the player's Pokemon and their row.
local MOVES = {
  { damage = 60, effect = 0, accuracy = 100, priority = 0 }, -- 1 a plain attack
  { damage = 120, effect = 0, accuracy = 70, priority = 0 }, -- 2 a strong one that may miss
  { damage = 120, effect = 148, accuracy = 90, priority = 0 }, -- 3 Future Sight
  { damage = 120, effect = 170, accuracy = 100, priority = -3 }, -- 4 Focus Punch
  { damage = 100, effect = 151, accuracy = 100, priority = 0 }, -- 5 SolarBeam
  { damage = 0, effect = 1, accuracy = 75, priority = 0 }, -- 6 a status move
  { damage = 50, effect = 103, accuracy = 100, priority = 1 }, -- 7 Quick Attack
  { damage = 150, effect = 80, accuracy = 90, priority = 0 }, -- 8 Hyper Beam
  { damage = 120, effect = 0, accuracy = 50, priority = 0 }, -- 9 one that misses half
  { damage = 120, effect = 0, accuracy = 90, priority = 0 }, -- 10 a surer strong one
  { damage = 20, effect = 0, accuracy = 100, priority = 0 }, -- 11 a weak one
  { damage = 120, effect = 7, accuracy = 100, priority = 0 }, -- 12 Explosion
  { damage = 70, effect = 158, accuracy = 100, priority = 1 }, -- 13 Fake Out
  { damage = 120, effect = 0, accuracy = 100, priority = 0, later = true }, -- 14 Phantom Force
  { damage = 120, effect = 0, accuracy = 100, priority = 0, cost = 2 }, -- 15 Close Combat
  { damage = 120, effect = 0, accuracy = 100, priority = 0 }, -- 16 the same, no cost
}
local env = {
  damage = function(_, _, _, num) return MOVES[num].damage end,
  moveRow = function(num) return MOVES[num] end,
  speed = function(_, b) return b.speed or 10 end,
  notNow = function(move) return move.later or false end,
  firstTurn = function(b) return b.first end,
  status = function(b) return b.status end,
  weather = function(st) return st.weather end,
}
-- The scores of `moves` against a Pokemon with `left` HP.
local function rescore(moves, left, opts)
  opts = opts or {}
  local user = opts.user or { speed = 20 }
  user.mon = { hp = 50, moves = moves }
  local target = opts.target or {}
  target.mon = { hp = left }
  local out = opts.scores or { 100, 100, 100, 100 }
  Finish.apply(env, { player = target, weather = opts.weather, double = opts.double }, user, out, opts.bad)
  return out
end
local function first(moves, left, opts)
  local s, top = rescore(moves, left, opts), 1
  for slot = 2, 4 do if s[slot] > s[top] then top = slot end end
  return moves[top]
end

check(first({ 6, 1 }, 60, { scores = { 104, 100, 0, 0 } }) == 1, "a knock-out beats a status move")
check(first({ 3, 1 }, 60, { scores = { 104, 100, 0, 0 } }) == 1, "and Future Sight")
check(first({ 12, 1 }, 60, { scores = { 104, 100, 0, 0 } }) == 1, "and Explosion")
check(first({ 2, 10 }, 110) == 10, "the surest of two")
check(first({ 8, 10 }, 110) == 10, "the one with no cost")
check(first({ 14, 1 }, 60) == 1, "not a new move that lands later")
check(first({ 15, 16 }, 110) == 16, "a new move's cost counts")
check(first({ 1, 7 }, 50, { user = { speed = 5 } }) == 7, "the one that strikes first when slower")
check(first({ 9, 11 }, 110, { scores = { 100, 102, 0, 0 } }) == 11, "one that misses half is not sure")
check(first({ 11, 1 }, 60, { scores = { 100, 88, 0, 0 } }) == 11, "one the scripts call useless")
check(first({ 11, 1 }, 60, { scores = { 101, 100, 0, 0 }, target = { substituteHP = 10 } }) == 11,
  "a Substitute takes it")
check(first({ 13, 1 }, 60, { user = { speed = 5, first = true } }) == 13, "Fake Out on the first turn")
check(first({ 13, 1 }, 60, { user = { speed = 5 } }) == 1, "and not later")
check(first({ 11, 1 }, 60, { scores = { 101, 100, 0, 0 }, bad = { false, true } }) == 11, "a move it can't use")
check(first({ 11, 1 }, 60, { scores = { 101, 100, 0, 0 }, double = true }) == 11, "single battles only")

check(rescore({ 4, 1 }, 200)[1] == 90, "Focus Punch in the open")
check(rescore({ 4, 1 }, 200, { user = { substituteHP = 9 } })[1] == 100, "behind a Substitute")
check(rescore({ 4, 1 }, 200, { target = { status = "SLP" } })[1] == 100, "on a sleeping Pokemon")
check(first({ 4, 1 }, 60) == 1, "it is no sure knock-out in the open")
check(first({ 11, 4 }, 110, { target = { status = "SLP" } }) == 4, "and it is one on a sleeping Pokemon")

check(rescore({ 5, 1 }, 200)[1] == 90, "SolarBeam with another attack that does half")
check(rescore({ 5, 1 }, 200, { weather = "SUN" })[1] == 100, "in the sun")
check(rescore({ 5, 11 }, 200)[1] == 100, "when the other is weak")
check(first({ 5, 1 }, 60) == 1 and first({ 5, 11 }, 90, { weather = "SUN" }) == 5, "its knock-out needs the sun")

print(("%d checks, %d failures"):format(checks, failures))
os.exit(failures == 0 and 0 or 1)
