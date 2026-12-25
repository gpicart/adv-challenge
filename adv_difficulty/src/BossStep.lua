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
--   5. gets what it holds (src/BossItems.lua),
--   6. is trained: EVs, IVs and natures (src/Difficulty.lua).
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
local Difficulty = require((...):gsub("BossStep$", "Difficulty"))
local Teams = require((...):gsub("BossStep$", "Teams"))
local BossItems = require((...):gsub("BossStep$", "BossItems"))
local National = require((...):gsub("BossStep$", "National"))
local Upgrade = require((...):gsub("BossStep$", "Upgrade"))
local FoeParty = require((...):gsub("BossStep$", "shared.FoeParty"))

local BossStep = {}

-- The written team, and what it holds.
local function writeTeam(trainerId, party, difficulty, ctx)
  local data = ctx.data
  local env = { game = data.game(), evolutions = data.evolutions, evolvesAt = data.evolvesAt,
    build = data.build }
  local own = ctx.national and National.own(party, data)
  if not ctx.written then
    Teams.apply(trainerId, party, env)
    Teams.fill(trainerId, party, env, difficulty ~= Difficulty.ULTRA)
    Teams.swap(trainerId, party, env)
  end
  if ctx.national then
    National.apply(trainerId, party, own,
      { game = data.game(), badges = data.badges(), data = data, tableOf = Teams.tableOf })
  end
  Upgrade.team(party, { badges = data.badges(), data = data })
  BossItems.give(party, {
    share = Difficulty.share(difficulty, data.badges()),
    badges = data.badges(),
    base = data.base,
    moves = data.moves,
    categoryOf = data.categoryOf,
    side = function(mon) return Difficulty.side(data.moves(mon), data.base(mon.species), data.categoryOf) end,
    types = data.types,
    moveType = data.moveType,
    itemExists = data.itemExists,
    evolves = function(species) return #data.evolutions(species) > 0 end,
  })
end

-- Trains `party` (in place) and returns it.
function BossStep.apply(trainerId, classId, party, ctx)
  if type(party) ~= "table" or #party == 0 then return party end
  local difficulty = Difficulty.normalize(ctx.difficulty)
  if not Difficulty.raised(difficulty) then return party end
  if not ctx.isBoss(trainerId, classId) then return party end
  if ctx.untouched and ctx.untouched(trainerId, classId) then return party end
  local data = ctx.data
  writeTeam(trainerId, party, difficulty, ctx)
  Difficulty.trainTeam(party, {
    difficulty = difficulty,
    badges = data.badges(),
    base = data.base,
    moves = data.moves,
    categoryOf = data.categoryOf,
    shiny = data.shiny,
    random32 = data.random32,
    abilitySlot = function(mon)
      local row = mon.adv_row
      return row and row.ability and data.abilitySlot(mon.species, row.ability) or nil
    end,
  })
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
