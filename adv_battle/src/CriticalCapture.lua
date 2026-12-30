-- CRITICAL CATCH: the later games' critical capture, before the game's own
-- roll (docs/dev/battle-plan.md).
--
-- The odds of the throw (Catching.catchOdds, 1 to 255) times a factor that
-- grows with the species caught, over six, against a byte.  One that comes
-- out always catches; if not, the game rolls its four shakes as ever.
local CriticalCapture = {}
CriticalCapture.__index = CriticalCapture

local MASTER = 1
local SHAKES = 4    -- what the engine answers for a catch

-- Species caught -> factor, highest first: the later games' steps on this
-- generation's 386 species, at twice their factors, and the first one early
-- (it would be 18): with five a new player sees one soon.
CriticalCapture.STEPS = { { 357, 5 }, { 268, 4 }, { 178, 3 }, { 89, 2 }, { 5, 1 } }

function CriticalCapture.factor(caught)
  for _, step in ipairs(CriticalCapture.STEPS) do
    if caught >= step[1] then return step[2] end
  end
  return 0
end

-- What a byte has to be under, for those odds and that many species.
function CriticalCapture.under(odds, caught)
  return math.floor(math.min(255, odds) * CriticalCapture.factor(caught) / 6)
end

-- `parts`: Catching, isOn(), caught() (how many species the save has).
function CriticalCapture.new(parts) return setmetatable(parts, CriticalCapture) end

-- A Master Ball, or a mod's ball that never fails, has nothing critical.
function CriticalCapture:neverFails(ball)
  local own = self.Catching.modBalls and self.Catching.modBalls[ball]
  return ball == MASTER or (own and own.autoCatch) or false
end

-- What a byte has to be under for this throw; 0 for never.
function CriticalCapture:threshold(ball, odds)
  if not self.isOn() or self:neverFails(ball) then return 0 end
  return CriticalCapture.under(odds, self.caught())
end

local function byte(rng)
  if type(rng) == "function" then return rng(0, 255) end
  return love.math.random(0, 255)
end

-- The next throw that can be critical is, whatever the Pokedex: for tests.
function CriticalCapture:force() self.forced = true end

function CriticalCapture:roll(ball, odds, rng)
  if not self.isOn() or self:neverFails(ball) then return false end
  local forced = self.forced
  self.forced = nil
  if forced then return true end
  local threshold = self:threshold(ball, odds)
  return threshold > 0 and byte(rng) < threshold
end

-- The engine's hook catch.rate: `context` has ballId, rate (the odds) and rng.
function CriticalCapture:answer(nextFn, item, mon, species, context)
  self.came = self:roll(context.ballId, context.rate, context.rng)
  if self.came then return true, SHAKES end
  return nextFn(item, mon, species, context)
end

-- Whether the throw just rolled was critical, once.
function CriticalCapture:take()
  local came = self.came
  self.came = nil
  return came or false
end

return CriticalCapture
