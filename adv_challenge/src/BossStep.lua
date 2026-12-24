-- The difficulty's step (docs/dev/challenge-plan.md, "Difficulty"), when
-- the game builds a trainer's team from the ROM (Trainers.foeFromId), right
-- after LEVEL SCALING has raised and evolved it.  A boss's team on HARD
-- and ULTRA
--   1. takes its written rows, if its table has them (src/Teams.lua),
--   2. gets its extras: on ULTRA up to six, on HARD the rows marked `hard`,
--   3. gets what it holds (src/BossItems.lua),
--   4. is trained: EVs, IVs and natures (src/Difficulty.lua).
-- NORMAL, an ordinary trainer and a battle the difficulty leaves alone
-- (the rival's first, the Battle Frontier...) keep the team as it came.
--
-- Pure Lua: everything comes in `ctx`:
--   ctx.difficulty            the DIFFICULTY option's value
--   ctx.isBoss(trainerId, classId), ctx.untouched(trainerId, classId)
--   ctx.data                  src/GameData.lua's table (or a test's)
local Difficulty = require((...):gsub("BossStep$", "Difficulty"))
local Teams = require((...):gsub("BossStep$", "Teams"))
local BossItems = require((...):gsub("BossStep$", "BossItems"))

local BossStep = {}

-- Trains `party` (in place) and returns it.
function BossStep.apply(trainerId, classId, party, ctx)
  if type(party) ~= "table" or #party == 0 then return party end
  local difficulty = Difficulty.normalize(ctx.difficulty)
  if not Difficulty.raised(difficulty) then return party end
  if not ctx.isBoss(trainerId, classId) then return party end
  if ctx.untouched and ctx.untouched(trainerId, classId) then return party end
  local data = ctx.data
  local env = { game = data.game(), evolutions = data.evolutions, build = data.build }
  Teams.apply(trainerId, party, env)
  Teams.fill(trainerId, party, env, difficulty ~= Difficulty.ULTRA)
  BossItems.give(party, {
    share = Difficulty.share(difficulty, data.badges()),
    badges = data.badges(),
    base = data.base,
    moves = data.moves,
    categoryOf = data.categoryOf,
    side = function(mon) return Difficulty.side(data.moves(mon), data.base(mon.species), data.categoryOf) end,
    types = data.types,
    moveType = data.moveType,
  })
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
-- place: its party goes through Gen3Compat's names and back, and the lead's
-- fields the battle reads from the foe follow the new first Pokemon.
BossStep.LEAD_FIELDS = { "species", "level", "rawIv", "iv", "ivs", "evs", "heldItem", "moves", "personality" }

function BossStep.onFoe(foe, trainerId, ctx, G3)
  if type(foe) ~= "table" or type(foe.party) ~= "table" or #foe.party == 0 then return foe end
  if not Difficulty.raised(ctx.difficulty) then return foe end
  local party = G3.partyNames(foe.party)
  BossStep.apply(trainerId, foe.trainerClass, party, ctx)
  foe.party = G3.partyNums(party)
  -- An item partyNums does not find by name (King's Rock).
  for i, mon in ipairs(party) do
    if mon.heldItem and not foe.party[i].heldItem then foe.party[i].heldItem = ctx.data.itemId(mon.heldItem) end
  end
  local lead = foe.party[1]
  for _, key in ipairs(BossStep.LEAD_FIELDS) do foe[key] = lead[key] end
  return foe
end

return BossStep
