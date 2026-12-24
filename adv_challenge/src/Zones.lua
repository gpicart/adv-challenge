-- Where the ordinary trainers stand and what is wild there, read from
-- gen1recomp's Gen 3 modules (permission `engine_internals`), for
-- src/OrdinaryStep.lua.  Species go by the engine's names.
--
-- A trainer's map is the first one, by name, with a person whose script
-- starts that trainer's battle (the import's events and scripts,
-- `Space.bundle`).  A rematch team has another number and no map, so it
-- gets no extra.
local Zones = {}

local BATTLE_OPS = { trainerbattle = true, dotrainerbattle = true }
-- The grunts' classes, by the name the game shows.
Zones.TEAMS = { ["TEAM AQUA"] = true, ["TEAM MAGMA"] = true, ["TEAM ROCKET"] = true }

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

-- The species of a map's encounter table with their lowest level.
local function readWild(areas, into, name)
  for _, key in ipairs({ "land", "grass", "water", "rocks", "fishing" }) do
    for _, slot in ipairs(type(areas) == "table" and areas[key] and areas[key].slots or {}) do
      local species, level = name(slot.species), tonumber(slot.minLevel or slot.level) or 1
      if species then into[species] = math.min(into[species] or 100, level) end
    end
  end
  return into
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

  -- How many of the map's trainers' Pokemon are of each type.
  zones.typesOn = cached(function(map)
    local count = {}
    for _, t in ipairs(on[map] or {}) do
      for _, mon in ipairs(trainers[t.id].party) do
        for _, kind in ipairs(env.data.types(env.G3.speciesName(tonumber(mon.species)))) do
          count[kind] = (count[kind] or 0) + 1
        end
      end
    end
    return count
  end)
  zones.maps = on
end

local function addWild(zones, env)
  local Encounters = engine("encounters")
  local function name(id) return tonumber(id) and tonumber(id) > 0 and env.G3.speciesName(tonumber(id)) or nil end

  zones.wildOn = cached(function(map)
    return sortedKeys(readWild(Encounters.tableFor(map), {}, name))
  end)

  -- Every wild species of the game with its lowest level.
  local all
  function zones.wild()
    if all then return all end
    all = {}
    Encounters.ensureLoaded()
    for _, areas in pairs(Encounters._tables) do readWild(areas, all, name) end
    return all
  end
end

-- What each evil team's grunts use.
local function addTeams(zones, env, trainers)
  local classNames = env.classNames or {}
  local function classOf(row) return row.className or classNames[tonumber(row.class)] end
  zones.teamOf = cached(function(classId)
    if not Zones.TEAMS[classNames[tonumber(classId)] or ""] then return nil end
    local used = {}
    for _, row in pairs(trainers) do
      if classOf(row) == classNames[tonumber(classId)] then
        for _, mon in ipairs(row.party or {}) do used[env.G3.speciesName(tonumber(mon.species))] = true end
      end
    end
    return sortedKeys(used)
  end)
end

local function addLines(zones, env)
  local G3, levels = env.G3, env.TrainerLevels
  local species = levels.speciesData()

  function zones.baseOf(name)
    local line = env.data.preEvolutions(name)
    return line[#line] or name
  end

  -- The species a line is at a level, for the Pokemon `mon` of a trainer.
  function zones.grow(name, level, mon, seed)
    local id = env.Scaling.evolve(species, G3.speciesId(name), level, {
      everstone = mon.heldItem == "EVERSTONE", personality = mon.personality, seed = seed,
      stats = function(sp) return levels.stats(sp, level, mon) end,
    })
    return G3.speciesName(id)
  end
end

--   env.data                    src/GameData.lua's table
--   env.ordinary(id, row)       is this trainer neither a boss nor untouched?
--   env.seed(a, b)              Scaling.trainerSeed
--   env.G3, env.Extras, env.Scaling, env.TrainerLevels
function Zones.new(env)
  local zones, pack = {}, engine("scripting.trainers").pack()
  env.classNames = pack.classNames
  addMaps(zones, env, pack.trainers)
  addWild(zones, env)
  addTeams(zones, env, pack.trainers)
  addLines(zones, env)
  return zones
end

return Zones
