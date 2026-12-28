-- The set-up rule (src/SetUps.lua): run from the repository's root with
-- luajit adv_difficulty/tests/set_ups_test.lua.
package.path = "./?.lua;" .. package.path
local SetUps = require("adv_difficulty.src.SetUps")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- Moves by number: effect, damage, and the stats it is reckoned with.
local FOCUS, LEER, HOWL, GROWTH, SCREECH, DANCE, CHOP, EMBER = 1, 2, 3, 4, 5, 6, 7, 8
local CURSE, CALM, DRUM = 9, 10, 11
local MOVES = {
  [FOCUS] = { 47 }, [LEER] = { 19 }, [HOWL] = { 10 }, [GROWTH] = { 13 }, [SCREECH] = { 59 }, [DANCE] = { 50 },
  [CURSE] = { 109 }, [CALM] = { 211 }, [DRUM] = { 142 },
  [CHOP] = { 0, 20, "attack", "defense" }, [EMBER] = { 0, 20, "spAtk", "spDef" },
}
local function stageOf(b, stat) return b.stages and b.stages[stat] or 0 end
local env = {
  effect = function(num) return MOVES[num][1] end,
  ownAttacks = function(b) return b.mon.moves end,
  shownMoves = function(_, b) return b.shown or {} end,
  damage = function(_, user, target, num)
    local power, up, down = MOVES[num][2], MOVES[num][3], MOVES[num][4]
    if not power or target.immune then return 0 end
    return math.floor(power * (2 + stageOf(user, up)) / 2 * (2 - stageOf(target, down)) / 2)
  end,
}
local function battler(hp, moves, extra)
  local b = { mon = { hp = hp, maxHp = hp, moves = moves } }
  for k, v in pairs(extra or {}) do b[k] = v end
  return b
end
-- The first move's score out of 102, beside an attack, on a target with `hp`.
local function score(move, attack, hp, extra, bad)
  local user, target = battler(100, { move, attack }), battler(hp, {}, extra)
  local out = { 102, 99, 0, 0 }
  SetUps.apply(env, {}, user, target, out, bad)
  check(out[2] == 99, "the attack keeps its score")
  check(user.stages == nil and target.stages == (extra and extra.stages), "the stages are put back")
  return out[1]
end
local KEPT, LOWERED = 102, 92

check(score(FOCUS, CHOP, 60) == LOWERED, "Focus Energy: the attack goes first")
check(score(FOCUS, CHOP, 2000) == LOWERED, "a resisted attack too, however long the fight")
check(score(FOCUS, CHOP, 60, { immune = true }) == KEPT, "nothing hurts the target: as the scripts say")
check(score(FOCUS, LEER, 60) == KEPT, "no attack at all: as the scripts say")
check(score(FOCUS, CHOP, 60, nil, { true }) == KEPT, "not a move it can't use")

check(score(LEER, CHOP, 60) == LOWERED, "Leer on one that falls in three")
check(score(LEER, CHOP, 200) == KEPT, "but it pays when ten are needed")
check(score(LEER, EMBER, 200) == LOWERED, "never for a special attacker")
check(score(LEER, CHOP, 200, { stages = { defense = -6 } }) == LOWERED, "nor at the lowest stage")
check(score(SCREECH, CHOP, 80) == KEPT, "Screech pays sooner: four attacks to two")
check(score(HOWL, CHOP, 60) == LOWERED and score(HOWL, CHOP, 200) == KEPT, "Howl as Leer")
check(score(GROWTH, CHOP, 200) == LOWERED and score(GROWTH, EMBER, 200) == KEPT, "Growth, for a special attacker")
check(score(DANCE, CHOP, 20) == KEPT, "Swords Dance is the scripts' to judge")
check(SetUps.stats.lowered == 7, "and it counts them: " .. SetUps.stats.lowered)

-- When the user has had enough rises: `own` goes on the user (100 HP).
local function again(move, own, target)
  local user = battler(100, { move, CHOP }, own)
  if own and own.hp then user.mon.hp = own.hp end
  local out = { 102, 99, 0, 0 }
  SetUps.apply(env, {}, user, target or battler(200, {}), out)
  check(out[2] == 99, "the attack keeps its score again")
  return out[1]
end
check(again(CURSE) == KEPT and again(CURSE, { stages = { attack = 1, defense = 1 } }) == KEPT, "Curse, twice")
check(again(CURSE, { stages = { attack = 2, defense = 2 } }) == LOWERED, "never a third")
check(again(CURSE, { stages = { attack = 1, defense = 2 } }) == LOWERED, "one of its two stats is enough")
check(again(CURSE, { stages = { spAtk = 6, speed = 2 } }) == KEPT, "the stats it does not raise don't count")
check(again(DANCE, { stages = { attack = 2 } }) == LOWERED and again(CALM, { stages = { spDef = 2 } }) == LOWERED,
  "Swords Dance and Calm Mind the same")
check(again(CURSE, { hp = 49 }) == LOWERED and again(CURSE, { hp = 50 }) == KEPT, "not under half its HP")
check(again(CURSE, { hp = 60 }, battler(200, {}, { shown = { CHOP } })) == KEPT, "a hit it stands")
check(again(CURSE, { hp = 60 }, battler(200, {}, { shown = { EMBER, CHOP } })) == KEPT, "nor any of two")
check(again(CURSE, { hp = 60 }, battler(200, {}, { shown = { CHOP }, stages = { attack = 4 } })) == LOWERED,
  "but not one that knocks it out")
check(again(CURSE, { stages = { attack = 3 } }, battler(200, {}, { immune = true })) == KEPT,
  "with no attack that hurts: as the scripts say")
check(again(CURSE, { stages = { attack = 3 }, type2 = 7 }) == KEPT, "a Ghost's Curse raises nothing")
check(again(DRUM, { hp = 40 }) == KEPT, "Belly Drum is the scripts' to judge")

-- Only where the AI is raised, and an error leaves the game's scores.
local raised = false
local ModBattle = { applyLayers = function() end }
check(SetUps.install(ModBattle, function() return raised end, env), "it installs")
local function layers(target)
  local out = { 102, 99, 0, 0 }
  ModBattle.applyLayers({}, battler(100, { FOCUS, CHOP }), target, nil, out)
  return out[1]
end
check(layers(battler(60, {})) == KEPT, "GAME: untouched")
raised = true
check(layers(battler(60, {})) == LOWERED, "IMPROVED and SHARP: judged")
env.effect = function() error("broken") end
check(layers(battler(60, {})) == KEPT and SetUps.lastError ~= nil, "an error is kept aside")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
