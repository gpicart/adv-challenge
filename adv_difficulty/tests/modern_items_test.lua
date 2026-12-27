-- Which of Advance Items' things suit a boss's Pokemon
-- (src/ModernItems.lua): run from the repository's root with
-- luajit adv_difficulty/tests/modern_items_test.lua.
package.path = "./?.lua;" .. package.path
local Modern = require("adv_difficulty.src.ModernItems")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- { type, power, category, accuracy }
local MOVES = {
  BODY_SLAM = { "NORMAL", 85, "physical", 100 }, FACADE = { "NORMAL", 70, "physical", 100 },
  EARTHQUAKE = { "GROUND", 100, "physical", 100 }, ROCK_SLIDE = { "ROCK", 75, "physical", 90 },
  STONE_EDGE = { "ROCK", 100, "physical", 80 }, IRON_TAIL = { "STEEL", 100, "physical", 75 },
  SURF = { "WATER", 95, "special", 100 }, SOLARBEAM = { "GRASS", 120, "special", 100 },
  GIGA_DRAIN = { "GRASS", 60, "special", 100 }, FLAMETHROWER = { "FIRE", 95, "special", 100 },
}
local function base(hp, atk, def, spe, spa, spd)
  return { hp = hp, atk = atk, def = def, spe = spe, spa = spa, spd = spd }
end
local QUICK, SLOW, WEAK = base(70, 90, 70, 100, 90, 70), base(100, 100, 90, 40, 60, 90), base(60, 50, 60, 60, 50, 60)

local function env(over)
  local e = {
    itemExists = function() return true end,
    moves = function(mon) return mon.moves end,
    categoryOf = function(move) return MOVES[move] and MOVES[move][3] or "status" end,
    moveType = function(move) return (MOVES[move] or {})[1], (MOVES[move] or {})[2] or 0 end,
    move = function(move)
      local m = MOVES[move] or { "NORMAL", 0, "status", 100 }
      return { type = m[1], power = m[2], accuracy = m[4] }
    end,
    base = function(species) return species end,  -- a test's species is its base stats
    types = function() return { "NORMAL" } end,
    side = function() return "atk" end,
    weakTo = function() return {} end,
    ability = function() return "PICKUP" end,
  }
  for k, v in pairs(over or {}) do e[k] = v end
  return e
end
local function mon(stats, ...) return { species = stats, moves = { ... } } end
-- Both lists as one line, the Leftovers' place between them.
local function items(who, over)
  local first, second = Modern.of(who, env(over))
  return table.concat(first, " ") .. "|" .. table.concat(second, " ")
end
local function weak(types) return { weakTo = function() return types end } end

check(items(mon(WEAK, "SURF"), { itemExists = function() return false end }) == "|", "nothing without Advance Items")
local onlyOrb = { itemExists = function(item) return item == "LIFE_ORB" end }
check(items(mon(QUICK, "SURF", "BODY_SLAM", "EARTHQUAKE"), onlyOrb) == "LIFE_ORB|", "only what its version has")

local guts = { ability = function() return "GUTS" end }
check(items(mon(QUICK, "BODY_SLAM", "EARTHQUAKE", "ROCK_SLIDE"), guts):find("^FLAME_ORB"), "Guts: Flame Orb")
check(items(mon(QUICK, "FACADE", "EARTHQUAKE"), guts):find("^FLAME_ORB"), "Guts and Facade with two")
check(not items(mon(QUICK, "BODY_SLAM", "SURF"), guts):find("FLAME_ORB"), "not with one physical attack")

-- A type that hits four times harder.
check(items(mon(QUICK, "SURF", "BODY_SLAM", "DRAGON_DANCE"), weak({ ICE = 4 })):find("^YACHE_BERRY FOCUS_SASH LIFE_ORB"),
  "a set-up: its Berry first")
check(items(mon(WEAK, "SURF"), weak({ ICE = 4 })) == "|YACHE_BERRY", "the others: after the Leftovers")
check(items(mon(WEAK, "SURF"), weak({ GROUND = 4 })) == "AIR_BALLOON|AIR_BALLOON SHUCA_BERRY", "Ground: a balloon")
check(items(mon(WEAK, "SURF"), { weakTo = function() return { GROUND = 4 } end,
  ability = function() return "LEVITATE" end }) == "|", "not with Levitate")
check(items(mon(WEAK, "SURF"), weak({ ICE = 2 })) == "|", "twice is not enough")
check(items(mon(WEAK, "SURF"), weak({ FLYING = 4, FIRE = 4 })) == "|OCCA_BERRY", "two of them: always the same one")

-- By its moves.
check(items(mon(WEAK, "GIGA_DRAIN", "LEECH_SEED")) == "BIG_ROOT|BIG_ROOT", "drains: Big Root")
check(items(mon(SLOW, "GIGA_DRAIN", "LEECH_SEED")) == "|BIG_ROOT", "a bulky one: Leftovers before")
check(items(mon(WEAK, "SURF", "REFLECT")) == "|LIGHT_CLAY", "a screen and little else")
check(not items(mon(QUICK, "SURF", "BODY_SLAM", "EARTHQUAKE", "REFLECT")):find("CLAY"), "not for an attacker")
check(items(mon(WEAK, "SOLARBEAM")) == "|POWER_HERB", "Solar Beam alone")
local sun = mon(WEAK, "SUNNY_DAY")
check(items(mon(WEAK, "SOLARBEAM"), { team = { sun } }) == "|", "not with the sun in the team")
local fire = function() return mon(WEAK, "FLAMETHROWER") end
check(items(sun, { team = { sun, fire(), fire() } }) == "|HEAT_ROCK", "the sun for two others")
check(items(sun, { team = { sun, fire() } }) == "|", "not for one")
check(items(mon(QUICK, "STONE_EDGE", "IRON_TAIL")) == "LIFE_ORB WIDE_LENS MUSCLE_BAND|", "two that miss: Wide Lens")

-- Weakness Policy.
local bulky = mon(SLOW, "BODY_SLAM", "EARTHQUAKE", "SURF")
check(items(bulky, weak({ WATER = 2 })) == "|WEAK_POLICY", "bulky, three attacks")
check(items(bulky, weak({ GHOST = 2 })) == "|", "not for a rare type")
check(items(mon(SLOW, "BODY_SLAM", "EARTHQUAKE"), weak({ WATER = 2 })) == "|", "not with two attacks")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
