-- How a move fares (adv_battle/src/Matchup.lua) by the engine's own table:
-- run from the repository's root with luajit adv_battle/tests/matchup_test.lua.
local ENGINE = os.getenv("ENGINE") or ".upstream"
package.path = "./?.lua;" .. ENGINE .. "/?.lua;" .. ENGINE .. "/?/init.lua;" .. package.path
local Types = require("src.core.game3.battle.types")
local EffectIds = require("src.core.game3.battle.effect_ids")
local matchup = require("adv_battle.src.Matchup").new({ Types = Types, EffectIds = EffectIds })
local t = require("shared.tests.kit").new()

local ID = Types.ID
local function foe(type1, type2, more)
  local own = { type1 = ID[type1], type2 = ID[type2 or type1] }
  for k, v in pairs(more or {}) do own[k] = v end
  return own
end
local function move(kind, effect, power)
  return { type = ID[kind], power = power or 60, effect = effect and assert(EffectIds[effect], effect) or 0 }
end
local function is(want, own, target, what, weather)
  local got = matchup:of(own, target, weather)
  t.check(got == want, ("%s: %s, expected %s"):format(what, tostring(got), tostring(want)))
end

is("super2", move("ELECTRIC"), foe("WATER", "FLYING"), "x4")
is("super", move("FIRE"), foe("STEEL", "FLYING"), "x2")
is("same", move("FIRE"), foe("NORMAL"), "x1")
is("same", move("GRASS"), foe("WATER", "FLYING"), "x2 and x1/2")
is("weak", move("NORMAL"), foe("STEEL", "FLYING"), "x1/2")
is("weak2", move("GRASS"), foe("GRASS", "FLYING"), "x1/4")
is("none", move("GROUND"), foe("STEEL", "FLYING"), "x0")
is(nil, move("ELECTRIC", nil, 0), foe("GROUND"), "a status move")

is("none", move("NORMAL"), foe("GHOST"), "Normal at a Ghost")
is("same", move("NORMAL"), foe("GHOST", nil, { identified = true }), "after Foresight")
is("same", move("NORMAL", "SUPER_FANG", 1), foe("ROCK"), "fixed damage is the same at a type that resists")
is("none", move("NORMAL", "SUPER_FANG", 1), foe("GHOST"), "but not at one it cannot hurt")
is("none", move("GROUND", "OHKO", 1), foe("FLYING"), "nor a one-hit knock-out")
is(nil, move("NORMAL", "HIDDEN_POWER", 1), foe("GHOST"), "Hidden Power never says")
is(nil, move("PSYCHIC", "FUTURE_SIGHT"), foe("DARK"), "Future Sight has no type")
is("weak", move("NORMAL", "WEATHER_BALL"), foe("ROCK"), "Weather Ball without weather", nil)
is("super", move("NORMAL", "WEATHER_BALL"), foe("ROCK"), "and in the rain", "RAIN")

is("super", move("GROUND"), foe("POISON"), "Earthquake at one whose ability is not known")
is("none", move("GROUND"), foe("POISON", nil, { ability = "LEVITATE" }), "at a known Levitate")
is("none", move("GROUND"), foe("POISON", nil, { floats = true }), "at an Air Balloon")
is("none", move("WATER"), foe("WATER", nil, { ability = "WATER_ABSORB" }), "Water Absorb")
is("super", move("GRASS"), foe("WATER", nil, { ability = "WATER_ABSORB" }), "takes only Water")
is("none", move("WATER"), foe("BUG", "GHOST", { ability = "WONDER_GUARD" }), "Wonder Guard, normal damage")
is("super", move("FIRE"), foe("BUG", "GHOST", { ability = "WONDER_GUARD" }), "and one that goes through")

-- A type of another mod.
local rows = {}
for i, value in ipairs(Types.NATIVE_TABLE) do rows[i] = value end
for _, value in ipairs({ 18, ID.DRAGON, 20 }) do table.insert(rows, 1, value) end
rows[1], rows[3] = 18, 20
Types.useOverlay({ table = rows, physical = {}, names = { [18] = "FAIRY" } })
is("super", { type = 18, power = 60, effect = 0 }, foe("DRAGON"), "Fairy at a Dragon")
Types.clearOverlay()
t.finish()
