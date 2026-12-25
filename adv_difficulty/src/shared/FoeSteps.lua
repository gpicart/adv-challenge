-- What the mods of the pack do to a ROM trainer's team, where the engine
-- builds it (src/core/game3/scripting/trainers.lua `Trainers.foeFromId`:
-- the battle scripts, the trainers who spot the player, rematches, two
-- opponents, Steven beside the player).
--
-- API 3's `trainer.party` records take no new move, EV, IV or personality on
-- Gen 3, the engine's own rows do (permission engine_internals).  The first
-- mod to load wraps the function and the rest leave their step beside it, so
-- the steps run in this file's order whichever loads first: the difficulty
-- picks moves, items and training for the levels the scaling gave.
local FoeSteps = {}

FoeSteps.ORDER = { "scaling", "difficulty" }
FoeSteps.FIELD = "_advChallengeFoeSteps"

-- Every step that is there; one that fails leaves the team as it was.
local function run(steps, foe)
  for _, name in ipairs(FoeSteps.ORDER) do
    if steps[name] then
      local ok, err = pcall(steps[name], foe)
      if not ok then print(("[%s] trainer team left as built: %s"):format(name, tostring(err))) end
    end
  end
end

-- `step(foe)` changes a team in place; one put again takes its own place.
-- False off a Gen 3 boot.
function FoeSteps.install(Trainers, name, step)
  if type(Trainers) ~= "table" or type(Trainers.foeFromId) ~= "function" then return false end
  local steps = Trainers[FoeSteps.FIELD]
  if not steps then
    steps = {}
    Trainers[FoeSteps.FIELD] = steps
    local original = Trainers.foeFromId
    Trainers.foeFromId = function(trainerId, ...)
      local foe = original(trainerId, ...)
      if foe then run(steps, foe) end
      return foe
    end
  end
  steps[name] = step
  return true
end

return FoeSteps
