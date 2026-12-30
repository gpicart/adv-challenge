-- The abilities in front of a trainer's Pokemon (src/FoeAbilities.lua): run
-- from the repository's root with luajit adv_difficulty/tests/foe_abilities_test.lua.
package.path = "./?.lua;" .. package.path
local FoeAbilities = require("adv_difficulty.src.FoeAbilities")
local Field = require("adv_difficulty.src.Field")
local SetUps = require("adv_difficulty.src.SetUps")
local Sides = require("adv_difficulty.src.Sides")
local t = require("shared.tests.kit").new()

-- A move's number is its effect; an attack is 1000 + its type.
local NAMES = { [31] = "LIGHTNING_ROD", [51] = "KEEN_EYE", [1001] = "UNAWARE", [1002] = "MAGIC_GUARD",
  [1003] = "QUICK_FEET", [1004] = "TOXIC_BOOST", [1005] = "INFILTRATOR", [1006] = "JUSTIFIED" }
local NUMBER = {}
for number, name in pairs(NAMES) do NUMBER[name] = number end
local BOTH = 8
local env = {
  note = function() end, partner = Sides.partner, rises = SetUps.RISES,
  shownMoves = function(_, b) return b.shown or {} end,
  battler = function(st, id) return st.battlers[id] end,
  ability = function(b) return NAMES[b.ability] end,
  immune = function(b, kind) return b.type1 == 4 and kind == 13 end,
  damage = function(_, _, _, num) return num >= 1000 and 40 or 0 end,
  row = function(num)
    if num == 2000 then return { effect = 0, type = 13, target = BOTH } end
    return { effect = num < 1000 and num or 0, type = num >= 1000 and num - 1000 or 0, target = 0 }
  end,
}
local function battler(id, ability, more)
  local b = { id = id, side = id % 2 == 0 and "player" or "enemy", type1 = 0, ability = NUMBER[ability],
    mon = { hp = 100, ability = 51 } }
  for key, value in pairs(more or {}) do b[key] = value end
  return b
end
-- What a move scores, from 100, against an ability.
local function score(num, ability, more, user)
  local me, them = battler(1, "KEEN_EYE", user), battler(0, ability, more)
  me.mon.moves = { num }
  local scores = { 100, 100, 100, 100 }
  FoeAbilities.apply(env, { battlers = { [0] = them, me } }, me, them, scores, {})
  return scores[1]
end

local RISE = { SWORDS_DANCE = 50, CALM_MIND = 211, BULK_UP = 208, CURSE = 109, BELLY_DRUM = 142, MINIMIZE = 108 }
for name, effect in pairs(RISE) do
  t.check(score(effect, "UNAWARE") == 90 and score(effect, "KEEN_EYE") == 100, name .. " against Unaware")
end
t.check(score(52, "UNAWARE") == 100 and score(212, "UNAWARE") == 100, "Agility and Dragon Dance make it faster")
t.check(score(109, "UNAWARE", nil, { type1 = 7 }) == 100, "a Ghost's Curse is not a rise")
t.check(score(109, "MAGIC_GUARD", nil, { type1 = 7 }) == 90 and score(109, "MAGIC_GUARD") == 100,
  "but does nothing to Magic Guard")
for _, effect in ipairs({ 33, 66, 84, 107, 115, 164 }) do
  t.check(score(effect, "MAGIC_GUARD") == 90, "Magic Guard: " .. effect)
end
t.check(score(167, "MAGIC_GUARD") == 100 and score(67, "MAGIC_GUARD") == 100, "a burn halves its Attack all the same")
t.check(score(67, "QUICK_FEET") == 90 and score(33, "QUICK_FEET") == 90 and score(1, "QUICK_FEET") == 100,
  "Quick Feet, but for sleep")
t.check(score(33, "TOXIC_BOOST") == 90 and score(167, "TOXIC_BOOST") == 100, "Toxic Boost wants poison only")
t.check(score(65, "INFILTRATOR") == 90 and score(79, "INFILTRATOR") == 90, "walls against Infiltrator")
t.check(score(1017, "JUSTIFIED") == 90 and score(1010, "JUSTIFIED") == 100, "Dark against Justified")
t.check(score(1017, "JUSTIFIED", { mon = { hp = 40, ability = 51 } }) == 100, "unless it knocks it out")

-- Lightning Rod, in a double battle.
local function rod(num, at, double, abilities)
  local st = { double = double, battlers = { [0] = battler(0, abilities[1]), battler(1, "KEEN_EYE"),
    battler(2, abilities[2]), battler(3, "KEEN_EYE") } }
  st.battlers[0].type1 = abilities.type or 4
  st.battlers[1].mon.moves = { num }
  local scores = { 100, 100, 100, 100 }
  FoeAbilities.apply(env, st, st.battlers[1], st.battlers[at], scores, {})
  return scores[1]
end
local MINE = { "LIGHTNING_ROD", "KEEN_EYE" }
t.check(rod(1013, 2, true, MINE) == 0, "the other one draws it")
t.check(rod(1013, 0, true, MINE) == 100, "at the Rod itself it goes")
t.check(rod(2000, 2, true, MINE) == 100, "one that reaches both does too")
t.check(rod(1010, 2, true, MINE) == 100 and rod(1013, 2, true, { "KEEN_EYE", "KEEN_EYE" }) == 100, "nothing else")
t.check(rod(1013, 2, true, { "LIGHTNING_ROD", "LIGHTNING_ROD" }) == 100, "nor when both have it")
t.check(rod(1013, 2, true, { "LIGHTNING_ROD", "KEEN_EYE", type = 13 }) == 100, "nor when it hurts the Rod")
t.check(rod(1013, 0, false, MINE) == 100, "nor in a single battle")

-- What nobody has seen.
local st = { battlers = { [0] = battler(0, "UNAWARE"), battler(1, "MAGIC_GUARD"), battler(2, "KEEN_EYE"),
  battler(3, "INFILTRATOR") } }
local function seenBy(id)
  return FoeAbilities.during(env, st, id, function(a) t.check(a == "arg", "its arguments") return
    NAMES[st.battlers[0].ability] .. " " .. NAMES[st.battlers[1].ability] end, "arg")
end
t.check(seenBy(1) == "KEEN_EYE MAGIC_GUARD" and seenBy(3) == "KEEN_EYE MAGIC_GUARD", "a foe does not know the player's")
t.check(seenBy(2) == "UNAWARE KEEN_EYE", "nor the ally the foes'")
t.check(st.battlers[0].ability == 1001 and st.battlers[1].ability == 1002, "all put back")
st.battlers[0].shown = { 33 }
t.check(seenBy(1) == "UNAWARE MAGIC_GUARD", "known once it has used a move")
st.battlers[0].shown = nil
st.advSeen = { [st.battlers[0].mon] = "UNAWARE" }
t.check(seenBy(1) == "UNAWARE MAGIC_GUARD", "or stopped one")
st.advSeen = nil
t.check(not pcall(FoeAbilities.during, env, st, 1, error, "x") and st.battlers[0].ability == 1001,
  "an error puts them back and goes on")

-- Telepathy.
local adapter = { abilityOf = function(_, b) return b.ability end }
local mate, foe = { side = "enemy", ability = "TELEPATHY" }, { side = "player", ability = "TELEPATHY" }
local user = { side = "enemy" }
t.check(Field.outOfTheWay(adapter, user, mate) and not Field.outOfTheWay(adapter, user, foe)
  and not Field.outOfTheWay(adapter, mate, mate), "its partner's attacks only")
t.finish()
