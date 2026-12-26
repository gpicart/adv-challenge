-- The chance a ball has to catch, as a whole percentage.
--
-- The engine works out the odds of a throw (Catching.catchOdds: ball, HP,
-- status, species), 1 to 255, and from them the odds of one shake; four in a
-- row are a catch.  This is that sum, without the dice.
--
-- Pure Lua: `Catching` is handed in.
local CatchChance = {}

local SURE = 255    -- odds that need no dice
local SHAKES = 4
local DICE = 65536  -- a shake holds when a number below this is under its odds

-- The chance for those odds: 100 only when it cannot fail, never 0.
function CatchChance.percent(odds)
  if odds >= SURE then return 100 end
  local shake = math.floor(1048560 / math.sqrt(math.sqrt(16711680 / odds)))
  local chance = math.floor((shake / DICE) ^ SHAKES * 100 + 0.5)
  return math.max(1, math.min(99, chance))
end

-- `ball`'s chance on the wild Pokemon of `state`, the battle's; nil when the
-- engine cannot tell.
function CatchChance.of(Catching, ball, state, session)
  if not (state and state.enemy) then return nil end
  local ok, odds = pcall(Catching.catchOdds, ball, state.enemy, state, session)
  return ok and tonumber(odds) and CatchChance.percent(odds) or nil
end

return CatchChance
