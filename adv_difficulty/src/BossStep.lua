-- The difficulty's step (docs/dev/challenge-plan.md, "Difficulty"), when
-- the game builds a trainer's team from the ROM (Trainers.foeFromId), right
-- after LEVEL SCALING has raised and evolved it.  A boss's team on HARD
-- and ULTRA
--   1. takes its written rows, if its table has them (src/Teams.lua),
--   2. gets its extras: on ULTRA up to six, on HARD the rows marked `hard`,
--      then its swaps (one Pokemon for another),
--   3. on NATIONAL, changes it for one of every region's Pokemon, as many
--      and at the same levels (src/National.lua),
--   4. gets adv_moves' new moves, when it is installed (src/Upgrade.lua),
--   5. gets abilities of the later games, with Advance Items
--      (src/BossAbilities.lua), and some moves and an item for them,
--   6. gets what it holds (src/BossItems.lua),
--   7. is trained: EVs, IVs and natures (src/Difficulty.lua).
-- NORMAL, an ordinary trainer (src/OrdinaryStep.lua) and a battle the difficulty leaves alone
-- (the rival's first, the Battle Frontier...) keep the team as it came.
--
-- Pure Lua: everything comes in `ctx`:
--   ctx.difficulty            the DIFFICULTY option's value
--   ctx.isBoss(trainerId, classId), ctx.untouched(trainerId, classId)
--   ctx.national              is TRAINER DEX on NATIONAL?
--   ctx.written               a leader's rematch: its team is written already
--                             (Advance Scaling's), so 1 and 2 are skipped
--   ctx.data                  src/shared/GameData.lua's table (or a test's)
--   ctx.game, ctx.romId       the game the trainer is from and their number
--                             in it, for the tables; without them the game
--                             being played and the trainer's own number
--   ctx.late                  is the boss fought far above the game's levels
--                             (src/Late.lua)?
--   ctx.stale                 or at least enough for its written attacks to
--                             be weak (Late.stale)?
--   ctx.raised                did LEVEL SCALING raise the team?  Then the
--                             written Pokemon evolve for their level
--   ctx.zones, ctx.seed       needed for those two
--   ctx.anyDex                then it may evolve out of the game's own dex
--   ctx.staysAs(trainerId, species)   and whether that one never evolves
local Difficulty = require((...):gsub("BossStep$", "Difficulty"))
local Side = require((...):gsub("BossStep$", "Side"))
local Teams = require((...):gsub("BossStep$", "Teams"))
local BossAbilities = require((...):gsub("BossStep$", "BossAbilities"))
local BossItems = require((...):gsub("BossStep$", "BossItems"))
local Legal = require((...):gsub("BossStep$", "Legal"))
local National = require((...):gsub("BossStep$", "National"))
local Known = require((...):gsub("BossStep$", "Known"))
local Late = require((...):gsub("BossStep$", "Late"))
local Upgrade = require((...):gsub("BossStep$", "Upgrade"))
local Sets = require((...):gsub("BossStep$", "Sets"))
local FoeParty = require((...):gsub("BossStep$", "shared.FoeParty"))

local BossStep = {}

-- One of the later games, a written ability, or the one of its personality's
-- slot.
local function abilityOf(mon, data)
  if mon.adv_later then return mon.adv_later end
  local own = data.abilities(mon.species)
  return mon.adv_row and mon.adv_row.ability or own[(mon.personality or 0) % 2 + 1] or own[1]
end

local function giveItems(party, difficulty, data)
  BossItems.give(party, {
    share = Difficulty.share(difficulty, data.itemBadges()),
    badges = data.itemBadges(),
    base = data.base,
    moves = data.moves,
    categoryOf = data.categoryOf,
    side = function(mon) return Side.of(mon, data) end,
    types = data.types,
    moveType = data.moveType,
    itemExists = data.itemExists,
    evolves = function(species) return #data.evolutions(species) > 0 end,
    weakTo = data.weakTo,
    ability = function(mon) return abilityOf(mon, data) end,
    move = data.move,
  })
end

local function giveAbilities(romId, game, party, difficulty, data)
  local tableName = Teams.tableOf(game)
  if not data.giveAbility or not BossAbilities.TABLES[tableName or ""] then return end
  local fight = { badges = data.moveBadges(), data = data }
  BossAbilities.apply(party, {
    reach = BossAbilities.reach(difficulty, data.itemBadges(), data.league()),
    laterAbilities = data.laterAbilities, giveAbility = data.giveAbility,
    table = tableName, signature = Teams.signatureOf(game, romId),
    isOrWas = function(species, now) return Teams.evolvedFrom(data.evolutions, species, now) end,
    known = function(mon) return Known.of(mon, fight) end,
    moves = data.moves, itemExists = data.itemExists,
  })
end

-- What a boss's Pokemon is at a level, by LEVEL SCALING's own rules.
local function growth(trainerId, classId, ctx)
  local seed = ctx.seed(classId, trainerId)
  return function(species, level, mon)
    if ctx.staysAs and ctx.staysAs(trainerId, species) then return species end
    return ctx.zones.grow(species, level, mon, seed, ctx.national or ctx.anyDex)
  end
end

-- The same for a written row, before it is a Pokemon.
local function rowGrowth(trainerId, classId, ctx)
  local grow = growth(trainerId, classId, ctx)
  return function(species, level, row) return grow(species, level, { heldItem = row.item }) end
end

-- Species and sets for the levels a late boss is raised to.
local function fitLate(trainerId, classId, party, ctx, env)
  local sets = Sets.env(ctx.data, env.badges, ctx.seed(classId, trainerId))
  Late.apply(party, growth(trainerId, classId, ctx),
    function(mon) return National.row(mon, mon.species, env.romId, {}, env) end,
    function(mon) return Sets.build(mon, sets) end)
end

-- The written team, and what it holds.
local function writeTeam(trainerId, classId, party, difficulty, ctx)
  local data = ctx.data
  local game, romId = ctx.game or data.game(), ctx.romId or trainerId
  local env = { game = game, evolutions = data.evolutions, evolvesAt = data.evolvesAt,
    build = data.build, grow = ctx.raised and rowGrowth(trainerId, classId, ctx) or nil,
    canKnow = function(species, level, move) return Legal.how(species, level, move, data) ~= nil end }
  local national = { game = game, romId = romId, badges = data.moveBadges(), data = data, tableOf = Teams.tableOf }
  local own = ctx.national and National.own(party, data)
  if not ctx.written then
    Teams.apply(romId, party, env)
    Teams.fill(romId, party, env, difficulty ~= Difficulty.ULTRA)
    Teams.swap(romId, party, env)
    Teams.better(party, env)
    if ctx.late then fitLate(trainerId, classId, party, ctx, national) end
    if ctx.stale then Upgrade.team(party, { badges = data.moveBadges(), data = data, all = true }) end
  end
  if ctx.national then
    National.apply(romId, party, own, national)
  end
  Upgrade.team(party, { badges = data.moveBadges(), data = data })
  giveAbilities(romId, game, party, difficulty, data)
  giveItems(party, difficulty, data)
end

-- Trains `party` (in place) and returns it.
function BossStep.apply(trainerId, classId, party, ctx)
  if type(party) ~= "table" or #party == 0 then return party end
  local difficulty = Difficulty.normalize(ctx.difficulty)
  if not Difficulty.raised(difficulty) then return party end
  if not ctx.isBoss(trainerId, classId) then return party end
  if ctx.untouched and ctx.untouched(trainerId, classId) then return party end
  local data = ctx.data
  writeTeam(trainerId, classId, party, difficulty, ctx)
  local env = Difficulty.envOf(data)
  env.difficulty, env.badges = difficulty, data.badges()
  Difficulty.trainTeam(party, env)
  return party
end

-- The same on the game's own foe (Trainers.foeFromId's, numeric rows), in
-- place.
function BossStep.onFoe(foe, trainerId, ctx, G3)
  if not FoeParty.has(foe) or not Difficulty.raised(ctx.difficulty) then return foe end
  return FoeParty.edit(foe, G3, ctx.data.itemId, function(party)
    BossStep.apply(trainerId, foe.trainerClass, party, ctx)
  end)
end

return BossStep
