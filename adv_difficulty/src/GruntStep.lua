-- The written teams of the GRUNTS of TEAM ROCKET, TEAM MAGMA and TEAM AQUA on
-- HARD and ULTRA (docs/dev/grunts-plan.md), in the same tables as the bosses'
-- (src/Teams.lua): `teams` is what one brings on HARD, `extras` what ULTRA
-- adds.  They are still ordinary trainers: src/OrdinaryStep.lua gives them
-- their items and training, and moves where a row has none.
--
-- Pure Lua: `ctx` is src/OrdinaryStep.lua's, and
--   ctx.game, ctx.romId   as src/BossStep.lua's
--   ctx.raised, ctx.stale as there: a team raised far over the game's levels
--                         keeps its species, and has moves for them
--   ctx.lent              how many POKeMON A Tale Across the Sea lends the
--                         trainer, for two against the player to bring as many
--                         (its src/EvenTeams.lua): as many of `extras` come
local Difficulty = require((...):gsub("GruntStep$", "Difficulty"))
local Legal = require((...):gsub("GruntStep$", "Legal"))
local Teams = require((...):gsub("GruntStep$", "Teams"))

local GruntStep = {}

-- A written team is harder already, so its training (Difficulty.trainMon) is
-- this many thirds under an ordinary trainer's, never less than one third.
GruntStep.LESS_TRAINING = 1

local function envFor(trainerId, classId, ctx, game)
  local data, seed = ctx.data, ctx.seed(classId, trainerId)
  local function grow(species, level, row)
    return ctx.zones.grow(species, level, { heldItem = row.item }, seed, true)
  end
  return {
    game = game, evolutions = data.evolutions, evolvesAt = data.evolvesAt, build = data.build,
    grow = ctx.raised and grow or nil,
    canKnow = function(species, level, move) return Legal.how(species, level, move, data) ~= nil end,
  }
end

-- Writes `party` (rows with names, in place).  Returns whether the trainer has
-- a written team.
function GruntStep.write(trainerId, classId, party, ctx)
  local game, id = ctx.game or ctx.data.game(), ctx.romId or trainerId
  if not Teams.of(game, id) then return false end
  local env = envFor(trainerId, classId, ctx, game)
  if Difficulty.normalize(ctx.difficulty) ~= Difficulty.ULTRA then env.most = ctx.lent or 0 end
  Teams.apply(id, party, env)
  Teams.fill(id, party, env)
  Teams.better(party, env)
  for _, mon in ipairs(ctx.stale and party or {}) do mon.moves, mon.moveIds = nil, nil end
  return true
end

return GruntStep
