-- The AI script command fixes (src/ScriptFixes.lua), SHARP's screens and
-- drops by moves (src/Screens.lua) and its heal rule (src/Heals.lua): run
-- from the repository's root with luajit adv_difficulty/tests/ai_layers_test.lua.
local ENGINE = os.getenv("ENGINE") or ".upstream"
package.path = "./?.lua;" .. ENGINE .. "/?.lua;" .. ENGINE .. "/?/init.lua;" .. package.path
local ScriptFixes = require("adv_difficulty.src.ScriptFixes")
local Screens = require("adv_difficulty.src.Screens")
local Heals = require("adv_difficulty.src.Heals")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- ScriptFixes on stand-in commands: each one records that it ran.
local ran = {}
local fake = { CMD = {} }
for name in pairs(ScriptFixes.CMD) do
  fake.CMD[name] = function(vm) ran[name] = true; vm.funcResult = 99; vm.ip = vm.ip + 1 end
end
check(ScriptFixes.install(fake), "install on stand-in commands")
check(ScriptFixes.install(fake), "a second install is a no-op")

local function vm(user, target, st)
  local v = { ip = 1, user = user or {}, target = target or {}, st = st or {}, moveConsidered = 0 }
  function v:jump(name) self.jumped = name end
  return v
end

-- Fake Out: the move sees isFirstTurn one lower than the AI does.
local v = vm({ isFirstTurn = 2 })
fake.CMD.is_first_turn_for(v, { battler = 1 })
check(v.funcResult == 1 and v.ip == 2, "first turn on the field: 1")
v = vm({ isFirstTurn = 1 })
fake.CMD.is_first_turn_for(v, { battler = 1 })
check(v.funcResult == 0, "second turn: 0 (Fake Out would fail)")
v = vm({ isFirstTurn = 0 })
fake.CMD.is_first_turn_for(v, { battler = 1 })
check(v.funcResult == 0, "later: 0 (the port answered 1)")
v = vm({}, { isFirstTurn = 2 })
fake.CMD.is_first_turn_for(v, { battler = 0 })
check(v.funcResult == 1, "AI_TARGET reads the target")
for k in pairs(ran) do ran[k] = nil end
v = vm({})
fake.CMD.is_first_turn_for(v, { battler = 1 })
check(ran.is_first_turn_for and v.funcResult == 99, "no isFirstTurn: the port's own command")

-- Weather: the battle names it RAINY / SUNNY.
for w, n in pairs({ RAINY = 1, SUNNY = 0, SANDSTORM = 2, HAIL = 3 }) do
  v = vm(nil, nil, { weather = w })
  fake.CMD.get_weather(v, {})
  check(v.funcResult == n and v.ip == 2, "weather " .. w)
end
v = vm(nil, nil, {})
fake.CMD.get_weather(v, {})
check(v.funcResult == ScriptFixes.NO_WEATHER, "no weather: not the sun's number")

-- Disable / Encore.
v = vm({}, { expDisabledMove = 33 })
fake.CMD.if_any_move_disabled_or_encored(v, { battler = 0, which = 0, target = "L" })
check(v.jumped == "L", "target has a disabled move")
v = vm({}, {})
fake.CMD.if_any_move_disabled_or_encored(v, { battler = 0, which = 0, target = "L" })
check(not v.jumped and v.ip == 2, "no disabled move: next")
v = vm({}, { expEncoreMove = 33, expEncoreTurns = 2 })
fake.CMD.if_any_move_disabled_or_encored(v, { battler = 0, which = 1, target = "L" })
check(v.jumped == "L", "target is encored")
v = vm({}, { expEncoreMove = 33, expEncoreTurns = 0 })
fake.CMD.if_any_move_disabled_or_encored(v, { battler = 0, which = 1, target = "L" })
check(not v.jumped, "an ended encore doesn't count")
v = vm({ expDisabledMove = 33 })
v.moveConsidered = 33
fake.CMD.if_curr_move_disabled_or_encored(v, { which = 0, target = "L" })
check(v.jumped == "L", "the move considered is disabled")

-- Taunt.
v = vm({}, { expTauntedTurns = 2 })
fake.CMD.if_target_taunted(v, { target = "L" })
check(v.jumped == "L", "taunted")
v = vm({}, {})
fake.CMD.if_target_not_taunted(v, { target = "L" })
check(v.jumped == "L", "not taunted")

-- Gender: both ends of Attract's check.
for g, n in pairs({ M = 0, F = 254, U = 255 }) do
  v = vm({}, { mon = { gender = g } })
  fake.CMD.get_gender(v, { battler = 0 })
  check(v.funcResult == n and v.ip == 2, "gender " .. g)
end

-- Status and side bits the port never set.
local function asks(cmd, target, side, status)
  local x = vm({}, target)
  x.userSide, x.targetSide = {}, side
  fake.CMD[cmd](x, { battler = 0, status = status, target = "L" })
  return x.jumped == "L", x.ip == 2
end
for k in pairs(ran) do ran[k] = nil end
check(asks("if_status2", { expInfatuated = true }, {}, 0xF0000), "infatuated")
check(asks("if_status2", { expNightmare = true }, {}, 0x8000000), "in a nightmare")
check(asks("if_status3", { expImprison = true }, {}, 0x2000), "imprisoning")
check(asks("if_side_affecting", {}, { hazards = { { id = "SPIKES", layers = 1 } } }, 0x10), "Spikes down")
check(next(ran) == nil, "none of them asked the port")
local jumped, stepped = asks("if_not_status2", { expInfatuated = true }, {}, 0xF0000)
check(not jumped and stepped, "if_not: goes on")
check(not asks("if_status2", { expInfatuated = true }, {}, 0x7) and ran.if_status2,
  "another bit: the port's own command")
check(not asks("if_side_affecting", {}, { hazards = { { id = "TOXIC_SPIKES" } } }, 0x10), "Toxic Spikes are not Spikes")

-- Items: the user's own, never the foe's; what was used up.
v = vm({ item = 200 }, { item = 200 })
fake.CMD.get_hold_effect(v, { battler = 1 })
check(v.funcResult ~= 0 and v.funcResult ~= 99, "the user's Leftovers")
fake.CMD.get_hold_effect(v, { battler = 0 })
check(v.funcResult == 99, "the foe's item: the port's answer (unknown)")
v = vm({ expUsedHeldItem = 142 })
fake.CMD.get_used_held_item(v, { battler = 1 })
check(v.funcResult == 142, "a used berry")

-- Who strikes first: the engine's own Speed.
local function first(user, target, st)
  local x = vm(user, target, st)
  fake.CMD.if_would_go_first(x, { battler = 1, target = "L" })
  return x.jumped ~= "L"
end
local fast, slow = { mon = { speed = 100 } }, { mon = { speed = 60 } }
check(first(fast, slow) and not first(slow, fast), "the faster one")
check(not first({ mon = { speed = 100, status = "PAR" } }, slow), "paralysis counts")

-- The real engine's command table takes the fixes.
local AiCmds = require("src.core.game3.battle.ai_cmds")
check(ScriptFixes.install(AiCmds) and AiCmds.CMD._advChallengeFixes.get_weather, "engine commands patched")

-- Screens: moves 1 Reflect, 2 Leer, 3 Light Screen, 4 Tackle (by number).
local EFFECT = { [115] = 65, [43] = 19, [113] = 35, [33] = 0, [45] = 18, [55] = 0, [60] = 0, [52] = 0 }
local CAT = { [33] = "physical", [55] = "special", [52] = "special", [60] = "special", [9] = "physical" }
local split = false
local senv = {
  category = function(n) return CAT[n] or "status" end,
  splitOn = function() return split end,
  threatMoves = function(st, p) return st.threat[p.partyIndex] end,
  isPhysical = function(t) return t == 0 end,
  effect = function(n) return EFFECT[n] or 0 end,
}
local function sbattle(enemyMoves, threat, playerMon)
  return {
    player = { partyIndex = 1, mon = playerMon or { attack = 50, spAtk = 100 } },
    threat = { threat },
  }, { mon = { moves = enemyMoves, pp = {} } }
end

-- A player known only by a special move and a Water STAB (special by type).
local st, b = sbattle({ 115, 43, 113, 33 }, { 55, { power = 80, type = 11 } })
local scores = { 100, 100, 100, 100 }
Screens.resetStats()
Screens.apply(senv, st, b, st.player, scores, {})
check(scores[1] == 0, "Reflect vs a special-only player: 0")
check(scores[2] == 100, "Leer kept: the enemy has Tackle")
check(scores[3] == 100, "Light Screen kept vs special")
check(Screens.stats.zeroed == 1, "one move set to 0")

-- A Normal STAB is physical by type with the split off.
st, b = sbattle({ 115, 43, 113, 55 }, { { power = 80, type = 0 } })
scores = { 100, 100, 100, 100 }
Screens.apply(senv, st, b, st.player, scores, {})
check(scores[1] == 100, "Reflect kept vs a Normal type (split off)")
check(scores[2] == 0, "Leer: the enemy has nothing physical")
check(scores[3] == 0, "Light Screen vs a physical-only player: 0")

-- With the split on the assumed move takes the higher attack stat.
split = true
st, b = sbattle({ 115, 33 }, { { power = 80, type = 0 } }, { attack = 50, spAtk = 120 })
scores = { 100, 100, 0, 0 }
Screens.apply(senv, st, b, st.player, scores, {})
check(scores[1] == 0, "split on: a special attacker of a physical type, Reflect 0")
split = false

-- Unusable or already-zero moves are left alone.
st, b = sbattle({ 115, 33 }, { 55 })
scores = { 100, 100, 0, 0 }
Screens.apply(senv, st, b, st.player, scores, { true })
check(scores[1] == 100, "a move the engine bars is left alone")
check(Screens.useless(205, { special = true }, { physical = true }) == false, "Tickle helps if either side fits")
check(Screens.useless(205, { special = true }, { special = true }) == true, "Tickle useless if neither")

-- Heals.
local DMG = {}
local henv = {
  damage = function(_, a, _, mv) return (DMG[a.mon.name] or {})[mv] or 0 end,
  speed = function(_, x) return x.mon.speed end,
  ownAttacks = function(x) return x.mon.moves end,
  shownMoves = function() return { 89 } end,
  param = function(item) return ({ [13] = 20, [14] = 50, [26] = 0xFF })[item] or 0 end,
}
local function hbattle(eHp, eSpeed, pHp)
  return {
    enemy = { mon = { name = "E", hp = eHp, maxHp = 100, speed = eSpeed, moves = { 33 } } },
    player = { mon = { name = "P", hp = pHp, maxHp = 100, speed = 50 }, partyIndex = 1 },
  }
end
local potion = { kind = "item", item = 13, aiItemType = Heals.HEAL_HP }
local full = { kind = "item", item = 19, aiItemType = Heals.FULL_RESTORE }
check(Heals.healedHp(potion, hbattle(20, 10, 100).enemy, henv.param) == 40, "Potion heals 20")
check(Heals.healedHp(full, hbattle(20, 10, 100).enemy, henv.param) == 100, "Full Restore heals to full")

local function why(battle, act) return Heals.why(henv, battle, act, battle.enemy, { battle.player, battle.other }) end
DMG = { P = { [89] = 60 }, E = { [33] = 30 } }
check(why(hbattle(20, 10, 100), potion) == "wasted", "Potion to 40 vs a shown 60: wasted")
check(why(hbattle(20, 10, 100), full) == nil, "Full Restore to 100 vs 60: heals")
check(why(hbattle(20, 60, 25), potion) == "finish", "faster and KOs: attacks instead")
check(why(hbattle(20, 10, 25), full) == nil, "slower: the KO doesn't come first")
local pair = hbattle(20, 60, 100)
pair.other = { mon = { name = "Q", hp = 25, maxHp = 100, speed = 50 }, partyIndex = 2 }
check(why(pair, potion) == "finish", "one of two in reach: attacks instead")
pair.other.mon.hp = 100
DMG.P, DMG.Q = {}, { [89] = 60 }
check(why(pair, potion) == "wasted", "the hit of either of two wastes it")
check(why(hbattle(20, 10, 100), { kind = "switch", slot = 2 }) == nil, "a switch is left alone")

local hst = { _aiHistory = { items = { 13, 13, 0, 0 } } }
local bag = Heals.snapshot(hst)
hst._aiHistory.items[1] = 0
Heals.restore(hst, bag)
check(hst._aiHistory.items[1] == 13, "the item goes back in the bag")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
