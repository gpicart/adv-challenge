-- LAST BALL and CATCH CHANCE on the battle's menu: SELECT read before the
-- game's own pad, and the chip: in the screen's top left corner on the game's
-- screen, over the foe's box, and in the panel with BATTLE HUD.
local BallTurn = {}
BallTurn.__index = BallTurn

-- The chip's place, and the picker's: a card of its own under the foe's box on
-- the game's screen, in the question's place with BATTLE HUD.  The foe's box
-- starts at line 16: the chip in the corner ends above it.
local OWN = { x = -2, y = -2, corner = true, pickerX = 8, pickerY = 48, card = true }
local HUD = { x = 4, y = 140, corner = false, pickerX = 4, pickerY = 114, card = false }

-- `parts`: BattleUi, pouch, key, chip (BallChip), chanceOf(ball), option(key).
function BallTurn.new(parts) return setmetatable(parts, BallTurn) end

function BallTurn:throws() return self.option("lastBall") == "on" end
function BallTurn:tells() return self.option("catchChance") == "on" end

-- One frame of the pad; true when SELECT has it.
function BallTurn:handle(input)
  if not (self:throws() and self.pouch:ready()) then
    self.key:reset()
    return false
  end
  local taken, what, dir = self.key:update(input, #self.pouch:rows() > 1)
  if what == "throw" then self.pouch:throw() end
  if what == "move" then self.pouch:move(dir) end
  return taken
end

function BallTurn:view(row)
  return { ball = tonumber(row.id), count = row.qty, key = self:throws(),
    chance = self:tells() and self.chanceOf(tonumber(row.id)) or nil }
end

-- The one ready and its neighbours; with two balls, only the other one after.
function BallTurn:around()
  local many = #self.pouch:rows()
  local function at(steps)
    local row = self.pouch:beside(steps)
    return row and self:view(row)
  end
  return { [-1] = many > 2 and at(-1) or nil, [0] = at(0), [1] = many > 1 and at(1) or nil }
end

-- The ball the chip shows now, nil for no chip.
function BallTurn:shown(onMenu)
  return (self:throws() or self:tells()) and self.pouch:ready(onMenu) or nil
end

function BallTurn:draw()
  local row = self:shown()
  if not row or not self.BattleUi.bottomUIVisible() then return end
  local place = self.option("hud") == "on" and HUD or OWN
  self.chip.draw(self:view(row), place.x, place.y, place.corner)
  if self.key.picking then self.chip.picker(self:around(), place.pickerX, place.pickerY, place.card) end
end

function BallTurn:install()
  local Ui = self.BattleUi
  local ownInput, ownDraw = Ui.handleInput, Ui.draw
  Ui.handleInput = function(input)
    if self:handle(input) then return true end
    return ownInput(input)
  end
  Ui.draw = function(...)
    ownDraw(...)
    self:draw()
  end
end

return BallTurn
