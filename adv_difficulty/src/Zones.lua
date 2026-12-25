-- Where the ordinary trainers stand and what they use, read from
-- gen1recomp's Gen 3 modules (permission `engine_internals`), for
-- src/OrdinaryStep.lua.  Species go by the engine's names.
--
-- A trainer's map is the first one, by name, with a person whose script
-- starts that trainer's battle (the import's events and scripts,
-- `Space.bundle`).  A rematch team has another number and no map, so it
-- gets no extra.
--
-- The dex: until the player has the National Dex (after the League in
-- Emerald, FireRed and LeafGreen; by trading in Ruby and Sapphire) no
-- Pokemon out of the game's own dex is brought or evolved into.
local Zones = {}

local BATTLE_OPS = { trainerbattle = true, dotrainerbattle = true }

local function engine(name) return require("src.core.game3." .. name) end

-- The trainer a person's script battles, or nil.
local function trainerIn(script)
  for _, row in ipairs(type(script) == "table" and script or {}) do
    if BATTLE_OPS[row.op] then return tonumber(row.trainer or row[1]) end
  end
  return nil
end

local function sortedKeys(t)
  local out = {}
  for key in pairs(t or {}) do out[#out + 1] = key end
  table.sort(out, function(a, b) return tostring(a) < tostring(b) end)
  return out
end

-- { [trainerId] = map } and { [map] = { { id, size }, ... } } of the
-- trainers `ordinary(id, row)` says yes to.
local function readMaps(bundle, trainers, ordinary)
  local mapOf, on = {}, {}
  for _, map in ipairs(sortedKeys(bundle.events)) do
    for _, person in ipairs(bundle.events[map].objects or {}) do
      local id = person.scriptKey and trainerIn(bundle.scripts[person.scriptKey])
      local row = id and trainers[id]
      if row and not mapOf[id] and row.party and #row.party > 0 and ordinary(id, row) then
        on[map] = on[map] or {}
        mapOf[id] = map
        table.insert(on[map], { id = id, size = #row.party })
      end
    end
  end
  return mapOf, on
end

-- Remembers `make(key)`'s answers.
local function cached(make)
  local store = {}
  return function(key)
    if store[key] == nil then store[key] = make(key) or false end
    return store[key] or nil
  end
end

local function addMaps(zones, env, trainers)
  local mapOf, on = readMaps(engine("scripting.space").ensureBundle(), trainers, env.ordinary)
  local chosen = cached(function(target)
    return cached(function(map)
      return env.Extras.chosen(on[map], target, function(id) return env.seed("extra", id) end)
    end)
  end)

  -- The trainer's map when it gets one more there, or nil.
  function zones.extraFor(trainerId, target)
    local map = mapOf[trainerId]
    return map and chosen(target)(map)[trainerId] and map or nil
  end

  -- How much of each type the map's trainers' Pokemon are; the first type
  -- counts a bit more: a gym of Geodude is Rock before Ground.
  zones.typesOn = cached(function(map)
    local count = {}
    for _, t in ipairs(on[map] or {}) do
      for _, mon in ipairs(trainers[t.id].party) do
        for i, kind in ipairs(env.data.types(env.G3.speciesName(tonumber(mon.species)))) do
          count[kind] = (count[kind] or 0) + (i == 1 and 11 or 10)
        end
      end
    end
    return count
  end)
  function zones.mapOf(trainerId) return mapOf[trainerId] end
  function zones.isGym(map) return map:find("_GYM", 1, true) ~= nil end
  zones.maps = on
end

-- { [species] = { count, level } }: how many Pokemon of the ordinary
-- trainers `wanted(row)` says yes to are of each species, and the lowest
-- level one has.
local function readUsed(env, trainers, wanted)
  local out = {}
  for id, row in pairs(trainers) do
    if env.ordinary(id, row) and wanted(row) then
      for _, mon in ipairs(row.party or {}) do
        local name = env.G3.speciesName(tonumber(mon.species))
        local use = out[name] or { count = 0, level = 100 }
        use.count, use.level = use.count + 1, math.min(use.level, tonumber(mon.level) or 100)
        out[name] = use
      end
    end
  end
  return out
end

-- Every class's name; a region's own classes only have theirs in the trainers'
-- rows.
local function classNames(pack)
  local out = {}
  for _, row in pairs(pack.trainers) do out[tonumber(row.class) or 0] = row.className end
  for id, name in pairs(pack.classNames or {}) do out[id] = name end
  return out
end

-- What the game's trainers use.  Classes go by the name the game shows: a
-- class has two numbers, one for men and one for women.
local function addUsed(zones, env, trainers)
  local names = env.classNames or {}
  local function nameOf(classId) return names[tonumber(classId)] end
  zones.className = nameOf
  zones.usedBy = cached(function(classId)
    return readUsed(env, trainers, function(row) return nameOf(row.class) == nameOf(classId) end)
  end)
  local all
  function zones.used()
    all = all or readUsed(env, trainers, function() return true end)
    return all
  end
end

-- Species, by number, as src/shared/Evolution.lua reads them, without the evolutions
-- out of the game's own dex.
local function regionalSpecies(all, inRegional)
  local out = {}
  for key, value in pairs(all) do out[key] = value end
  function out.evolutions(species)
    local rows = {}
    for _, row in ipairs(all.evolutions(species)) do
      if inRegional(row.into) then rows[#rows + 1] = row end
    end
    return rows
  end
  return out
end

local function addLines(zones, env)
  local G3, SpeciesData = env.G3, env.SpeciesData
  local Dex, PokedexData = engine("dex"), engine("pokedex_data")
  local function inRegional(id) return Dex.inRegional(id, env.game) end
  local all = SpeciesData.new()
  local regional = regionalSpecies(all, inRegional)

  function zones.baseOf(name)
    local line = env.data.preEvolutions(name)
    return line[#line] or name
  end

  function zones.inRegional(name) return inRegional(G3.speciesId(name)) end

  -- Could the player have this species in the dex by now?
  function zones.inDex(name)
    return PokedexData.isNationalUnlocked() or inRegional(G3.speciesId(name))
  end

  -- What a species is at a level, for the Pokemon `mon` of a trainer; on
  -- NATIONAL (`anyDex`) by all its evolutions.
  function zones.grow(name, level, mon, seed, anyDex)
    local species = (anyDex or PokedexData.isNationalUnlocked()) and all or regional
    local id = env.Evolution.evolve(species, G3.speciesId(name), level, {
      everstone = mon.heldItem == "EVERSTONE", personality = mon.personality, seed = seed,
      stats = function(sp) return SpeciesData.stats(sp, level, mon) end,
    })
    return G3.speciesName(id)
  end
end

--   env.data                    src/shared/GameData.lua's table
--   env.game                    whose regional dex counts
--   env.ordinary(id, row)       is this trainer one of these zones' (of the
--                               region they are for), and neither a boss nor
--                               untouched?
--   env.seed(a, b)              Evolution.trainerSeed
--   env.G3, env.Extras, env.Evolution, env.SpeciesData
function Zones.new(env)
  local zones, pack = {}, engine("scripting.trainers").pack()
  env.classNames = classNames(pack)
  addMaps(zones, env, pack.trainers)
  addUsed(zones, env, pack.trainers)
  addLines(zones, env)
  return zones
end

return Zones
