-- LEVEL SCALING on a real battle: the engine's side of src/Scaling.lua.
--
-- Where: the engine builds every ROM trainer's team in one function,
-- src/core/game3/scripting/trainers.lua `Trainers.foeFromId` (the battle
-- scripts, the trainers who spot the player, rematches, the second
-- trainer of a two-opponent battle, Emerald's multi battle with Steven).
-- TrainerLevels.install wraps it (permission engine_internals), so the
-- team is raised right where it is built:
--   * before the `trainer.party` hook and before the difficulty (PR 7),
--     which main.lua runs right after it on the raised team (the order
--     agreed for the mod, as on Crystal);
--   * with the engine's own numbers (species, move and item ids), where
--     API 3's portable records cannot take a new move for a ROM trainer
--     (src/mods/UnifiedRecords.lua needs move data the Gen 3 adapter does
--     not reach: "move data is required to change maxPp");
--   * never for the Battle Frontier, the Battle Tents, the Trainer Hill or
--     the Trainer Tower, which build their teams elsewhere and keep their
--     own rules.
--
-- Pokemon a trainer is given no moves for keep none here: the battle
-- builds the moves of the new species at the new level
-- (src/core/game3/battle/init.lua `foe_mon_from`).
local TrainerLevels = {}

local function engine(name)
  return require("src.core.game3." .. name)
end

-- The game's species, as Scaling reads them (built once per session of
-- data: the species tables do not change while the game runs).
function TrainerLevels.speciesData()
  local Pokemon = engine("pokemon")
  local list
  return {
    evolutions = function(species)
      local out = {}
      for _, evo in ipairs(Pokemon.evolutions(species) or {}) do
        out[#out + 1] = {
          method = tonumber(evo.method or evo[1]) or 0,
          param = tonumber(evo.param or evo[2]) or 0,
          into = tonumber(evo.target or evo[3]) or 0,
        }
      end
      return out
    end,
    name = function(species) return Pokemon.keyName(species) end,
    id = function(name) return Pokemon.speciesFromName(name) end,
    species = function()
      if not list then
        list = {}
        for sp = 1, 1023 do
          local ok, key = pcall(Pokemon.keyName, sp)
          if ok and key then list[#list + 1] = sp end
        end
      end
      return list
    end,
  }
end

local function learnset(species)
  return engine("pokemon").learnset(species)
end

local function power(move)
  local row = engine("pokemon").battleMove(move)
  return row and tonumber(row.power) or 0
end

-- Tyrogue's stats at a level, with the row's own IVs and personality.
function TrainerLevels.stats(species, level, row)
  local Pokemon = engine("pokemon")
  if not Pokemon.calcStats then return nil end
  local ok, s = pcall(Pokemon.calcStats, species, level, row.ivs, row.evs, row.personality)
  if not ok or type(s) ~= "table" then return nil end
  return { attack = s.attack or s.atk, defense = s.defense or s.def }
end

-- The player's reference level now.
function TrainerLevels.reference(scaleFrom, Scaling)
  local session = engine("runtime").getSession()
  if not session then return 0 end
  local Pokemon = engine("pokemon")
  local mons = {}
  local storage = session.storage
  for _, mon in ipairs(Scaling.playerMons(session.party, storage and storage.boxes, scaleFrom)) do
    if not Pokemon.isEgg(mon) then mons[#mons + 1] = mon end
  end
  return Scaling.referenceOf(mons)
end

-- The rows of a foe as plain numbers for Scaling.  The moves are copied:
-- the engine's list is the ROM table's own.
local function readRows(foe, items)
  local rows = {}
  for _, mon in ipairs(foe.party) do
    local moves
    if type(mon.moves) == "table" and #mon.moves > 0 then
      moves = {}
      for k, id in ipairs(mon.moves) do moves[k] = tonumber(id) end
    end
    local item = tonumber(mon.heldItem)
    rows[#rows + 1] = {
      mon = mon, species = tonumber(mon.species), level = tonumber(mon.level),
      moves = moves, item = item, heldItem = item and items.byId[item],
      personality = mon.personality, ivs = mon.ivs, evs = mon.evs,
    }
  end
  return rows
end

-- The fields of the lead the engine copies onto the foe itself.
local LEAD_FIELDS = { "species", "level", "moves", "heldItem" }

-- Raise a foe as Trainers.foeFromId built it (changed in place).
--   opts.mode, opts.scaleFrom   the options
--   opts.bosses                 the game's Bosses resolver
--   opts.Scaling                src/Scaling.lua
-- Returns the number of Pokemon raised.
function TrainerLevels.apply(foe, opts)
  local Scaling = opts.Scaling
  if opts.mode == Scaling.OFF or type(foe) ~= "table" or type(foe.party) ~= "table" or #foe.party == 0 then
    return 0
  end
  local trainerId, classId = tonumber(foe.trainerId), tonumber(foe.trainerClass)
  if not trainerId or opts.bosses:untouched(trainerId) then return 0 end
  local items = TrainerLevels.itemNames()
  local rows = readRows(foe, items)
  Scaling.raiseTeam(rows, {
    mode = opts.mode,
    boss = opts.bosses:isBoss(trainerId, classId),
    reference = TrainerLevels.reference(opts.scaleFrom, Scaling),
    seed = Scaling.trainerSeed(classId, trainerId),
    data = TrainerLevels.speciesData(), learnset = learnset, power = power, stats = TrainerLevels.stats,
  })
  local raised = 0
  for _, row in ipairs(rows) do
    if row.raisedFrom then
      local mon = row.mon
      mon.species, mon.level = row.species, row.level
      if row.moves then mon.moves = row.moves end
      local item = row.heldItem and items.byName[row.heldItem]
      if item then mon.heldItem = item end
      raised = raised + 1
    end
  end
  if raised > 0 then
    for _, key in ipairs(LEAD_FIELDS) do foe[key] = foe.party[1][key] end
  end
  return raised
end

-- Wraps Trainers.foeFromId once: `build(foe)` gets every team the engine
-- builds, before anything else sees it (main.lua runs the scaling, then
-- the difficulty, there).  An error in `build` is printed and the team
-- goes to the battle as it stands.
function TrainerLevels.install(Trainers, build)
  if type(Trainers) ~= "table" or type(Trainers.foeFromId) ~= "function" then return false end
  local original = Trainers._advChallengeFoeFromId or Trainers.foeFromId
  Trainers._advChallengeFoeFromId = original
  Trainers.foeFromId = function(trainerId, ...)
    local foe = original(trainerId, ...)
    if foe then
      local ok, err = pcall(build, foe)
      if not ok then print("[adv_challenge] trainer team left as built: " .. tostring(err)) end
    end
    return foe
  end
  return true
end

-- Held items by pret name (ORAN_BERRY) and back, from the game's own
-- constants: only the ones Scaling names.
function TrainerLevels.itemNames()
  local Constants = engine("constants")
  local session = engine("runtime").getSession()
  local C = Constants.of(Constants.versionOf(session))
  local out = { byId = {}, byName = {} }
  for _, name in ipairs({ "ORAN_BERRY", "SITRUS_BERRY", "EVERSTONE" }) do
    local id = C:id("items", "ITEM_" .. name)
    if id then out.byId[id], out.byName[name] = name, id end
  end
  return out
end

return TrainerLevels
