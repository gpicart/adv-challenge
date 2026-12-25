-- What a trainer's or a wild Pokemon is at a level, for Advance Scaling's
-- raised teams and the difficulty's ordinary trainers.
--
-- Evolving on the way:
--   * A level evolution happens when the raised level reaches it, even if
--     the ROM's level was already past it (catch-up: a Taillow 20 raised to
--     40 is a Swellow).  Tyrogue goes by its stats at the new level,
--     Wurmple by its personality (as the game does), Nincada becomes a
--     Ninjask (a trainer never gets the Shedinja).
--   * Any other evolution (stone, trade, friendship, Feebas' beauty) counts
--     from a fixed level, Evolution.otherLevel: a baby 15, a stone or
--     friendship 30, a trade or beauty 37; never sooner than ten levels
--     after the level the species itself was reached at, so a chain never
--     jumps two stages at once (Golbat, reached at 22, is not a Crobat
--     before 32).  Only when the species has one possible target, or a
--     fixed one (FIXED_TARGETS: Gloom Vileplume, Poliwhirl Poliwrath,
--     Clamperl and Eevee one of theirs by a hash of the trainer, the same
--     every battle).  Slowpoke's level evolution (Slowbro, 37) comes before
--     its trade.
--   * Never with an Everstone.
--
-- Pure Lua.
local Evolution = {}

-- pret's EVO_* (include/constants/pokemon.h), the same in the five games.
Evolution.EVO = {
  FRIENDSHIP = 1, FRIENDSHIP_DAY = 2, FRIENDSHIP_NIGHT = 3, LEVEL = 4,
  TRADE = 5, TRADE_ITEM = 6, ITEM = 7,
  LEVEL_ATK_GT_DEF = 8, LEVEL_ATK_EQ_DEF = 9, LEVEL_ATK_LT_DEF = 10,
  LEVEL_SILCOON = 11, LEVEL_CASCOON = 12, LEVEL_NINJASK = 13, LEVEL_SHEDINJA = 14,
  BEAUTY = 15,
}
local EVO = Evolution.EVO

-- Evolving on the way.
Evolution.EVOLVE_LEVEL = 34
Evolution.OTHER_LEVELS = {
  [EVO.ITEM] = 30,
  [EVO.FRIENDSHIP] = 30, [EVO.FRIENDSHIP_DAY] = 30, [EVO.FRIENDSHIP_NIGHT] = 30,
  [EVO.TRADE] = 37, [EVO.TRADE_ITEM] = 37, [EVO.BEAUTY] = 37,
}
Evolution.BABY_LEVEL = 15
-- Babies whose evolution is not by level (by friendship).
Evolution.BABIES = { PICHU = true, CLEFFA = true, IGGLYBUFF = true, TOGEPI = true, AZURILL = true }
Evolution.STAGE_GAP = 10
Evolution.FIXED_TARGETS = {
  GLOOM = "VILEPLUME",
  POLIWHIRL = "POLIWRATH",
  CLAMPERL = { "HUNTAIL", "GOREBYSS" },
  EEVEE = { "JOLTEON", "VAPOREON", "FLAREON", "ESPEON", "UMBREON" },
}
-- Rows that are level rows (the level is the row's parameter).
local LEVEL_ROWS = {
  [EVO.LEVEL] = true, [EVO.LEVEL_NINJASK] = true,
  [EVO.LEVEL_SILCOON] = true, [EVO.LEVEL_CASCOON] = true,
}
local STAT_ROWS = {
  [EVO.LEVEL_ATK_GT_DEF] = true, [EVO.LEVEL_ATK_EQ_DEF] = true, [EVO.LEVEL_ATK_LT_DEF] = true,
}

local floor = math.floor

-- `data` gives the species:
--   data.evolutions(species)  rows { method, param, into } (numbers)
--   data.name(species)        pret's name (VILEPLUME), for the tables above
--   data.id(name)             and back
--   data.species()            every species number (the pre-evolution index)

-- Every species that evolves into another, with the row: built once per
-- `data`.
local fromCache = setmetatable({}, { __mode = "k" })
local function preEvolutions(data, species)
  local index = fromCache[data]
  if not index then
    index = {}
    for _, sp in ipairs(data.species()) do
      for _, row in ipairs(data.evolutions(sp) or {}) do
        if row.into and row.into ~= sp and row.method ~= EVO.LEVEL_SHEDINJA then
          local list = index[row.into] or {}
          list[#list + 1] = { species = sp, row = row }
          index[row.into] = list
        end
      end
    end
    fromCache[data] = index
  end
  return index[species] or {}
end

-- The level a trainer's Pokemon reaches `species` at by these rules (the
-- lowest of its pre-evolutions' rows), or nil for a first stage.
function Evolution.reachLevel(data, species, depth)
  depth = depth or 0
  if depth > 3 then return nil end
  local best
  for _, pre in ipairs(preEvolutions(data, species)) do
    local row = pre.row
    local level
    if LEVEL_ROWS[row.method] or STAT_ROWS[row.method] then
      level = tonumber(row.param)
    else
      level = Evolution.otherLevel(data, pre.species, row, depth + 1)
    end
    if level and (not best or level < best) then best = level end
  end
  return best
end

-- The level a row that is not a level row counts from.
function Evolution.otherLevel(data, species, row, depth)
  local level = (Evolution.BABIES[data.name(species) or ""] and Evolution.BABY_LEVEL)
    or Evolution.OTHER_LEVELS[row and row.method] or Evolution.EVOLVE_LEVEL
  local reach = Evolution.reachLevel(data, species, depth)
  if reach then level = math.max(level, reach + Evolution.STAGE_GAP) end
  return level
end

-- One number per trainer, for the fixed targets.
function Evolution.trainerSeed(classId, trainerId)
  local text = tostring(classId) .. "/" .. tostring(trainerId)
  local h = 0
  for i = 1, #text do h = (h * 31 + text:byte(i)) % 1000003 end
  return h
end

-- The fixed target (a name) of a species with several, for one trainer,
-- or nil.
function Evolution.fixedTarget(name, seed)
  local t = Evolution.FIXED_TARGETS[name or ""]
  if type(t) == "table" then
    if #t == 0 then return nil end
    return t[(math.abs(floor(tonumber(seed) or 0)) % #t) + 1]
  end
  return t
end

-- Tyrogue's rows against its stats at the new level.
local function statMatches(method, stats)
  local a = stats and tonumber(stats.attack)
  local d = stats and tonumber(stats.defense)
  if not (a and d) then return method == EVO.LEVEL_ATK_EQ_DEF end
  if method == EVO.LEVEL_ATK_GT_DEF then return a > d end
  if method == EVO.LEVEL_ATK_LT_DEF then return a < d end
  return a == d
end

-- Wurmple: pokeemerald/src/pokemon.c GetEvolutionTargetSpecies, the upper
-- half of the personality mod 10, 0-4 Silcoon, 5-9 Cascoon.
function Evolution.wurmpleSilcoon(personality)
  local upper = floor((tonumber(personality) or 0) / 65536) % 65536
  return upper % 10 <= 4
end

-- The level row reached (Wurmple's by personality, Tyrogue's by stats).
local function levelTarget(rows, species, to, opts)
  for _, row in ipairs(rows) do
    local level = tonumber(row.param)
    if LEVEL_ROWS[row.method] and level and to >= level and row.into then
      local ok = true
      if row.method == EVO.LEVEL_SILCOON then ok = Evolution.wurmpleSilcoon(opts.personality) end
      if row.method == EVO.LEVEL_CASCOON then ok = not Evolution.wurmpleSilcoon(opts.personality) end
      if ok then return row.into end
    end
  end
  for _, row in ipairs(rows) do
    local level = tonumber(row.param)
    if STAT_ROWS[row.method] and level and to >= level and row.into
      and statMatches(row.method, opts.stats and opts.stats(species)) then
      return row.into
    end
  end
  return nil
end

-- The one target of the other rows (stone, trade, friendship, beauty), or
-- the fixed one of a species with several, or nil.
local function otherTarget(data, rows, species, seed)
  local targets, n = {}, 0
  for _, row in ipairs(rows) do
    if row.into and Evolution.OTHER_LEVELS[row.method] and not targets[row.into] then
      targets[row.into] = true
      n = n + 1
    end
  end
  if n == 1 then return next(targets) end
  local fixed = Evolution.fixedTarget(data.name(species), seed)
  local id = fixed and data.id(fixed)
  if id and targets[id] then return id end
  return nil
end

-- One step: the species `species` turns into at level `to`, or nil.
--   opts.seed          the trainer's number (fixed targets)
--   opts.personality   the Pokemon's (Wurmple)
--   opts.stats         function(species) -> its stats at `to` (Tyrogue)
function Evolution.evolveStep(data, species, to, opts)
  opts = opts or {}
  local rows = data.evolutions(species) or {}
  if #rows == 0 then return nil end
  local into = levelTarget(rows, species, to, opts)
  if into then return into end
  local only = otherTarget(data, rows, species, opts.seed)
  if not only then return nil end
  -- Several rows to the target: the lowest of their levels.
  local level
  for _, row in ipairs(rows) do
    if row.into == only and Evolution.OTHER_LEVELS[row.method] then
      local l = Evolution.otherLevel(data, species, row)
      if not level or l < level then level = l end
    end
  end
  if level and to >= level then return only end
  return nil
end

-- The species a trainer's Pokemon is at level `to`, the whole chain
-- (Mudkip to 40 is a Swampert).  opts as evolveStep, and opts.everstone.
function Evolution.evolve(data, species, to, opts)
  opts = opts or {}
  if opts.everstone then return species end
  local current = species
  for _ = 1, 3 do
    local nextSpecies = Evolution.evolveStep(data, current, to, opts)
    if not nextSpecies or nextSpecies == current then break end
    current = nextSpecies
  end
  return current
end

return Evolution
