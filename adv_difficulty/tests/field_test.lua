-- What the damage number leaves out (src/Field.lua): run from the
-- repository's root with luajit adv_difficulty/tests/field_test.lua.
package.path = "./?.lua;" .. package.path
local Switches = require("adv_difficulty.src.Switches")
Switches.Field = require("adv_difficulty.src.Field")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

local FIRE, WATER, ELECTRIC, GROUND = 10, 11, 13, 4
local MOVES = { [1] = { power = 80, type = GROUND }, [2] = { power = 80, type = WATER },
  [103] = { power = 1, type = 0 }, [165] = { power = 50, type = 0 } }
local seen
local adapter = {
  abilityOf = function(_, b) return b.ability end,
  ownSide = function(_, b) return b.sideState end,
}
local env = {
  Moves = { get = function(num) return MOVES[num] end },
  Damage = { calc = function(_, _, _, opts) seen = opts; return 50 end },
  adapter = function() return adapter end,
  field = {
    Rules = { weather = { effective = function(st) return st.weather end } },
    Types = { typeCalc = function(t) return nil, { super = t == FIRE } end },
    sounds = { [103] = true },
  },
}
local function damage(ability, move, side)
  return Switches.damage(env, { weather = "RAIN" }, {}, { ability = ability, sideState = side }, move)
end

check(damage(nil, 1) == 50 and damage("LEVITATE", 1) == 0, "Levitate stops Ground")
check(damage("LEVITATE", 2) == 50 and damage("WATER_ABSORB", 2) == 0, "Water Absorb stops Water")
check(damage("VOLT_ABSORB", { power = 80, type = ELECTRIC }) == 0, "an assumed attack too")
check(damage("SOUNDPROOF", 103) == 0 and damage("SOUNDPROOF", 2) == 50, "Soundproof stops sounds")
check(damage("WONDER_GUARD", 2) == 0 and damage("WONDER_GUARD", { power = 80, type = FIRE }) == 50,
  "Wonder Guard lets the super effective in")
check(damage("WONDER_GUARD", 165) == 50, "and Struggle")
damage(nil, 1, { expReflectTurns = 2 })
check(seen.weather == "RAIN" and seen.reflect and not seen.lightScreen, "the weather and the screens go in")

-- Two on the defender's side.
env.field.pair = function(st) return st.two end
local function inTwos(two, target)
  MOVES[2].target = target
  Switches.damage(env, { weather = "RAIN", double = true, two = two }, {}, {}, 2)
  return seen.doubleScreens or false, seen.spread or false
end
local screens, spread = inTwos(true, 8)
check(screens and spread, "a move at both does half, a screen stops a third")
screens, spread = inTwos(true, 0)
check(screens and not spread, "a move at one does it all")
screens, spread = inTwos(false, 8)
check(not screens and not spread, "one alone is as in a single battle")

print(("%d checks, %d failures"):format(checks, failures))
os.exit(failures == 0 and 0 or 1)
