-- WILD SCALING for wild Pokemon that are seen on the map before their battle.
--
-- Vivid Worlds (wilds_of_hoenn, by poooooby) draws each wild Pokemon when it
-- appears, and the battle comes later.  One raised in the battle could be
-- another species there: a Zubat on the map, a Golbat in the battle.  So
-- theirs are raised when they appear, through the filter Vivid Worlds offers,
-- and not again in the battle.
--
-- The filter is added after the other mods' (LAST), as their work goes by the
-- species the map rolled: Advance DexNav's chain and Advance Shiny.
local SeenWild = {}

local VIVID_WORLDS = "wilds_of_hoenn"
SeenWild.LAST = -100
-- How many of the evolved ones are remembered, at the least.
SeenWild.KEEP = 256

-- What each evolved one was rolled as, by its personality, which it keeps in
-- its battle.  The oldest are forgotten.
function SeenWild.memory()
  local new, old, count = {}, {}, 0
  local memory = {}
  function memory.add(personality, species)
    if count >= SeenWild.KEEP then new, old, count = {}, new, 0 end
    new[personality], count = species, count + 1
  end
  function memory.get(personality) return new[personality] or old[personality] end
  return memory
end

-- `raise(encounter, mapId)` changes one that appears.  Answers
-- { raised(opts), rolledSpecies(encounter) }: whether the wild battle that
-- starts with `opts` is with one of those, and the species one was before it
-- evolved, nil when it did not.
function SeenWild.install(mod, raise)
  local added, memory = false, SeenWild.memory()
  local function filter(encounter, info)
    local species = encounter.species
    raise(encounter, info and info.mapId)
    if encounter.species ~= species and encounter.personality then memory.add(encounter.personality, species) end
    return encounter
  end
  mod.events:on("game.ready", function()
    local other = mod.find(VIVID_WORLDS)
    local add = other and other.exports and other.exports.addSpawnFilter
    added = add ~= nil and add(mod.id, filter) == true
  end, SeenWild.LAST)
  local seen = {}
  function seen.raised(opts) return added and opts ~= nil and opts.wildsOfHoenn == true end
  function seen.rolledSpecies(encounter)
    return type(encounter) == "table" and encounter.personality and memory.get(encounter.personality) or nil
  end
  return seen
end

return SeenWild
