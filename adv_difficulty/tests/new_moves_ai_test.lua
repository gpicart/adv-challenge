-- The AI and adv_moves' new moves (src/NewMovesAi.lua): run from the
-- repository's root with luajit adv_difficulty/tests/new_moves_ai_test.lua.
package.path = "./?.lua;" .. package.path
local NewMovesAi = require("adv_difficulty.src.NewMovesAi")
local Switches = require("adv_difficulty.src.Switches")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

local NAMES = { "SHELL_SMASH", "HONE_CLAWS", "ROOST", "SUCKER_PUNCH", "DRACO_METEOR", "WEAK", "MEDIUM",
  "STRONG", "GROWL", "HIT" }
local DAMAGE = { SUCKER_PUNCH = 40, DRACO_METEOR = 100, WEAK = 20, MEDIUM = 60,
  STRONG = 80, HIT = 50 }
local NUM = {}
for num, name in ipairs(NAMES) do NUM[name] = num end
local env = {
  move = function(num) return NAMES[num] end,
  damage = function(_, _, _, num) return DAMAGE[NAMES[num]] or 0 end,
  power = function(num) return DAMAGE[NAMES[num]] or 0 end,
  ownAttacks = function(b) return b.mon.moves end,
  threatMoves = function(st) return { st.threat or NUM.WEAK } end,
  lastMove = function(b) return b.last or 0 end,
  foes = function(st, _, target) return st.pair and { target, target } or { target } end,
}
-- The first move's score, from 100, beside `other`.
local function score(name, opts, other)
  opts = opts or {}
  local moves = { NUM[name], NUM[other or "WEAK"] }
  local user = { stages = opts.stages, mon = { hp = opts.hp or 100, maxHp = 100, moves = moves } }
  local player = { last = opts.last, mon = { hp = 200 } }
  local st = { threat = opts.threat, pair = opts.pair }
  local out = { 100, 100, 0, 0 }
  NewMovesAi.apply(env, st, user, player, out, opts.bad)
  check(out[2] == 100, "the move beside it keeps its score")
  return out[1]
end

check(score("SHELL_SMASH") == 102, "Shell Smash with a turn to spend")
check(score("SHELL_SMASH", { hp = 40 }) == 90, "not when hurt")
check(score("SHELL_SMASH", { threat = NUM.STRONG }) == 90, "nor against a strong hit")
check(score("SHELL_SMASH", { stages = { spAtk = 2 } }) == 90, "nor twice")
check(score("HONE_CLAWS", { stages = { attack = 1 } }) == 102, "Hone Claws goes twice")
check(score("HONE_CLAWS", { threat = NUM.MEDIUM }) == 90, "and it wants more room")
check(score("ROOST") == 90 and score("ROOST", { hp = 60 }) == 100 and score("ROOST", { hp = 30 }) == 102, "Roost by HP")
check(score("SUCKER_PUNCH") == 100 and score("SUCKER_PUNCH", { last = NUM.HIT }) == 100, "Sucker Punch on an attacker")
check(score("SUCKER_PUNCH", { last = NUM.GROWL }) == 90, "not after a status move")
check(score("DRACO_METEOR", nil, "STRONG") == 100, "a cost alone takes nothing off")
check(NewMovesAi.cost("DRACO_METEOR") == 2 and not NewMovesAi.cost("HIT"), "it counts between two knock-outs")
check(score("SHELL_SMASH", { threat = NUM.HIT }) == 102
  and score("SHELL_SMASH", { threat = NUM.HIT, pair = true }) == 90, "the hits of two add up")
check(NewMovesAi.notNow(env, "PHANTOMFORCE", {}) and not NewMovesAi.notNow(env, "HIT", {}), "Phantom Force lands later")
check(NewMovesAi.notNow(env, "SUCKER_PUNCH", { last = NUM.GROWL }), "Sucker Punch is not sure after a status move")

-- Trick Room turns who strikes first around.
local engine = { Engine = { speedOf = function(b) return b.speed end } }
local fast, slow = { speed = 90 }, { speed = 30 }
check(Switches.speed(engine, {}, fast) > Switches.speed(engine, {}, slow), "the fast one first")
check(Switches.speed(engine, { advTrickRoom = 3 }, fast) < Switches.speed(engine, { advTrickRoom = 3 }, slow),
  "the slow one in Trick Room")

print(("%d checks, %d failures"):format(checks, failures))
os.exit(failures == 0 and 0 or 1)
