-- The chance a ball has to catch, as a whole percentage.
--
-- The engine works out the odds of a throw (Catching.catchOdds: ball, HP,
-- status, species), 1 to 255, and from them the odds of one shake; four in a
-- row are a catch.  This is that sum, without the dice.  A critical capture
-- (CriticalCapture.lua) is rolled before them, so its chance goes first.
--
-- Pure Lua: `Catching` is handed in.
local CatchChance = {}

local SURE = 255    -- odds that need no dice
local SHAKES = 4
local DICE = 65536  -- a shake holds when a number below this is under its odds

-- The chance for those odds, with a critical capture when a byte is under
-- `critical`: 100 only when it cannot fail, never 0.
function CatchChance.percent(odds, critical)
  if odds >= SURE then return 100 end
  local shake = math.floor(1048560 / math.sqrt(math.sqrt(16711680 / odds)))
  local first = (critical or 0) / 256
  local chance = math.floor((first + (1 - first) * (shake / DICE) ^ SHAKES) * 100 + 0.5)
  return math.max(1, math.min(99, chance))
end

-- `ball`'s chance on the wild Pokemon of `state`, the battle's; nil when the
-- engine cannot tell.  `criticalOf(ball, odds)`: what the byte has to be under.
function CatchChance.of(Catching, ball, state, session, criticalOf)
  if not (state and state.enemy) then return nil end
  local ok, odds = pcall(Catching.catchOdds, ball, state.enemy, state, session)
  odds = ok and tonumber(odds)
  return odds and CatchChance.percent(odds, criticalOf and criticalOf(ball, odds)) or nil
end

return CatchChance
