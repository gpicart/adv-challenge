-- What a trainer's Pokemon does with its own ability (src/OwnAbilities.lua):
-- run from the repository's root with
-- luajit adv_difficulty/tests/own_abilities_test.lua.
package.path = "./?.lua;" .. package.path
local OwnAbilities = require("adv_difficulty.src.OwnAbilities")
local Weather = require("adv_difficulty.src.Weather")
local t = require("shared.tests.kit").new()

local PROTECT, TOXIC, TACKLE, RAIN_DANCE = 1, 2, 3, 4
local EFFECT = { [PROTECT] = 111, [TOXIC] = 33, [TACKLE] = 0, [RAIN_DANCE] = 136 }
local env = {
  ability = function(b) return b.ability end, speed = function(_, b) return b.speed end,
  foes = function(st) return st.foes end, firstTurn = function(b) return b.first end,
  moveRow = function(num) return { effect = EFFECT[num] } end,
  aimedStatus = function(num) return num == TOXIC end,
}
local function battler(ability, speed, more)
  local b = { side = "enemy", ability = ability, speed = speed, first = true, type1 = 0,
    mon = { hp = 100, moves = { PROTECT, TOXIC, TACKLE } } }
  for key, value in pairs(more or {}) do b[key] = value end
  return b
end
-- The scores after the rule, from 100, 100, 104.
local function scores(user, foes, own, bad)
  local out = own or { 100, 100, 104, 0 }
  for _, foe in ipairs(foes) do foe.side = "player" end
  OwnAbilities.apply(env, { foes = foes }, user, foes[1], out, bad)
  return table.concat(out, " ")
end
local FIRST, SAME = "105 100 104 0", "100 100 104 0"
local function boost(speed, more) return battler("SPEED_BOOST", speed, more) end
local fast, faster, slow = battler("KEEN_EYE", 100), battler("KEEN_EYE", 200), battler("KEEN_EYE", 20)

t.check(scores(boost(80), { fast }) == FIRST, "Protect first: it is faster next turn")
t.check(scores(boost(100), { fast }) == FIRST, "as fast as it: too")
t.check(scores(boost(120), { fast }) == SAME, "not when it is faster already")
t.check(scores(boost(60), { fast }) == SAME, "nor when one stage is not enough")
t.check(scores(boost(80, { first = false }), { fast }) == SAME, "only on its first turn")
t.check(scores(battler("KEEN_EYE", 80), { fast }) == SAME, "nor without the ability")
t.check(scores(boost(80), { slow, fast }) == FIRST and scores(boost(80), { slow, faster }) == SAME,
  "in a double battle, either of the two")
t.check(scores(boost(-100), { battler("KEEN_EYE", -80) }) == SAME, "not under Trick Room")
t.check(scores(boost(80), { fast }, { 90, 100, 104, 0 }) == FIRST, "the turn pays, whatever src/Spent.lua says")
t.check(scores(boost(80), { fast }, { 0, 100, 104, 0 }) == "0 100 104 0", "not when it would fail")
t.check(scores(boost(80), { fast }, nil, { true }) == SAME, "nor when it can't use it")
t.check(scores(boost(80, { mon = { hp = 0, moves = { PROTECT } } }), { fast }) == SAME, "nor fainted")

local dark = battler("KEEN_EYE", 100, { type2 = 17 })
t.check(scores(battler("PRANKSTER", 80), { dark }) == "100 90 104 0", "Prankster: no status against a Dark type")
t.check(scores(battler("PRANKSTER", 80), { fast }) == SAME, "against others, yes")

-- The weathers an ability gains from.
local gains = { ability = env.ability, ownAttacks = function(b) return b.mon.moves end,
  move = function(num) if num == RAIN_DANCE then return "RAIN_DANCE", 11, 0 end return "TACKLE", 0, 35 end }
for kind, names in pairs({ SUN = "CHLOROPHYLL SOLAR_POWER HARVEST", RAIN = "SWIFT_SWIM DRY_SKIN HYDRATION",
  SAND = "SAND_RUSH SAND_FORCE" }) do
  for name in names:gmatch("%S+") do
    t.check(Weather.gains(gains, kind, battler(name, 1)), name .. " in " .. kind)
  end
  t.check(not Weather.gains(gains, kind, battler("KEEN_EYE", 1)), "another, nothing in " .. kind)
end
t.check(not Weather.gains(gains, "RAIN", battler("KEEN_EYE", 1, { mon = { hp = 9, moves = { RAIN_DANCE } } })),
  "knowing Rain Dance is no gain in the rain")
t.finish()
