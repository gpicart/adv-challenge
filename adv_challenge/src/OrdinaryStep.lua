-- The difficulty's step for the trainers who are not bosses
-- (docs/dev/challenge-plan.md, "Difficulty"), when the game builds the team
-- from the ROM, after LEVEL SCALING.  On HARD and ULTRA, from the first
-- badge:
--   1. a Pokemon past the level it evolves at evolves;
--   2. some trainers bring one more that fits them, where a map has little (src/Extras.lua);
--   3. moves (src/Sets.lua), but for the ones the ROM gave moves to;
--   4. what they hold (src/OrdinaryItems.lua);
--   5. EVs, a share by the badges; their IVs and nature stay the ROM's.
--
-- Pure Lua: everything comes in `ctx`:
--   ctx.difficulty, ctx.data (src/GameData.lua's), ctx.isBoss(id, classId),
--   ctx.untouched(id), ctx.zones (src/Zones.lua's), ctx.seed(classId, id)
local Difficulty = require((...):gsub("OrdinaryStep$", "Difficulty"))
local Extras = require((...):gsub("OrdinaryStep$", "Extras"))
local FoeParty = require((...):gsub("OrdinaryStep$", "FoeParty"))
local OrdinaryItems = require((...):gsub("OrdinaryStep$", "OrdinaryItems"))
local Sets = require((...):gsub("OrdinaryStep$", "Sets"))

local OrdinaryStep = {}

OrdinaryStep.MIN_BADGES = 1

function OrdinaryStep.applies(trainerId, classId, ctx)
  return Difficulty.raised(ctx.difficulty)
    and ctx.data.badges() >= OrdinaryStep.MIN_BADGES
    and not ctx.isBoss(trainerId, classId)
    and not ctx.untouched(trainerId)
end

local function evolve(party, ctx, seed)
  for _, mon in ipairs(party) do
    mon.species = ctx.zones.grow(mon.species, mon.level, mon, seed)
    mon.speciesId = nil
  end
end

-- What the sets and the items need to know of the game.
local function gameEnv(ctx, badges, seed)
  local data = ctx.data
  return {
    badges = badges, seed = seed, moves = data.moves, levelMoves = data.levelMoves,
    preEvolutions = data.preEvolutions, machineMoves = data.machineMoves, move = data.move,
    moveType = data.moveType, types = data.types, base = data.base, categoryOf = data.categoryOf,
  }
end

-- One more, first in the team and at its lowest level.
local function addExtra(trainerId, classId, party, ctx, seed)
  local zones, data = ctx.zones, ctx.data
  local zone = zones.extraFor(trainerId, Extras.TARGET[Difficulty.normalize(ctx.difficulty)])
  if not zone then return end
  local first, level, lines = party[1], math.huge, {}
  for _, mon in ipairs(party) do
    level = math.min(level, mon.level)
    lines[zones.baseOf(mon.species)] = true
  end
  local noTms = gameEnv(ctx, 0, seed)
  local function grow(name)
    local species = zones.grow(name, level, first, seed)
    if not zones.inDex(species) then return nil end
    return Sets.build({ species = species, level = level }, noTms) and species or nil
  end
  local gym, count = zones.isGym(zone), zones.typesOn(zone)
  local species = Extras.pick({
    level = level, seed = seed, lines = lines, own = first.species, gym = gym,
    type = Extras.mainType(gym and Extras.typesOf(count) or data.types(first.species), count),
    pool = gym and zones.used() or zones.usedBy(classId),
    baseOf = zones.baseOf, types = data.types, grow = grow,
  })
  local mon = data.build({}, species, level, first)
  if mon then table.insert(party, 1, mon) end
end

local function setsAndItems(party, ctx, seed)
  local env = gameEnv(ctx, ctx.data.badges(), seed)
  for _, mon in ipairs(party) do
    if not (mon.moves and #mon.moves > 0) then
      mon.moves, mon.moveIds = Sets.build(mon, env), nil
    end
  end
  OrdinaryItems.give(party, env)
end

local function train(party, ctx)
  local data = ctx.data
  local share = Difficulty.ordinaryShare(ctx.difficulty, data.badges())
  for _, mon in ipairs(party) do
    local base = data.base(mon.species)
    local side = Difficulty.side(data.moves(mon), base, data.categoryOf)
    local full, first = Difficulty.fullSpread(base, side)
    mon.evs = Difficulty.atShare(full, share, first)
  end
end

-- Works on `party` (rows with names, in place) and returns it.
function OrdinaryStep.apply(trainerId, classId, party, ctx)
  if not OrdinaryStep.applies(trainerId, classId, ctx) then return party end
  local seed = ctx.seed(classId, trainerId)
  evolve(party, ctx, seed)
  addExtra(trainerId, classId, party, ctx, seed)
  setsAndItems(party, ctx, seed)
  train(party, ctx)
  return party
end

function OrdinaryStep.onFoe(foe, trainerId, ctx, G3)
  if not FoeParty.has(foe) or not OrdinaryStep.applies(trainerId, foe.trainerClass, ctx) then return foe end
  return FoeParty.edit(foe, G3, ctx.data.itemId, function(party)
    OrdinaryStep.apply(trainerId, foe.trainerClass, party, ctx)
  end)
end

return OrdinaryStep
