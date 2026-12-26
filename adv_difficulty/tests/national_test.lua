-- The NATIONAL option's teams (src/National.lua, src/Foreign.lua and their
-- data in src/national/): run from the repository's root with
-- luajit adv_difficulty/tests/national_test.lua.
package.path = "./?.lua;" .. package.path
local National = require("adv_difficulty.src.National")
local Foreign = require("adv_difficulty.src.Foreign")
local Bosses = require("adv_difficulty.src.national.Bosses")
local Ladders = require("adv_difficulty.src.national.Sets")
local Classes = require("adv_difficulty.src.national.Classes")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- ---------------------------------------------------------------- the data
for name, team in pairs(Bosses.teams) do
  local seen, ok = {}, #team == 6
  for _, species in ipairs(team) do
    ok = ok and Ladders[species] ~= nil and not seen[species]
    seen[species] = true
  end
  check(ok, name .. ": six different species, each with its set")
end
for game, bosses in pairs(Bosses.of) do
  for id, name in pairs(bosses) do check(Bosses.teams[name], game .. " " .. id .. ": has its team") end
end
for species, set in pairs(Ladders) do
  local ok = #set.moves == 4
  for _, ladder in ipairs(set.moves) do ok = ok and ladder:match("^[A-Z0-9_/]+$") ~= nil end
  check(ok, species .. ": four ladders")
end
for class, list in pairs(Classes) do
  for _, entry in ipairs(list) do
    check(entry:match("^[A-Z0-9_%-]+:?%d*$"), class .. ": " .. entry .. " reads as species:level")
  end
end

-- ---------------------------------------------------------------- the stage
local PRE = { GOLEM = { "GRAVELER", "GEODUDE" }, CROBAT = { "GOLBAT", "ZUBAT" }, GEODUDE = {} }
local AT = { GRAVELER = { 25 }, GOLEM = { nil, "trade" }, GOLBAT = { 22 }, CROBAT = { nil, "friendship" } }
local MOVES = { TACKLE = 35, ROCK_SLIDE = 75, EARTHQUAKE = 100, EXPLOSION = 250, MAGNITUDE = 1, DEFENSE_CURL = 0,
  DIG = 60, ROCK_THROW = 50, DOUBLE_EDGE = 120, HYPER_BEAM = 150 }
local data = {
  preEvolutions = function(species) return PRE[species] end,
  evolvesAt = function(_, into) return AT[into][1], AT[into][2] end,
  move = function(move) return { power = MOVES[move] } end,
  machineMoves = function() return { EARTHQUAKE = true, DIG = true, ROCK_SLIDE = true, HYPER_BEAM = true } end,
  tutorMoves = function() return { DOUBLE_EDGE = true } end,
  levelMoves = function()
    return { { 1, "TACKLE" }, { 1, "DEFENSE_CURL" }, { 11, "ROCK_THROW" }, { 41, "EXPLOSION" } }
  end,
  eggMoves = function() return {} end,
  moves = function(mon) return mon.moves end,
  build = function(row, species, level, was)
    return { species = species, level = level, moves = row.moves, personality = was.personality }
  end,
}
local function stage(last, level, own) return National.stage(last, level, own or {}, data) end
check(stage("GOLEM", 12) == "GEODUDE" and stage("GOLEM", 26) == "GRAVELER", "as grown as its level")
check(stage("GOLEM", 30) == "GOLEM", "a trade evolution from " .. National.OTHER_LEVELS.trade)
check(stage("CROBAT", 31) == "GOLBAT" and stage("CROBAT", 32) == "CROBAT", "a species with its own level")
check(stage("GOLEM", 22, { { species = "GRAVELER", level = 22 } }) == "GRAVELER", "sooner when the game does it")

-- ---------------------------------------------------------------- the moves
local function env(badges)
  return { game = "emerald", badges = badges, data = data, tableOf = function() return "emerald" end }
end
local function moves(species, level, badges, own)
  local list = National.moves({ species = species, level = level }, "GOLEM", 1, own or {}, env(badges))
  return table.concat(list, " ")
end
check(moves("GEODUDE", 12, 0) == "ROCK_THROW TACKLE DEFENSE_CURL DIG",
  "early: what it knows by level, then the best allowed: " .. moves("GEODUDE", 12, 0))
check(moves("GOLEM", 42, 8) == "EARTHQUAKE ROCK_SLIDE EXPLOSION DOUBLE_EDGE", "at the end: the best of each ladder")
check(not moves("GOLEM", 42, 5):match("EARTHQUAKE"), "a taught move over the badges' power is not allowed")
check(moves("GOLEM", 42, 5, { { species = "GOLEM", moves = { "EARTHQUAKE" } } }):match("^EARTHQUAKE"),
  "but for one it has in the game")
check(not moves("GOLEM", 12, 8):match("HYPER_BEAM"), "Hyper Beam never fills a set")

-- ---------------------------------------------------------------- the team
local BOSS, NAME = next(Bosses.of.emerald)
local real = Bosses.teams[NAME]
Bosses.teams[NAME] = { "GOLEM", "CROBAT", "STEELIX", "CROBAT", "GOLEM", "CROBAT" }
Ladders.CROBAT = Ladders.CROBAT or Ladders.GOLEM
local party = { { species = "NOSEPASS", level = 12, personality = 7 }, { species = "NOSEPASS", level = 15 } }
check(National.apply(BOSS, party, {}, env(0)) == 2, "as many as the REGIONAL team has")
check(party[1].species == "GEODUDE" and party[1].level == 12 and party[1].personality == 7, "in the slot's place")
check(party[2].species == "ZUBAT" and party[2].level == 15, "the ace goes last, at the last one's level")
check(party[1].adv_row.want == Ladders.GOLEM.want, "with the item that suits it noted down")
check(National.apply(-1, party, {}, env(0)) == 0, "a boss with no NATIONAL team keeps its own")
Bosses.keepsAce.emerald = { [BOSS] = true }
local ace = { species = "NOSEPASS", level = 15 }
party = { { species = "NOSEPASS", level = 12 }, ace }
National.apply(BOSS, party, {}, env(0))
check(party[1].species == "GEODUDE" and party[2] == ace, "one that keeps its REGIONAL ace changes only the rest")
Bosses.keepsAce.emerald = nil
Bosses.teams[NAME] = real

-- ---------------------------------------------------------------- the others
Classes.TEST = { "MAREEP", "LARVITAR:25", "GEODUDE" }
local pool = Foreign.pool("TEST", function(species) return species == "GEODUDE" end)
check(pool.MAREEP.level == 1 and pool.LARVITAR.level == 25 and not pool.GEODUDE, "only the ones out of the dex")
Classes.TEST = nil
check(next(Foreign.pool("NOBODY", function() return false end)) == nil, "a class without a list has none")

local function always() return 0 end
local function slots(team, seed) return table.concat(Foreign.slots(team, seed or always), " ") end
check(slots({ {}, {}, {} }) == "1 2", "never the last of several")
check(slots({ {} }) == "1", "the only one may change")
check(slots({ { moves = { "TACKLE" } }, {}, {} }) == "2", "nor one with moves of its own")
check(slots({ {}, {}, {}, {} }, function(slot) return slot end) == "3", "one in three")

local TYPES = { MAREEP = { "ELECTRIC" }, LARVITAR = { "ROCK" }, GEODUDE = { "ROCK" }, ZUBAT = { "POISON" } }
local function swapped(team, gymType)
  local changed = Foreign.swap(team, {
    seed = always, gymType = gymType, pool = pool,
    baseOf = function(species) return species end, types = function(species) return TYPES[species] end,
    grow = function(species) return species end,
    build = function(species, was) return { species = species, level = was.level } end,
  })
  return changed, team[1].species, team[1].level
end
local n, species, level = swapped({ { species = "GEODUDE", level = 30 }, { species = "ZUBAT", level = 30 } })
check(n == 1 and species == "LARVITAR" and level == 30, "one of its own type, at its level")
n, species = swapped({ { species = "GEODUDE", level = 10 }, { species = "ZUBAT", level = 10 } })
check(n == 1 and species == "MAREEP", "another when its type's is for later")
n, species = swapped({ { species = "GEODUDE", level = 10 }, { species = "ZUBAT", level = 10 } }, "ROCK")
check(n == 0 and species == "GEODUDE", "in a gym only the gym's type")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
