-- WILD SCALING on the map (src/SeenWild.lua) and its battle
-- (src/WildLevels.lua): run from the repository's root with
-- luajit adv_scaling/tests/seen_wild_test.lua.
package.path = "./?.lua;" .. package.path
local SeenWild = require("adv_scaling.src.SeenWild")
local WildLevels = require("adv_scaling.src.WildLevels")
local t = require("shared.tests.kit").new()
local check = t.check

-- A mod beside `other`, Vivid Worlds' stand-in; answers what it installed and
-- the filter it gave.
local function install(other)
  local ready, priority, filter, askedMap
  if other then
    other.exports.addSpawnFilter = other.exports.addSpawnFilter and function(_, fn)
      filter = fn
      return true
    end
  end
  local seen = SeenWild.install({
    id = "adv_scaling",
    find = function(id) return id == "wilds_of_hoenn" and other or nil end,
    events = { on = function(_, _, fn, at) ready, priority = fn, at end },
  }, function(encounter, mapId)
    askedMap = mapId
    if encounter.species == 41 then encounter.species, encounter.level = 42, 40 end
  end)
  ready()
  return seen, filter, priority, function() return askedMap end
end

local SEEN = { wildsOfHoenn = true }
local seen, filter, priority, askedMap = install({ exports = { addSpawnFilter = true } })
local zubat = filter({ species = 41, level = 8, personality = 77 }, { mapId = "CAVE" })
check(zubat.species == 42 and zubat.level == 40 and askedMap() == "CAVE", "raised as it appears, by its map")
check(priority < 0, "after the other mods' filters")
check(seen.raised(SEEN) and not seen.raised({}) and not seen.raised(nil), "only Vivid Worlds' battles are done")
check(seen.rolledSpecies({ species = 42, personality = 77 }) == 41, "it was rolled as a Zubat")
filter({ species = 7, level = 8, personality = 78 }, { mapId = "CAVE" })
check(seen.rolledSpecies({ personality = 78 }) == nil and seen.rolledSpecies({}) == nil
  and seen.rolledSpecies(nil) == nil, "nothing to say of the others")

check(not install(nil).raised(SEEN), "without Vivid Worlds the battle raises")
check(not install({ exports = {} }).raised(SEEN), "with one too old for filters too")

local memory = SeenWild.memory()
for i = 1, SeenWild.KEEP + 1 do memory.add(i, i) end
check(memory.get(1) == 1 and memory.get(SeenWild.KEEP + 1) == SeenWild.KEEP + 1, "the last ones are remembered")
for i = 1, SeenWild.KEEP do memory.add(1000 + i, i) end
check(memory.get(1) == nil, "the oldest are forgotten")

-- The battle: `options` is asked only when it has to raise.
local asked, started = 0, 0
local Bridge = { startWild = function() started = started + 1; return true end }
WildLevels.install(Bridge, function() asked = asked + 1; return { on = false } end, seen.raised)
Bridge.startWild(nil, nil, { species = 42, level = 40 }, SEEN)
check(started == 1 and asked == 0, "one from the map starts as it is")
Bridge.startWild(nil, nil, { species = 41, level = 8 }, {})
check(started == 2 and asked == 1, "any other is raised")

-- A guest of Advance Wild's goes by the guests' slots.
package.loaded["src.core.game3.runtime"] = { getSession = function() return { map = "CAVE" } end }
package.loaded["src.core.game3.encounters"] = { tableFor = function(id)
  return id == "CAVE" and { land = { slots = { { species = 41, minLevel = 6, maxLevel = 8 } } } } or nil
end }
local function raised(species, guests)
  local encounter = { species = species, level = 7 }
  WildLevels.apply(encounter, nil, { on = true, mapId = "CAVE", Scaling = require("adv_scaling.src.Scaling"),
    TrainerLevels = { reference = function() return 40 end }, guestsOf = guests and function() return guests end })
  return encounter.level
end
local GUESTS = { land = { { species = 50, minLevel = 6, maxLevel = 10 } } }
check(raised(41) == 29 and raised(41, GUESTS) == 29, "the map's own by its own slots")
check(raised(50) == 7 and raised(50, GUESTS) == 27, "a guest by the guests'")

t.finish()
