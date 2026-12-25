-- Moves that would do nothing (src/Spent.lua): run from the repository's
-- root with luajit adv_difficulty/tests/spent_test.lua.
package.path = "./?.lua;" .. package.path
local Spent = require("adv_difficulty.src.Spent")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- A move's number is its effect here, but for attacks of a type: 1000 + type.
local env = {
  effect = function(num) return num < 1000 and num or 0 end,
  type = function(num) return num >= 1000 and num - 1000 or 0 end,
  moves = function(b) return b.mon.moves end,
  shownMoves = function(st) return st.shown or {} end,
  lastMove = function(b) return b.last or 0 end,
  status = function(b) return b.mon.status end,
  leftovers = function(b) return b.leftovers end,
  terrainType = function() return 12 end,
}
local E = Spent.EFFECT
-- The score of a move after the rules, from 100.
local function score(effect, user, target, st, extra)
  user, target, st = user or {}, target or {}, st or {}
  user.mon = { moves = extra or { effect, 1000 } }
  user.type1 = user.type1 or 0
  target.mon = { status = target.status }
  st.player, st.enemySide, st.playerSide = target, st.enemySide or {}, st.playerSide or {}
  local out = { 100, 100, 0, 0 }
  Spent.apply(env, st, user, out, st.bad)
  check(st.bad or out[2] == 100, "the attack beside it keeps its score")
  return out[1]
end

check(score(E.YAWN) == 100 and score(E.YAWN, nil, { expYawnTurns = 1 }) == 0, "Yawn on a drowsy one")
check(score(E.YAWN, nil, { status = "PAR" }) == 0, "Yawn on one with a status")
check(score(E.TAUNT) == 100 and score(E.TAUNT, nil, { expTauntedTurns = 1 }) == 0, "Taunt twice")
check(score(E.TAUNT, nil, { substituteHP = 20 }) == 100, "Taunt goes through a Substitute")
for name, effect in pairs({ Toxic = E.TOXIC, Burn = E.WILL_O_WISP, Seed = E.LEECH_SEED, Growl = 18, Screech = 59 }) do
  check(score(effect) == 100 and score(effect, nil, { substituteHP = 20 }) == 0, name .. " into a Substitute")
end
check(score(E.WISH, nil, nil, { enemySide = { tokens = { { id = "EXP_WISH" } } } }) == 0, "a second Wish")
check(score(E.WISH, nil, nil, { playerSide = { tokens = { { id = "EXP_WISH" } } } }) == 100, "the player's is not ours")
check(score(E.FUTURE_SIGHT, nil, nil, { playerSide = { tokens = { { id = "EXP_FUTURE_SIGHT" } } } }) == 0,
  "a second Future Sight")
check(score(E.LIGHT_SCREEN, nil, nil, { enemySide = { expLightScreenTurns = 3 } }) == 0, "a screen that is up")
check(score(E.INGRAIN) == 100 and score(E.INGRAIN, { rooted = true }) == 0, "Ingrain twice")
check(score(E.CAMOUFLAGE) == 100 and score(E.CAMOUFLAGE, { type1 = 12 }) == 0, "Camouflage into its own type")
check(score(E.CONVERSION, nil, nil, nil, { E.CONVERSION, 1000 }) == 0, "Conversion with only its own types")
check(score(E.CONVERSION, nil, nil, nil, { E.CONVERSION, 1000, 1010 }) == 100, "Conversion with another type")
check(score(E.CONVERSION_2) == 0 and score(E.CONVERSION_2, { expLastHitByType = 10 }) == 100,
  "Conversion 2 needs a hit")
check(score(E.IMPRISON) == 0 and score(E.IMPRISON, nil, nil, { shown = { 1000 } }) == 100,
  "Imprison needs a move seen on both sides")
check(score(E.SPITE) == 0 and score(E.SPITE, nil, { last = 1000 }) == 100, "Spite needs a last move")
check(score(E.DISABLE, nil, { last = 1000, expDisabledMove = 1000 }) == 0, "Disable twice")

check(score(E.SWALLOW) == 0 and score(E.SWALLOW, { expStockpile = 1 }) == 100, "Swallow needs a Stockpile")

-- Protect.
check(score(E.PROTECT) == 90, "a turn that brings nothing: 10 less")
check(score(E.PROTECT, nil, { status = "TOX" }) == 100, "it waits for poison")
check(score(E.PROTECT, nil, { leechSeed = true }) == 100, "for Leech Seed")
check(score(E.PROTECT, { leftovers = true }) == 100, "for its Leftovers")
check(score(E.PROTECT, { expProtectStreak = 1, last = E.PROTECT }, { status = "TOX" }) == 0, "not twice in a row")
check(score(E.PROTECT, { expProtectStreak = 1, last = 1000 }, { status = "TOX" }) == 100,
  "after another move it is new")
check(score(E.ENDURE) == 100 and score(E.ENDURE, { expProtectStreak = 1, last = E.PROTECT }) == 0,
  "Endure after Protect")

-- Where the rules stay out.
check(score(E.TAUNT, nil, { expTauntedTurns = 1 }, { double = true }) == 100, "single battles only")
check(score(E.TAUNT, nil, { expTauntedTurns = 1 }, { bad = { true } }) == 100, "not a move it can't use")

print(("%d checks, %d failures"):format(checks, failures))
os.exit(failures == 0 and 0 or 1)
