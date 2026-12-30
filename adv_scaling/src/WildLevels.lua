-- WILD SCALING on a real battle: the engine's side of src/Scaling.lua's
-- wild rules (PR 6).
--
-- Where: every wild battle starts through one engine function,
-- src/core/game3/battle_bridge.lua `BattleBridge.startWild` (a step in the
-- grass or on the water, Sweet Scent, Rock Smash, the rods, and the
-- scripted battles: legendaries, Snorlax, Sudowoodo, item-ball Electrode,
-- Kecleon...).  WildLevels.install wraps it (permission engine_internals)
-- and raises the Pokemon before the battle builds it.  One place covers
-- every kind of roll, where the `encounter.*` hooks would need one each
-- (and Rock Smash and the scripted battles have none).
--
-- The ones Vivid Worlds shows on the map are raised when they appear, and
-- left as they are here (src/SeenWild.lua).
--
-- The engine hands the encounter as { species = <number>, level, item };
-- the slot it came from is found back in the map's encounter table
-- (Scaling.findSlot): its area's highest level and whether it is rare.
local WildLevels = {}

local function engine(name)
  return require("src.core.game3." .. name)
end

-- Battles never raised (opts and encounter flags of BattleBridge.start).
WildLevels.LEFT_ALONE = {
  "roamer", "pyramid", "pike", "frontier", "link", "safariTutorial",
  "oldManTutorial", "tutorialKind", "firstBattle", "firstBattleKind",
}

local function leftAlone(encounter, opts)
  for _, key in ipairs(WildLevels.LEFT_ALONE) do
    if (opts and opts[key]) or (type(encounter) == "table" and encounter[key]) then return true end
  end
  return false
end

-- The map the player stands on (or `mapId`), and its encounter table (or
-- `areas`).
local function currentMap(mapId, areas)
  local session = engine("runtime").getSession()
  mapId = mapId or session and session.map
  if not mapId then
    local Map = package.loaded["src.core.game3.map"]
    mapId = Map and Map.current
  end
  if areas then return mapId, areas end
  local ok, found = pcall(function() return engine("encounters").tableFor(mapId) end)
  return mapId, ok and found or nil
end

-- The table its slot is looked for in: the map's own or, for a guest of
-- Advance Wild's, the guests' (`fields`: the lists of slots by area).
local function tableOf(Scaling, areas, fields, species, level)
  if not fields or Scaling.findSlot(areas, species, level) then return areas end
  local guests = {}
  for area, slots in pairs(fields) do guests[area] = { slots = slots } end
  return guests
end

-- Raise an encounter (changed in place).
--   opts.on          WILD SCALING
--   opts.scaleFrom   SCALE FROM
--   opts.Scaling, opts.TrainerLevels, opts.data
--   opts.mapId, opts.guestsOf   for one that appears on the map: where, and
--                    the guests' slots of a map's table (in a battle Advance
--                    Wild puts them in the table itself)
--   opts.areas, opts.reference   its table and the level it follows, when
--                    they are known already (WildLevels.preview)
-- An encounter with `keepSpecies` goes up without evolving: Advance DexNav's
-- call of the one that lives on the map.
-- Returns true when it was raised.
function WildLevels.apply(encounter, battleOpts, opts)
  if not opts.on or type(encounter) ~= "table" or leftAlone(encounter, battleOpts) then return false end
  local species = tonumber(encounter.species or encounter.id)
  local level = tonumber(encounter.level)
  if not (species and level) then return false end
  local Scaling = opts.Scaling
  local mapId, areas = currentMap(opts.mapId, opts.areas)
  local roll = { species = species, level = level, personality = encounter.personality }
  local raised = Scaling.raiseWild(roll, {
    areas = tableOf(Scaling, areas, areas and opts.guestsOf and opts.guestsOf(areas), species, level),
    scripted = (battleOpts and (battleOpts.wildScripted or battleOpts.legendary))
      or encounter.wildScripted or encounter.legendary or encounter.specialWild,
    keepSpecies = encounter.keepSpecies,
    reference = opts.reference or opts.TrainerLevels.reference(opts.scaleFrom, Scaling),
    data = opts.data, mapId = mapId,
  })
  if not raised then return false end
  encounter.level = roll.level
  if roll.evolvedFrom then
    if encounter.id ~= nil and encounter.species == nil then encounter.id = roll.species
    else encounter.species = roll.species end
  end
  -- Moves of the species at its new level, as the battle builds them.
  encounter.moves, encounter.pp, encounter.maxPp = nil, nil, nil
  -- Stats come from the level when the battle builds the Pokemon.
  for _, key in ipairs({ "hp", "maxHp", "attack", "defense", "speed", "spAtk", "spDef",
      "atk", "def", "spe", "spa", "spd" }) do
    encounter[key] = nil
  end
  return true
end

-- What the wild ones of `areas`, a map's encounter table, are in a battle: a
-- function (species, level) that answers both as they would be there.  Nil
-- with WILD SCALING off.  `opts` as for WildLevels.apply.
function WildLevels.preview(areas, opts)
  if not opts.on then return nil end
  opts.areas, opts.reference = areas, opts.TrainerLevels.reference(opts.scaleFrom, opts.Scaling)
  return function(species, level)
    local encounter = { species = species, level = level }
    WildLevels.apply(encounter, nil, opts)
    return encounter.species, encounter.level
  end
end

-- Wraps BattleBridge.startWild once.  `options()` answers the opts of
-- WildLevels.apply for the battle being started; `raised(battleOpts)`,
-- whether its Pokemon was raised on the map.
function WildLevels.install(BattleBridge, options, raised)
  if type(BattleBridge) ~= "table" or type(BattleBridge.startWild) ~= "function" then return false end
  local original = BattleBridge._advScalingStartWild or BattleBridge.startWild
  BattleBridge._advScalingStartWild = original
  BattleBridge.startWild = function(mod, game, encounter, battleOpts, ...)
    if raised(battleOpts) then return original(mod, game, encounter, battleOpts, ...) end
    local ok, err = pcall(WildLevels.apply, encounter, battleOpts, options())
    if not ok then print("[adv_scaling] wild level left as rolled: " .. tostring(err)) end
    return original(mod, game, encounter, battleOpts, ...)
  end
  return true
end

return WildLevels
