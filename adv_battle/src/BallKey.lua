-- What SELECT does on the battle's menu, frame by frame: a tap throws the
-- ball; held, it opens the picker, LEFT and RIGHT go through the balls, and
-- letting go only leaves that one ready.
--
-- The hold is counted in real seconds, not in frames: sped up, the game runs
-- many frames a second, and a plain tap would last long enough to open it.
--
-- Pure Lua: `clock()` answers the seconds, and `input` is anything with isDown(self, button) and
-- wasPressed(self, button).
local BallKey = {}
BallKey.__index = BallKey

-- Seconds SELECT is held before the picker opens by itself.
BallKey.HOLD = 0.5

function BallKey.new(clock) return setmetatable({ clock = clock, down = false, picking = false }, BallKey) end

function BallKey:reset() self.down, self.since, self.picking = false, nil, false end

local function side(input)
  if input:wasPressed("left") then return -1 end
  if input:wasPressed("right") then return 1 end
  return nil
end

-- One frame.  Answers whether SELECT has the pad, and what happens:
-- "throw", or "move" with -1 or 1.
function BallKey:update(input, canPick)
  if not self.down then
    if not input:wasPressed("select") then return false end
    self:reset()
    self.down, self.since = true, self.clock()
    return true
  end
  if not input:isDown("select") then
    local tapped = not self.picking
    self:reset()
    return true, tapped and "throw" or nil
  end
  local dir = canPick and side(input)
  if canPick and (dir or self.clock() - self.since >= BallKey.HOLD) then self.picking = true end
  return true, dir and "move" or nil, dir or nil
end

return BallKey
