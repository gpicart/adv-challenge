-- The difficulty's step for the trainers who are not bosses
-- (docs/dev/challenge-plan.md, "Difficulty"), when the game builds the team
-- from the ROM, after LEVEL SCALING.  On HARD and ULTRA, from the first
-- badge:
--   1. a Pokemon past the level it evolves at evolves;
--   2. on NATIONAL, one in three changes for one of another region
--      (src/Foreign.lua);
--   3. some trainers bring one more that fits them, where a map has little (src/Extras.lua);
--   4. moves (src/Sets.lua), but for the ones the ROM gave moves to;
--   5. an ability of the later games for one of an ACE TRAINER's (src/AceAbility.lua),
--      and what they hold (src/OrdinaryItems.lua);
--   6. EVs and IVs, a share by the badges, and a nature that fits them.
-- Before the first badge of a region only 4 and 6, and only for a player who has
-- all the badges of another: then 6 is a full share in every region.
-- A GRUNT with a written team (src/GruntStep.lua) has it in place of 1 to 3.
--
-- Pure Lua: everything comes in `ctx`:
--   ctx.difficulty, ctx.data (src/shared/GameData.lua's), ctx.isBoss(id, classId),
--   ctx.untouched(id), ctx.zones (src/Zones.lua's), ctx.seed(classId, id),
--   ctx.national (is TRAINER DEX on NATIONAL?), and src/GruntStep.lua's
local AceAbility = require((...):gsub("OrdinaryStep$", "AceAbility"))
local Difficulty = require((...):gsub("OrdinaryStep$", "Difficulty"))
local Extras = require((...):gsub("OrdinaryStep$", "Extras"))
local FoeParty = require((...):gsub("OrdinaryStep$", "shared.FoeParty"))
local Foreign = require((...):gsub("OrdinaryStep$", "Foreign"))
local GruntStep = require((...):gsub("OrdinaryStep$", "GruntStep"))
local OrdinaryItems = require((...):gsub("OrdinaryStep$", "OrdinaryItems"))
local Sets = require((...):gsub("OrdinaryStep$", "Sets"))

local OrdinaryStep = {}

OrdinaryStep.MIN_BADGES = 1

function OrdinaryStep.applies(trainerId, classId, ctx)
  return Difficulty.raised(ctx.difficulty)
    and ctx.data.moveBadges() >= OrdinaryStep.MIN_BADGES
    and not ctx.isBoss(trainerId, classId)
    and not ctx.untouched(trainerId)
end

local function evolve(party, ctx, seed)
  for _, mon in ipairs(party) do
    mon.species = ctx.zones.grow(mon.species, mon.level, mon, seed, ctx.national)
    mon.speciesId = nil
  end
end

-- What a species is at a level for this team, or nil when it has no attack
-- by then or could not be in the dex yet.
local function growFor(party, ctx, seed)
  local noTms = Sets.env(ctx.data, 0, seed)
  return function(name, level)
    local species = ctx.zones.grow(name, level, party[1], seed, ctx.national)
    if not (ctx.national or ctx.zones.inDex(species)) then return nil end
    return Sets.build({ species = species, level = level }, noTms) and species or nil
  end
end

-- The species a trainer may bring, as src/Extras.lua takes them.
local function poolFor(classId, gym, ctx)
  local zones = ctx.zones
  if not ctx.national then return gym and zones.used() or zones.usedBy(classId) end
  if gym then return Foreign.all(zones.inRegional) end
  local pool = Foreign.pool(zones.className(classId), zones.inRegional)
  return next(pool) and pool or zones.usedBy(classId)
end

-- NATIONAL: one in three for one of another region.
local function changeSome(trainerId, classId, party, ctx, seed)
  local zones, data = ctx.zones, ctx.data
  local map = zones.mapOf(trainerId)
  local gym = map and zones.isGym(map)
  local count = gym and zones.typesOn(map)
  Foreign.swap(party, {
    seed = function(slot) return ctx.seed(trainerId, slot) end,
    gymType = gym and Extras.mainType(Extras.typesOf(count), count) or nil,
    pool = poolFor(classId, gym, ctx), baseOf = zones.baseOf, types = data.types,
    grow = growFor(party, ctx, seed),
    build = function(species, mon) return data.build({}, species, mon.level, mon) end,
  })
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
  local grow = growFor(party, ctx, seed)
  local gym, count = zones.isGym(zone), zones.typesOn(zone)
  local species = Extras.pick({
    level = level, seed = seed, lines = lines, own = first.species, gym = gym,
    type = Extras.mainType(gym and Extras.typesOf(count) or data.types(first.species), count),
    pool = poolFor(classId, gym, ctx), baseOf = zones.baseOf, types = data.types,
    grow = function(name) return grow(name, level) end,
  })
  local mon = data.build({}, species, level, first)
  if mon then table.insert(party, 1, mon) end
end

local function giveSets(party, ctx, seed)
  local env = Sets.env(ctx.data, ctx.data.moveBadges(), seed)
  for _, mon in ipairs(party) do
    if not (mon.moves and #mon.moves > 0) then
      mon.moves, mon.moveIds = Sets.build(mon, env), nil
    end
  end
end

local function giveItems(party, ctx, seed)
  OrdinaryItems.give(party, Sets.env(ctx.data, ctx.data.itemBadges(), seed))
end

local function train(party, ctx)
  local share, env = Difficulty.ordinaryShare(ctx.difficulty, ctx.data.moveBadges()), Difficulty.envOf(ctx.data)
  for _, mon in ipairs(party) do Difficulty.trainMon(mon, share, env) end
end

-- Works on `party` (rows with names, in place) and returns it.
function OrdinaryStep.apply(trainerId, classId, party, ctx)
  if not OrdinaryStep.applies(trainerId, classId, ctx) then return party end
  local seed = ctx.seed(classId, trainerId)
  if ctx.data.badges() < OrdinaryStep.MIN_BADGES then
    giveSets(party, ctx, seed)
    train(party, ctx)
    return party
  end
  if not GruntStep.write(trainerId, classId, party, ctx) then
    evolve(party, ctx, seed)
    if ctx.national then changeSome(trainerId, classId, party, ctx, seed) end
    addExtra(trainerId, classId, party, ctx, seed)
  end
  giveSets(party, ctx, seed)
  AceAbility.give(classId, party, ctx)
  giveItems(party, ctx, seed)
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
