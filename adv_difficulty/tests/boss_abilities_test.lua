-- Who gets an ability of the later games (src/BossAbilities.lua): run from
-- the repository's root with luajit adv_difficulty/tests/boss_abilities_test.lua.
package.path = "./?.lua;" .. package.path
local BossAbilities = require("adv_difficulty.src.BossAbilities")
local BossStep = require("adv_difficulty.src.BossStep")
local Legal = require("adv_difficulty.src.Legal")
local Teams = require("adv_difficulty.src.Teams")
local t = require("shared.tests.kit").new()

-- Every step of the badges, before the League.
local STEPS = {
  normal = { [0] = "none", [3] = "none", [8] = "none" },
  hard = { [0] = "none", [2] = "none", [3] = "none", [5] = "none", [6] = "signature", [8] = "signature",
    [16] = "signature" },
  ultra = { [0] = "none", [2] = "none", [3] = "signature", [5] = "signature", [6] = "all", [8] = "all" },
}
for difficulty, steps in pairs(STEPS) do
  for badges, want in pairs(steps) do
    local got = BossAbilities.reach(difficulty, badges, false) or "none"
    t.check(got == want, ("%s with %d badges: %s"):format(difficulty, badges, got))
  end
end
t.check(BossAbilities.reach("normal", 8, true) == nil, "NORMAL never, not after the League")
t.check(BossAbilities.reach("hard", 8, true) == "all" and BossAbilities.reach("ultra", 8, true) == "all",
  "after the League all of them")

-- A made-up list, and what each species can have.
local HAS = {
  DRAGONITE = { MULTISCALE = true }, NIDOKING = { SHEER_FORCE = true, RIVALRY = true },
  TORCHIC = { SPEED_BOOST = true }, ALAKAZAM = { MAGIC_GUARD = true },
}
BossAbilities.WORTH = { DRAGONITE = "MULTISCALE", NIDOKING = "SHEER_FORCE", ALAKAZAM = "MAGIC_GUARD",
  GENGAR = "CURSED_BODY" }
local function env(reach)
  return { reach = reach, laterAbilities = function(species) return HAS[species] or {} end,
    giveAbility = function(mon, name)
      if not (HAS[mon.species] or {})[name] then return false end
      mon.marked = name
      return true
    end }
end
local function given(party, reach)
  BossAbilities.apply(party, env(reach))
  local out = {}
  for i, mon in ipairs(party) do
    t.check(mon.marked == mon.adv_later, "its name with its mark")
    out[i] = mon.adv_later or "-"
  end
  return table.concat(out, " ")
end
local function team(later)
  return { { species = "NIDOKING", adv_row = { later = later } }, { species = "RATTATA" }, { species = "DRAGONITE" },
    { species = "GENGAR" } }
end

t.check(given(team(), nil) == "- - - -", "none yet")
t.check(given(team("RIVALRY"), "signature") == "RIVALRY - - -", "the written one only")
t.check(given(team(), "signature") == "- - MULTISCALE -", "without it, the last of the list that can have it")
t.check(given(team("RIVALRY"), "all") == "RIVALRY - MULTISCALE -", "all, the written one as it is")
t.check(given({ { species = "RATTATA" } }, "signature") == "-" and given({ { species = "RATTATA" } }, "all") == "-",
  "nobody to have it")
t.check(given({ { species = "NIDOKING", adv_row = { later = "SPEED_BOOST" } } }, "signature") == "SHEER_FORCE",
  "evolved into one that lacks it: its species' in the list")
t.check(given({ { species = "TORCHIC", adv_row = { later = "MAGIC_GUARD" } } }, "all") == "-", "and if not, none")

-- The species the boss's table names, before the last of the list.
local function namedOne(party, species)
  local e = env("signature")
  e.signature = species
  e.isOrWas = function(from, now) return from == now or from == "KADABRA" and now == "ALAKAZAM" end
  BossAbilities.apply(party, e)
  local out = {}
  for i, mon in ipairs(party) do out[i] = mon.adv_later or "-" end
  return table.concat(out, " ")
end
local function names(...)
  local out = {}
  for i, species in ipairs({ ... }) do out[i] = { species = species } end
  return out
end
t.check(namedOne(names("NIDOKING", "DRAGONITE"), "NIDOKING") == "SHEER_FORCE -", "the one its table names")
t.check(namedOne(names("DRAGONITE", "NIDOKING", "DRAGONITE"), "DRAGONITE") == "- - MULTISCALE", "of two, the last")
t.check(namedOne(names("ALAKAZAM", "DRAGONITE"), "KADABRA") == "MAGIC_GUARD -", "evolved since")
t.check(namedOne(names("NIDOKING", "DRAGONITE"), "TANGELA") == "- MULTISCALE", "not in the team: the last of the list")

-- Moves and an item for the ability.
local function equipped(known, items, later)
  BossAbilities.WORTH.NIDOKING = { "SHEER_FORCE", item = "LIFE_ORB",
    moves = "EARTH_POWER/DIG SLUDGE_BOMB ICE_BEAM DIG" }
  local e, mon = env("all"), { species = "NIDOKING", moves = { "TACKLE", "DIG", "PECK", "THRASH" },
    moveIds = { 1 }, heldItem = "ORAN_BERRY", adv_row = { later = later } }
  e.known = function() return known end
  e.moves = function(m) return m.moves end
  e.itemExists = function() return items end
  BossAbilities.apply({ mon }, e)
  return table.concat(mon.moves, " ") .. " " .. mon.heldItem, mon
end
local got, first = equipped({ EARTH_POWER = true, SLUDGE_BOMB = true, ICE_BEAM = true, DIG = true }, true)
t.check(got == "EARTH_POWER SLUDGE_BOMB ICE_BEAM DIG LIFE_ORB" and first.moveIds == nil, "all of them: " .. got)
got = equipped({ DIG = true }, true)
t.check(got == "DIG TACKLE PECK THRASH LIFE_ORB", "what it may have, then its own, none twice: " .. got)
got = equipped({}, false)
t.check(got == "TACKLE DIG PECK THRASH ORAN_BERRY", "nothing it can have: as it was: " .. got)
got = equipped({ EARTH_POWER = true }, true, "RIVALRY")
t.check(got == "TACKLE DIG PECK THRASH ORAN_BERRY", "not with another ability: " .. got)

-- Moves for the bosses of one table only.
local function inTable(name)
  BossAbilities.WORTH.NIDOKING = { "SHEER_FORCE", only = "emerald", moves = "DIG" }
  local e, mon = env("all"), { species = "NIDOKING", moves = { "TACKLE" } }
  e.table, e.known, e.moves = name, function() return { DIG = true } end, function(m) return m.moves end
  BossAbilities.apply({ mon }, e)
  return mon.adv_later .. " " .. table.concat(mon.moves, " ")
end
t.check(inTable("emerald") == "SHEER_FORCE DIG TACKLE", "its table's: " .. inTable("emerald"))
t.check(inTable("rs") == "SHEER_FORCE TACKLE", "elsewhere the ability with its own moves: " .. inTable("rs"))
BossAbilities.WORTH.NIDOKING = "SHEER_FORCE"

-- What one table's bosses have instead.
local function inJohto(species, row)
  local e, mon = env("all"), { species = species, adv_row = row }
  e.table = "johto"
  BossAbilities.apply({ mon }, e)
  return mon.adv_later
end
local worthIn = BossAbilities.WORTH_IN
BossAbilities.WORTH_IN = { johto = { NIDOKING = false, ALAKAZAM = "SYNCHRONIZE", TORCHIC = "SPEED_BOOST" } }
t.check(inJohto("NIDOKING") == nil, "none there")
t.check(inJohto("ALAKAZAM") == nil and inJohto("TORCHIC") == "SPEED_BOOST", "its own, before the list's")
t.check(inJohto("DRAGONITE") == "MULTISCALE", "the list's when it has nothing to say")
t.check(inJohto("DRAGONITE", { later = false }) == nil, "none for the row that says so")
BossAbilities.WORTH_IN = worthIn

-- In the step of a boss: before what it holds, by the badges of all regions.
local function stepData(badges, league, installed)
  local base = { hp = 60, atk = 60, def = 60, spe = 60, spa = 60, spd = 60 }
  local data = {
    badges = function() return 0 end, moveBadges = function() return 0 end,
    itemBadges = function() return badges end, league = function() return league end,
    game = function() return "emerald" end, base = function() return base end, evolutions = function() return {} end,
    preEvolutions = function() return {} end, levelMoves = function() return {} end,
    machineMoves = function() return {} end, tutorMoves = function() return {} end, eggMoves = function() return {} end,
    abilities = function() return { "THICK_FAT" } end, abilitySlot = function() end, types = function() return {} end,
    moves = function(mon) return mon.moves or {} end, categoryOf = function() return "physical" end,
    moveType = function() return "NORMAL", 60 end, itemExists = function() return false end,
    weakTo = function() return {} end, move = function() return nil end, moveExists = function() return false end,
  }
  if installed then
    local e = env()
    data.laterAbilities, data.giveAbility = e.laterAbilities, e.giveAbility
  end
  return data
end
local tables = BossAbilities.TABLES
t.check(tables.frlg and tables.emerald and tables.rs and tables.johto and not tables.rocket, "whose bosses have them")
BossAbilities.TABLES = { emerald = true }
local function boss(difficulty, badges, league, installed)
  local party = { { species = "ALAKAZAM", level = 50, moves = { "TACKLE" }, personality = 0 },
    { species = "DRAGONITE", level = 50, moves = { "TACKLE" }, personality = 0 } }
  BossStep.apply(1, 1, party, { difficulty = difficulty, written = true, data = stepData(badges, league, installed),
    isBoss = function() return true end })
  return (party[1].adv_later or "-") .. " " .. (party[2].adv_later or "-")
end
t.check(boss("hard", 6, false, true) == "- MULTISCALE", "HARD, 6 badges: " .. boss("hard", 6, false, true))
t.check(boss("hard", 5, false, true) == "- -" and boss("normal", 8, true, true) == "- -", "not sooner, nor on NORMAL")
t.check(boss("hard", 8, true, true) == "MAGIC_GUARD MULTISCALE", "HARD after the League")
t.check(boss("ultra", 8, true, false) == "- -", "nor without Advance Items")

BossAbilities.TABLES = { frlg = true }
t.check(boss("ultra", 8, true, true) == "- -", "nor in a table that is not approved yet")
BossAbilities.TABLES = tables

-- Who each boss is known by.
for _, name in ipairs({ "frlg", "emerald", "rs", "johto" }) do
  Teams.register(name, require("adv_difficulty.src.teams." .. name))
end
t.check(Teams.signatureOf("leafgreen", 413) == "DRAGONITE" and Teams.signatureOf("firered", 414) == nil
  and Teams.signatureOf("emerald", 413) == nil, "Kanto's")
t.check(Teams.signatureOf("emerald", 272) == "KINGDRA" and Teams.signatureOf("ruby", 272) == nil
  and Teams.signatureOf("sapphire", 34) == "SHARPEDO", "Hoenn's, JUAN's in Emerald and WALLACE's in Ruby")

t.check(Teams.signatureOf("johto", "SILVER 26") == "KADABRA" and Teams.signatureOf("johto", "CLAIR") == nil
  and Teams.signatureOf("johto", "RED") == "ESPEON", "Johto's, by name")

-- Legality.
local function problems(later, installed)
  local data = { exists = function() return true end, moveExists = function() return true end,
    laterAbilities = installed and env().laterAbilities or nil }
  return #Legal.problems({ species = "NIDOKING", later = later }, 50, data)
end
t.check(problems("SHEER_FORCE", true) == 0 and problems("MULTISCALE", true) == 1, "one of its species'")
t.check(problems("MULTISCALE", false) == 0, "without Advance Items nobody can say")
t.finish()
