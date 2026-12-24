-- LEVEL SCALING for trainers (docs/dev/challenge-plan.md, "Scaling", PR 5).
--
-- Crystal's rules (gleaming-crystal-mods' gleaming_scaling), written again
-- for the Gen 3 games.  Nothing is stored: every number is worked out when
-- a trainer's team is built, so an option changed in the middle of a game
-- only changes the next battle.
--
-- The reference: the floor of the mean of the three highest levels among
-- the player's Pokemon (SCALE FROM PARTY: the party; PARTY+BOX: the party
-- and the PC boxes), eggs left out, fainted Pokemon counted; with fewer
-- than three, the mean of those there are.
--
-- LEVEL SCALING:
--   OFF     the ROM's levels.
--   BOSSES  a boss's team goes up by max(0, reference + 2 - its highest).
--   ALL     and any other trainer's by max(0, reference - 5 - its highest).
-- Every Pokemon of a team goes up by the same amount, at most to 100,
-- never down.
--
-- Evolving on the way:
--   * A level evolution happens when the raised level reaches it, even if
--     the ROM's level was already past it (catch-up: a Taillow 20 raised to
--     40 is a Swellow).  Tyrogue goes by its stats at the new level,
--     Wurmple by its personality (as the game does), Nincada becomes a
--     Ninjask (a trainer never gets the Shedinja).
--   * Any other evolution (stone, trade, friendship, Feebas' beauty) counts
--     from a fixed level, Scaling.otherLevel: a baby 15, a stone or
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
-- Moves: a Pokemon the ROM gives no moves for takes the moves of its new
-- species at its new level (the game builds them).  One the ROM gives moves
-- for keeps them and learns at most two of the level moves met on the way
-- (Scaling.addMoves).
--
-- Pure Lua: the game's data comes through `env` (see Scaling.trainerParty).
local Scaling = {}

Scaling.BOSS_MARGIN = 2
Scaling.TRAINER_MARGIN = -5
Scaling.MAX_LEVEL = 100

-- The option values (src/Settings.lua).
Scaling.OFF, Scaling.BOSSES, Scaling.ALL = "off", "bosses", "all"
Scaling.PARTY, Scaling.BOXES = "party", "boxes"

-- pret's EVO_* (include/constants/pokemon.h), the same in the five games.
Scaling.EVO = {
  FRIENDSHIP = 1, FRIENDSHIP_DAY = 2, FRIENDSHIP_NIGHT = 3, LEVEL = 4,
  TRADE = 5, TRADE_ITEM = 6, ITEM = 7,
  LEVEL_ATK_GT_DEF = 8, LEVEL_ATK_EQ_DEF = 9, LEVEL_ATK_LT_DEF = 10,
  LEVEL_SILCOON = 11, LEVEL_CASCOON = 12, LEVEL_NINJASK = 13, LEVEL_SHEDINJA = 14,
  BEAUTY = 15,
}
local EVO = Scaling.EVO

-- Evolving on the way.
Scaling.EVOLVE_LEVEL = 34
Scaling.OTHER_LEVELS = {
  [EVO.ITEM] = 30,
  [EVO.FRIENDSHIP] = 30, [EVO.FRIENDSHIP_DAY] = 30, [EVO.FRIENDSHIP_NIGHT] = 30,
  [EVO.TRADE] = 37, [EVO.TRADE_ITEM] = 37, [EVO.BEAUTY] = 37,
}
Scaling.BABY_LEVEL = 15
-- Babies whose evolution is not by level (by friendship).
Scaling.BABIES = { PICHU = true, CLEFFA = true, IGGLYBUFF = true, TOGEPI = true, AZURILL = true }
Scaling.STAGE_GAP = 10
Scaling.FIXED_TARGETS = {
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

-- ------------------------------------------------------------ the raise

-- The reference from a list of Pokemon (tables with `level`; `isEgg` ones
-- left out).
function Scaling.referenceOf(mons)
  local levels = {}
  for _, mon in ipairs(mons) do
    if type(mon) == "table" and not mon.isEgg and tonumber(mon.level) then
      levels[#levels + 1] = tonumber(mon.level)
    end
  end
  if #levels == 0 then return 0 end
  table.sort(levels, function(a, b) return a > b end)
  local n = math.min(3, #levels)
  local sum = 0
  for i = 1, n do sum = sum + levels[i] end
  return floor(sum / n)
end

-- The player's Pokemon the reference reads: the party, and with SCALE FROM
-- PARTY+BOX every box (`boxes[i].mons[slot]`, the engine's storage).
function Scaling.playerMons(party, boxes, scaleFrom)
  local mons = {}
  for _, mon in ipairs(type(party) == "table" and party or {}) do mons[#mons + 1] = mon end
  if scaleFrom == Scaling.BOXES then
    for _, box in pairs(type(boxes) == "table" and boxes or {}) do
      local slots = type(box) == "table" and box.mons or nil
      for _, mon in pairs(type(slots) == "table" and slots or {}) do
        if type(mon) == "table" then mons[#mons + 1] = mon end
      end
    end
  end
  return mons
end

function Scaling.shift(reference, highest, margin)
  return math.max(0, (reference or 0) + margin - (highest or 0))
end

-- How many levels a team goes up, or 0.
function Scaling.raiseOf(mode, boss, reference, party)
  local margin
  if boss and (mode == Scaling.BOSSES or mode == Scaling.ALL) then
    margin = Scaling.BOSS_MARGIN
  elseif not boss and mode == Scaling.ALL then
    margin = Scaling.TRAINER_MARGIN
  else
    return 0
  end
  local highest = 0
  for _, mon in ipairs(party or {}) do highest = math.max(highest, tonumber(mon.level) or 0) end
  return Scaling.shift(reference, highest, margin)
end

-- ------------------------------------------------------------ evolution
--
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
function Scaling.reachLevel(data, species, depth)
  depth = depth or 0
  if depth > 3 then return nil end
  local best
  for _, pre in ipairs(preEvolutions(data, species)) do
    local row = pre.row
    local level
    if LEVEL_ROWS[row.method] or STAT_ROWS[row.method] then
      level = tonumber(row.param)
    else
      level = Scaling.otherLevel(data, pre.species, row, depth + 1)
    end
    if level and (not best or level < best) then best = level end
  end
  return best
end

-- The level a row that is not a level row counts from.
function Scaling.otherLevel(data, species, row, depth)
  local level = (Scaling.BABIES[data.name(species) or ""] and Scaling.BABY_LEVEL)
    or Scaling.OTHER_LEVELS[row and row.method] or Scaling.EVOLVE_LEVEL
  local reach = Scaling.reachLevel(data, species, depth)
  if reach then level = math.max(level, reach + Scaling.STAGE_GAP) end
  return level
end

-- One number per trainer, for the fixed targets.
function Scaling.trainerSeed(classId, trainerId)
  local text = tostring(classId) .. "/" .. tostring(trainerId)
  local h = 0
  for i = 1, #text do h = (h * 31 + text:byte(i)) % 1000003 end
  return h
end

-- The fixed target (a name) of a species with several, for one trainer,
-- or nil.
function Scaling.fixedTarget(name, seed)
  local t = Scaling.FIXED_TARGETS[name or ""]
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
function Scaling.wurmpleSilcoon(personality)
  local upper = floor((tonumber(personality) or 0) / 65536) % 65536
  return upper % 10 <= 4
end

-- The level row reached (Wurmple's by personality, Tyrogue's by stats).
local function levelTarget(rows, species, to, opts)
  for _, row in ipairs(rows) do
    local level = tonumber(row.param)
    if LEVEL_ROWS[row.method] and level and to >= level and row.into then
      local ok = true
      if row.method == EVO.LEVEL_SILCOON then ok = Scaling.wurmpleSilcoon(opts.personality) end
      if row.method == EVO.LEVEL_CASCOON then ok = not Scaling.wurmpleSilcoon(opts.personality) end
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
    if row.into and Scaling.OTHER_LEVELS[row.method] and not targets[row.into] then
      targets[row.into] = true
      n = n + 1
    end
  end
  if n == 1 then return next(targets) end
  local fixed = Scaling.fixedTarget(data.name(species), seed)
  local id = fixed and data.id(fixed)
  if id and targets[id] then return id end
  return nil
end

-- One step: the species `species` turns into at level `to`, or nil.
--   opts.seed          the trainer's number (fixed targets)
--   opts.personality   the Pokemon's (Wurmple)
--   opts.stats         function(species) -> its stats at `to` (Tyrogue)
function Scaling.evolveStep(data, species, to, opts)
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
    if row.into == only and Scaling.OTHER_LEVELS[row.method] then
      local l = Scaling.otherLevel(data, species, row)
      if not level or l < level then level = l end
    end
  end
  if level and to >= level then return only end
  return nil
end

-- The species a trainer's Pokemon is at level `to`, the whole chain
-- (Mudkip to 40 is a Swampert).  opts as evolveStep, and opts.everstone.
function Scaling.evolve(data, species, to, opts)
  opts = opts or {}
  if opts.everstone then return species end
  local current = species
  for _ = 1, 3 do
    local nextSpecies = Scaling.evolveStep(data, current, to, opts)
    if not nextSpecies or nextSpecies == current then break end
    current = nextSpecies
  end
  return current
end

-- ------------------------------------------------------------ new moves
--
-- A Pokemon the trainer was given moves for keeps them when it goes up, but
-- learns on the way (Crystal's rule): the new species' level moves learned
-- past its old level, newest first, at most NEW_MOVES_MAX of them.  A free
-- slot first; then an attack replaces the weakest attack if it has more
-- power.  A status move is never replaced; a status move learned only takes
-- a free slot.  Attacks whose damage does not come from their power (the
-- move data gives them 0 or 1: Seismic Toss, Return, Low Kick...) count as
-- status moves here.
Scaling.NEW_MOVES_MAX = 2

local function powerOf(power, id)
  local p = tonumber(power and power(id)) or 0
  return p > 1 and p or 0
end

-- The level moves of `species` learned in (from, to], newest first.
-- `learnset(species)` gives rows { level, move } in the game's order.
function Scaling.levelCandidates(learnset, species, from, to)
  local rows = {}
  for i, row in ipairs(learnset(species) or {}) do
    local l = tonumber(row.level or row[1])
    local m = tonumber(row.move or row[2])
    if l and m and m > 0 and l > from and l <= to then rows[#rows + 1] = { level = l, move = m, at = i } end
  end
  table.sort(rows, function(a, b)
    if a.level ~= b.level then return a.level > b.level end
    return a.at > b.at
  end)
  local out, seen = {}, {}
  for _, row in ipairs(rows) do
    if not seen[row.move] then seen[row.move] = true out[#out + 1] = row.move end
  end
  return out
end

-- At most `max` of `candidates` into `moves` (a list of move ids, changed
-- in place), by the rule above.  Returns the number added.
function Scaling.addMoves(moves, candidates, power, max)
  max = max or Scaling.NEW_MOVES_MAX
  local known = {}
  for _, m in ipairs(moves) do known[m] = true end
  local replaced = {}
  local added = 0
  for _, id in ipairs(candidates or {}) do
    if added >= max then break end
    if id and not known[id] then
      local p = powerOf(power, id)
      local slot
      if #moves < 4 then
        slot = #moves + 1
      elseif p > 0 then
        local weakest, weakestPower
        for i, m in ipairs(moves) do
          local mp = powerOf(power, m)
          if mp > 0 and not replaced[i] and (not weakestPower or mp < weakestPower) then
            weakest, weakestPower = i, mp
          end
        end
        if weakest and p > weakestPower then slot = weakest end
      end
      if slot then
        known[id] = true
        if moves[slot] then known[moves[slot]] = nil end
        moves[slot] = id
        replaced[slot] = true
        added = added + 1
      end
    end
  end
  return added
end

-- ------------------------------------------------------------ held items
--
-- A raised Pokemon's Oran Berry is a Sitrus Berry from level 30 (Crystal's
-- Berry to Gold Berry).
Scaling.ORAN_BERRY, Scaling.SITRUS_BERRY, Scaling.SITRUS_LEVEL = "ORAN_BERRY", "SITRUS_BERRY", 30

function Scaling.heldItem(name, level)
  if name == Scaling.ORAN_BERRY and (tonumber(level) or 0) >= Scaling.SITRUS_LEVEL then
    return Scaling.SITRUS_BERRY
  end
  return name
end

-- ------------------------------------------------------------ a team

-- The whole pass on a team (a list of party rows, changed in place).  A
-- row is { species = <number>, level, moves = <list of move ids> or nil,
-- heldItem = <item name> or nil, personality }.
--   env.mode         LEVEL SCALING
--   env.boss         is the trainer a boss?
--   env.reference    the player's reference level
--   env.seed         Scaling.trainerSeed of the trainer
--   env.data         the species (see "evolution" above)
--   env.learnset(species), env.power(move)   the moves
--   env.stats(species, level, row)  its stats (Tyrogue), or nil
-- Rows are given `raisedFrom` (the ROM's level) and, when they evolved,
-- `evolvedFrom` (the ROM's species).  Returns the raise.
function Scaling.raiseTeam(party, env)
  if type(party) ~= "table" or #party == 0 then return 0 end
  local raise = Scaling.raiseOf(env.mode, env.boss, env.reference, party)
  if raise <= 0 then return 0 end
  for _, mon in ipairs(party) do
    local from = tonumber(mon.level) or 1
    local to = math.min(Scaling.MAX_LEVEL, from + raise)
    if to > from then
      local before = mon.species
      local species = Scaling.evolve(env.data, before, to, {
        everstone = mon.heldItem == "EVERSTONE",
        seed = env.seed,
        -- Without one (Emerald's single battles draw it in the battle), the
        -- trainer's number decides, the same every battle.
        personality = mon.personality or ((env.seed or 0) * 65536),
        stats = env.stats and function(s) return env.stats(s, to, mon) end,
      })
      mon.species, mon.level = species, to
      if type(mon.moves) == "table" and #mon.moves > 0 then
        Scaling.addMoves(mon.moves, Scaling.levelCandidates(env.learnset, species, from, to), env.power)
      end
      mon.heldItem = Scaling.heldItem(mon.heldItem, to)
      mon.raisedFrom = from
      if species ~= before then mon.evolvedFrom = before end
    end
  end
  return raise
end

-- ------------------------------------------------------------ wild (PR 6)
--
-- WILD SCALING, Crystal's rules for the Gen 3 tables:
--   * An area (a map's grass or cave list, its water list, its Rock Smash
--     list, or one rod's part of its fishing list) goes up so that its
--     highest level is at reference - 10; every slot by the same amount, at
--     most 100, never down; a slot already above the area's highest stops
--     at reference - 10 (never down either).
--   * A scripted wild battle (the legendaries, Snorlax, Sudowoodo, the
--     Electrode and Voltorb in item balls, Kecleon...) goes up to
--     reference - 10, never evolved.  Roamers, the Battle Pyramid's and
--     Battle Pike's Pokemon, the first battle and the catching tutorials
--     are left alone.
--   * With a raise, a rare slot evolves as a trainer's Pokemon does
--     (Scaling.evolve, a map's number for the fixed targets).  Rare: grass
--     slots 7 to 12 (5, 5, 4, 4, 1, 1 percent), water and Rock Smash slots
--     3 to 5 (5, 4, 1 percent), the last slot of each rod's part.  Every
--     other slot evolves the same way but each evolution counts
--     Scaling.COMMON_EVOLVE_DELAY levels later, so the first stages still
--     turn up in the middle of the game.
Scaling.WILD_MARGIN = -10
Scaling.COMMON_EVOLVE_DELAY = 10

-- The areas of a map's encounter table, in the order a roll is looked up,
-- each split in groups of slots { first, last, rareFrom }.
Scaling.AREAS = {
  { key = "land", groups = { { 1, 12, 7 } } },
  { key = "water", groups = { { 1, 5, 3 } } },
  { key = "rocks", groups = { { 1, 5, 3 } } },
  -- Old Rod 1-2, Good Rod 3-5, Super Rod 6-10 (pret's fishing slots).
  { key = "fishing", groups = { { 1, 2, 2 }, { 3, 5, 5 }, { 6, 10, 10 } } },
}

local function slotRange(slot)
  local lo = tonumber(slot.minLevel or slot.level or slot[2])
  local hi = tonumber(slot.maxLevel or slot.level or slot[2]) or lo
  if lo and hi and hi < lo then lo, hi = hi, lo end
  return lo, hi
end

local function slotsOf(area)
  if type(area) ~= "table" then return nil end
  return area.slots or area.mons or (#area > 0 and area) or nil
end

-- The slot a roll came from in a map's table ({ land = { slots }, ... }):
-- the first slot of the species whose range holds the level.  Answers
-- { area, top (its group's highest level), rare } or nil.
function Scaling.findSlot(areas, species, level)
  if type(areas) ~= "table" then return nil end
  species, level = tonumber(species), tonumber(level)
  for _, def in ipairs(Scaling.AREAS) do
    local slots = slotsOf(areas[def.key] or (def.key == "land" and areas.grass))
    if slots then
      for _, g in ipairs(def.groups) do
        local found, top = nil, 0
        for i = g[1], math.min(g[2], #slots) do
          local slot = slots[i]
          if type(slot) == "table" then
            local lo, hi = slotRange(slot)
            top = math.max(top, hi or 0)
            if not found and tonumber(slot.species or slot[1]) == species
              and lo and level and level >= lo and level <= hi then
              found = i
            end
          end
        end
        if found then return { area = def.key, top = top, rare = found >= g[3] } end
      end
    end
  end
  return nil
end

-- A wild level with WILD SCALING on: the area's raise, at most
-- reference - 10 (never down) and 100.
function Scaling.wildLevel(level, top, reference)
  level = tonumber(level)
  if not level then return level end
  local raise = Scaling.shift(reference, top, Scaling.WILD_MARGIN)
  if raise <= 0 then return level end
  local cap = (reference or 0) + Scaling.WILD_MARGIN
  return math.min(Scaling.MAX_LEVEL, level + raise, math.max(level, cap))
end

-- A scripted wild Pokemon's level: up to reference - 10, never down.
function Scaling.scriptedLevel(level, reference)
  level = tonumber(level)
  if not level then return level end
  return math.min(Scaling.MAX_LEVEL, math.max(level, (reference or 0) + Scaling.WILD_MARGIN))
end

-- A map's number for the fixed targets: the same map, the same one.
function Scaling.mapSeed(mapId)
  local h = 0
  for c in tostring(mapId or ""):gmatch(".") do h = (h * 31 + c:byte()) % 1000003 end
  return h
end

-- A wild roll ({ species = <number>, level }) raised and evolved in place.
--   env.areas       the map's encounter table
--   env.scripted    a scripted battle (used when no slot matches)
--   env.reference, env.data, env.mapId
-- Returns true when the level changed.
function Scaling.raiseWild(roll, env)
  if type(roll) ~= "table" or not env.reference then return false end
  local from = tonumber(roll.level)
  if not from then return false end
  local slot = Scaling.findSlot(env.areas, roll.species, from)
  local to
  if slot then
    to = Scaling.wildLevel(from, slot.top, env.reference)
  elseif env.scripted then
    to = Scaling.scriptedLevel(from, env.reference)
  else
    return false
  end
  if not to or to == from then return false end
  roll.level = to
  roll.raisedFrom = from
  if slot and env.data then
    local at = slot.rare and to or (to - Scaling.COMMON_EVOLVE_DELAY)
    local species = Scaling.evolve(env.data, roll.species, at, {
      seed = Scaling.mapSeed(env.mapId),
      personality = roll.personality or Scaling.mapSeed(env.mapId) * 65536,
    })
    if species ~= roll.species then roll.evolvedFrom, roll.species = roll.species, species end
  end
  return true
end

return Scaling
