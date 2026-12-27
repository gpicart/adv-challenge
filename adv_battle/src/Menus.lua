-- BATTLE HUD's panel in the place of the engine's.
--
-- The engine draws its menus itself, inside Ui.draw, by Ui._mode.  With the
-- HUD on, that draw runs with no mode, and ours come from the call it makes
-- for the menus' frames (Ui.drawMenuFrames), at the same depth: below the
-- bag, the party and the questions.
local Panel = require((...):gsub("[^%.]+$", "Panel"))
local Menus = {}
Menus.__index = Menus

local OURS = { menu = true, moves = true, target = true }

-- `parts`: BattleUi, Chrome, actions (ActionMenu), moves (MoveMenu), marks
-- (MoveMarks, which the game's own window has too with the HUD off),
-- isPicking(), isOn().
function Menus.new(parts) return setmetatable(parts, Menus) end

function Menus:drawMenu()
  local state = self.BattleUi._st
  if self.mode == "menu" then
    self.actions:draw(state, self.isPicking())
  elseif self.mode then
    self.moves:draw(state)
  end
end

function Menus:installPanel()
  local Ui, Chrome = self.BattleUi, self.Chrome
  local ownPanel, ownFrames = Chrome.drawPanel, Ui.drawMenuFrames
  Chrome.drawPanel = function(...)
    if self.isOn() and Ui._st then return Panel.draw() end
    return ownPanel(...)
  end
  Ui.drawMenuFrames = function(...)
    if self.isOn() and Ui._st then return self:drawMenu() end
    ownFrames(...)
    if Ui._st and (Ui._mode == "moves" or Ui._mode == "target") then self.marks:drawPlain(Ui._st) end
  end
end

function Menus:install()
  local Ui = self.BattleUi
  local own = Ui.draw
  self:installPanel()
  Ui.draw = function(...)
    if not (self.isOn() and Ui._st and OURS[Ui._mode]) then return own(...) end
    self.mode, Ui._mode = Ui._mode, "none"
    local ok, why = pcall(own, ...)
    Ui._mode, self.mode = self.mode, nil
    if not ok then error(why, 0) end
  end
end

return Menus
