-- src/Side.lua: the side a Pokemon is trained for.
--   luajit adv_difficulty/tests/side_test.lua   (from the repository's root)
package.path = "./?.lua;" .. package.path
local Side = require("adv_difficulty.src.Side")

local fails, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then fails = fails + 1; print("FAIL " .. msg) end
end

local MOVES = {
  SHOCK_WAVE = { "special", "ELECTRIC", 60 }, QUICK_ATTACK = { "physical", "NORMAL", 40 },
  KARATE_CHOP = { "physical", "FIGHTING", 50 }, OVERHEAT = { "special", "FIRE", 130 },
  BODY_SLAM = { "physical", "NORMAL", 85 }, ROCK_TOMB = { "physical", "ROCK", 60 },
  EXPLOSION = { "physical", "NORMAL", 250 }, DRAGON_PULSE = { "special", "DRAGON", 85 },
  AERIAL_ACE = { "physical", "FLYING", 60 }, EARTHQUAKE = { "physical", "GROUND", 100 },
  DRAGON_DANCE = { "status", "DRAGON", 0 }, CALM_MIND = { "status", "PSYCHIC", 0 },
  SWIFT = { "special", "NORMAL", 60 }, PROTECT = { "status", "NORMAL", 0 },
}
local SPECIES = {
  ELECTABUZZ = { { atk = 83, spa = 95 }, { "ELECTRIC" } }, TORKOAL = { { atk = 85, spa = 85 }, { "FIRE" } },
  ELECTRODE = { { atk = 50, spa = 80 }, { "ELECTRIC" } }, ALTARIA = { { atk = 70, spa = 70 }, { "DRAGON", "FLYING" } },
  EVEN = { { atk = 90, spa = 90 }, { "GHOST" } }, HIGH = { { atk = 50, spa = 90 }, { "GHOST" } },
}
local env = {
  moves = function(mon) return mon.moves end,
  base = function(species) return SPECIES[species] and SPECIES[species][1] end,
  types = function(species) return SPECIES[species][2] end,
  categoryOf = function(move) return MOVES[move] and MOVES[move][1] end,
  moveType = function(move) return MOVES[move][2], MOVES[move][3] end,
}

local function side(species, ...) return Side.of({ species = species, moves = { ... } }, env) end

check(side("ELECTABUZZ", "SHOCK_WAVE", "QUICK_ATTACK", "KARATE_CHOP") == "spa", "its hardest move over two weak ones")
check(side("TORKOAL", "OVERHEAT", "BODY_SLAM", "ROCK_TOMB") == "spa", "Overheat over two physical moves")
check(side("ELECTRODE", "SHOCK_WAVE", "EXPLOSION") == "spa", "Explosion does not count")
check(side("ALTARIA", "DRAGON_DANCE", "DRAGON_PULSE", "AERIAL_ACE") == "atk", "Dragon Dance settles it")
check(side("EVEN", "CALM_MIND", "EARTHQUAKE", "SWIFT") == "spa", "and Calm Mind")
check(side("EVEN", "CALM_MIND", "EARTHQUAKE") == "atk", "not without a special move")
check(side("ALTARIA", "DRAGON_DANCE", "CALM_MIND", "DRAGON_PULSE", "AERIAL_ACE") == "spa", "one of each: the hardest")
check(side("EVEN", "ROCK_TOMB", "SWIFT", "KARATE_CHOP") == "atk", "as hard: the moves vote")
check(side("EVEN", "ROCK_TOMB", "SWIFT") == "atk" and side("HIGH", "PROTECT") == "spa", "a tie, or none: the base stat")
local unknown = { moves = function() end, base = function() end }
check(Side.of({ species = "NOBODY" }, unknown) == "atk", "nothing known: Attack")

print(("side_test: %d/%d"):format(checks - fails, checks))
os.exit(fails == 0 and 0 or 1)
