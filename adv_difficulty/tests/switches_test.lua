-- SHARP's switches (src/Switches.lua) on stand-in engine pieces: run from
-- the repository's root with luajit adv_difficulty/tests/switches_test.lua.
package.path = "./?.lua;" .. package.path
local Switches = require("adv_difficulty.src.Switches")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- Damage by (attacker name, move): a fixed number, whatever the roll.
-- Assumed moves ({ power, type }) are named "stab<type>".
local DAMAGE = {}
local env = {
  Moves = { get = function(num) return { power = 50, numId = num } end },
  Damage = { calc = function(a, d, num, opts)
    local key = opts.power and ("stab" .. tostring(opts.moveType)) or tostring(num)
    local row = DAMAGE[a.mon.name] or {}
    local v = row[key] or 0
    if type(v) == "table" then v = v[d.mon.name] or 0 end
    return v
  end },
  Engine = { speedOf = function(b) return b.mon.speed end },
  State = { makeBattler = function(mon, side, opts)
    return { mon = mon, side = side, partyIndex = opts.partyIndex, type1 = mon.t1, type2 = mon.t2 }
  end },
  AiSwitch = { validSlot = function(st, _, i)
    local m = st.foeParty[i]
    if m and m.hp > 0 and i ~= st.enemy.partyIndex then return i end
    return nil
  end },
}

local function mon(name, hp, speed, moves, t1)
  return { name = name, hp = hp, maxHp = hp, speed = speed, moves = moves or {}, pp = {}, t1 = t1 or 0 }
end
local function battle(enemyMon, bench, playerMon, turn)
  local party = { enemyMon }
  for _, m in ipairs(bench) do party[#party + 1] = m end
  local st = {
    turn = turn or 3, foeParty = party,
    enemy = { mon = enemyMon, partyIndex = 1, side = "enemy", type1 = enemyMon.t1 },
    player = { mon = playerMon, partyIndex = 1, side = "player", type1 = playerMon.t1 },
  }
  st._advSwitch = { count = {}, [1] = { active = 1, since = 0 } }
  return st
end

-- THREAT: a faster player that KOs (STAB of its type 5) -> the bench mon
-- that takes under half.
DAMAGE = {
  P = { stab5 = { E = 100, B1 = 80, B2 = 30 } },
  E = { ["10"] = 20 }, B1 = { ["11"] = 50 }, B2 = { ["12"] = 40 },
}
local player = mon("P", 100, 100, {}, 5)
local st = battle(mon("E", 90, 50, { 10 }), { mon("B1", 100, 60, { 11 }), mon("B2", 100, 60, { 12 }) }, player)
local pick = Switches.decide(env, st)
check(pick and pick.reason == "threat" and pick.slot == 3, "threat: switch to B2, got " .. tostring(pick and pick.slot))

-- Finish first: the enemy is faster and KOs.
DAMAGE.E["10"] = 100
st = battle(mon("E", 90, 150, { 10 }), { mon("B2", 100, 60, { 12 }) }, player)
check(Switches.decide(env, st) == nil, "finish first: no switch")
DAMAGE.E["10"] = 20

-- No safe bench: stays.
DAMAGE.P.stab5.B2 = 60
st = battle(mon("E", 90, 50, { 10 }), { mon("B2", 100, 60, { 12 }) }, player)
check(Switches.decide(env, st) == nil, "no bench takes under half: stays")
DAMAGE.P.stab5.B2 = 30

-- A Pokemon that just came in stays a turn.
st = battle(mon("E", 90, 50, { 10 }), { mon("B2", 100, 60, { 12 }) }, player, 3)
st._advSwitch[1].since = 3
check(Switches.decide(env, st) == nil, "came in this turn: stays")

-- At most two switches against one player Pokemon.
st = battle(mon("E", 90, 50, { 10 }), { mon("B2", 100, 60, { 12 }) }, player)
st._advSwitch.count[1] = 2
check(Switches.decide(env, st) == nil, "third switch against the same foe: no")

-- Trapped by Shadow Tag.
st = battle(mon("E", 90, 50, { 10 }), { mon("B2", 100, 60, { 12 }) }, player)
st.player.ability = 23
check(Switches.decide(env, st) == nil, "Shadow Tag: no switch")

-- REST: hurt, with Regenerator, for one that takes the hit well.
DAMAGE = { P = { stab5 = { E = 10, B1 = 30, B2 = 40 } },
  E = { ["10"] = 30 }, B1 = { ["11"] = 30 }, B2 = { ["12"] = 30 } }
env.adapter = function() return { abilityOf = function(_, b) return b.ability end } end
local function rests(hp, ability, bench)
  local hurt = mon("E", 100, 50, { 10 })
  hurt.hp = hp
  local fight = battle(hurt, { bench or mon("B1", 100, 60, { 11 }) }, player)
  fight.enemy.ability = ability
  local out = Switches.decide(env, fight)
  return out and out.reason
end
check(rests(50, "REGENERATOR") == "rest" and rests(50, "KEEN_EYE") == nil, "Regenerator: leaves at half its HP")
check(rests(51, "REGENERATOR") == nil and rests(20, "REGENERATOR") == nil, "not over it, nor about to fall")
check(rests(50, "REGENERATOR", mon("B2", 100, 60, { 12 })) == nil, "nor for one that loses a third or more")
env.adapter = nil

-- NO TOUCH: the enemy does a tenth, the bench a half and takes little.
DAMAGE = {
  P = { stab5 = { E = 20, B1 = 10 } },
  E = { ["10"] = 10 }, B1 = { ["11"] = 50 },
}
st = battle(mon("E", 100, 50, { 10 }), { mon("B1", 100, 60, { 11 }) }, player)
pick = Switches.decide(env, st)
check(pick and pick.reason == "notouch" and pick.slot == 2, "no touch: switch to B1")
-- ...but not to a bench Pokemon that hardly does better.
DAMAGE.B1["11"] = 15
st = battle(mon("E", 100, 50, { 10 }), { mon("B1", 100, 60, { 11 }) }, player)
check(Switches.decide(env, st) == nil, "no touch, weak bench: stays")

-- STUCK: nothing works, the bench takes a quarter but loses 60%.
DAMAGE = {
  P = { stab5 = { E = 20, B1 = 60 } },
  E = { ["10"] = 0, ["13"] = 80 }, B1 = { ["11"] = 25 },
}
local function stuckBattle(ownMoves)
  return battle(mon("E", 100, 50, ownMoves), { mon("B1", 100, 60, { 11 }) }, player)
end
pick = Switches.decide(env, stuckBattle({ 10 }))
check(pick and pick.reason == "stuck" and pick.slot == 2, "stuck: switch even if it takes a hard hit")
check(Switches.decide(env, stuckBattle({ 10, 13 })) == nil, "another attack works: stays")
env.limits = function() return { [2] = true } end -- a Choice Band's lock on the first
pick = Switches.decide(env, stuckBattle({ 10, 13 }))
check(pick and pick.reason == "stuck", "locked on the one that does nothing: switch")
env.limits = nil
DAMAGE.P.stab5.B1 = 100
check(Switches.decide(env, stuckBattle({ 10 })) == nil, "not into a knock-out")
DAMAGE.P.stab5.B1 = 60
st = stuckBattle({ 10 })
st.enemy.rooted = true
check(Switches.decide(env, st) == nil, "Ingrain: no switch")

-- REPLACEMENT: a faster sure KO first, then the best trade.
DAMAGE = {
  P = { stab5 = { A = 90, B = 20, C = 10 } },
  A = { ["1"] = 100 }, B = { ["2"] = 60 }, C = { ["3"] = 30 },
}
local fainted = mon("X", 100, 10, {})
fainted.hp = 0
st = battle(fainted, { mon("A", 100, 200, { 1 }), mon("B", 100, 10, { 2 }), mon("C", 100, 10, { 3 }) }, player)
check(Switches.replacement(env, st, 1) == 2, "replacement: the faster sure KO")
DAMAGE.A["1"] = 50
check(Switches.replacement(env, st, 1) == 3, "replacement: B's trade (0.6 - 0.2) beats A's (0.5 - 0.9)")
st.monToSwitchInto = { [1] = 4 }
check(Switches.replacement(env, st, 1) == nil, "a switch already chosen is left alone")

-- Two against two: the foe at 3 is `foe`, beside one that does nothing.
local function inTwos(foe, bench1, p0, p2)
  local two = battle(foe, bench1, p0)
  two.double, two.player, two.enemy = true, nil, { partyIndex = 1 }
  two.battlers = {
    [0] = { mon = p0, partyIndex = 1, side = "player", type1 = p0.t1, id = 0 },
    [1] = { mon = mon("N", 100, 1, {}), partyIndex = 9, side = "enemy", type1 = 0, id = 1 },
    [2] = { mon = p2, partyIndex = 2, side = "player", type1 = p2.t1, id = 2 },
    [3] = { mon = foe, partyIndex = 1, side = "enemy", type1 = foe.t1, id = 3 },
  }
  two._advSwitch[3] = { active = 1, since = 0 }
  return two
end
DAMAGE = {
  P = { stab5 = { E = 10, B1 = 80, B2 = 10 } }, Q = { stab6 = { E = 100, B1 = 10, B2 = 30 } },
  E = { ["10"] = 40 }, B1 = { ["11"] = 50 }, B2 = { ["12"] = 40 },
}
local other = mon("Q", 100, 100, {}, 6)
local function threatened()
  return inTwos(mon("E", 90, 50, { 10 }), { mon("B1", 100, 60, { 11 }), mon("B2", 100, 60, { 12 }) }, player, other)
end
st = threatened()
pick = Switches.decide(env, st, 3)
check(pick and pick.reason == "threat" and pick.slot == 3, "the threat may be either; the pick stands both")
st = threatened()
st.monToSwitchInto = { [1] = 2 }
check(Switches.decide(env, st, 3) == nil, "the two foes do not leave in the same turn")
st = threatened()
st.battlers[2].mon = mon("Q", 0, 100, {}, 6)
check(Switches.decide(env, st, 3) == nil, "a fainted one threatens nobody")
DAMAGE.E["10"] = { P = 100, Q = 0 }
st = inTwos(mon("E", 90, 150, { 10 }), { mon("B2", 100, 60, { 12 }) }, player, other)
check(Switches.decide(env, st, 3) == nil, "finish first, whichever of the two")
DAMAGE.E["10"] = { P = 40, Q = 0 }
other.speed, player.speed = 10, 10
st = inTwos(mon("E", 90, 50, { 10 }), { mon("B2", 100, 60, { 12 }) }, player, other)
check(Switches.decide(env, st, 3) == nil, "it hurts one of them: stays")
other.speed, player.speed = 100, 100
st = threatened()
check(Switches.replacement(env, st, 3) == 3, "replacement: the best trade against both")

-- Shown moves join the threat list, kept per player Pokemon.
st = battle(mon("E", 90, 50, {}), {}, player)
st.player.lastMoveId = 89
Switches.note(st)
local list = Switches.threatMoves(st, st.player)
check(list[1] == 89 and type(list[2]) == "table" and list[2].power == 80, "shown move then STAB")

-- In a double battle, those of all four, each its own.
local four = { double = true, battlers = {} }
for id = 0, 3 do
  four.battlers[id] = { mon = {}, partyIndex = 1 + math.floor(id / 2), side = id % 2 == 0 and "player" or "enemy",
    lastMoveId = 10 + id }
end
Switches.note(four)
for id = 0, 3 do
  local shown = Switches.shownMoves(four, four.battlers[id])
  check(#shown == 1 and shown[1] == 10 + id, "what each has shown, " .. id)
end

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
