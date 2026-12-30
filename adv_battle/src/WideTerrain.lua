-- The battle's background when a move shakes it (Earthquake, Magnitude...).
--
-- The games' background is two screens wide, 512 pixels, and goes round, so
-- it has something to show wherever it is moved to.  gen1recomp moves only
-- the 240 pixels seen at rest, and leaves a dark bar at the side.  This
-- draws both screens while it is out of its place.
local WideTerrain = {}
WideTerrain.__index = WideTerrain

local SCREEN = 256         -- the side of each of the two screens
local VIEW_W, VIEW_H = 240, 160

-- parts: Anim, BattleBg, Chrome (battle_chrome)
function WideTerrain.new(parts)
  return setmetatable(parts, WideTerrain)
end

-- How far the background is from its place, as BattleUi reads it.
function WideTerrain:scroll()
  local at = self.Anim._bg3Scroll
  if at == nil then
    local vm = self.Anim.vm()
    at = vm and vm.active and vm.bg3
  end
  if type(at) ~= "table" then return 0, 0 end
  return tonumber(at.x) or 0, tonumber(at.y) or 0
end

-- The screens in sight with the background at `x`, `y`: where each goes, and
-- whether it is the second one.
function WideTerrain.screens(x, y)
  local out = {}
  for row = math.floor(y / SCREEN), math.floor((y + VIEW_H - 1) / SCREEN) do
    for column = math.floor(x / SCREEN), math.floor((x + VIEW_W - 1) / SCREEN) do
      out[#out + 1] = { x = column * SCREEN, y = row * SCREEN, second = column % 2 == 1 }
    end
  end
  return out
end

-- BattleUi has already moved the origin when it asks for the background.
function WideTerrain:draw(key, x, y)
  local terrain = self.Chrome.terrain(key)
  if not (terrain and terrain.image and terrain.postDexImage) then return false end
  love.graphics.setColor(1, 1, 1, 1)
  for _, screen in ipairs(WideTerrain.screens(x, y)) do
    love.graphics.draw(screen.second and terrain.postDexImage or terrain.image, screen.x, screen.y)
  end
  return true
end

function WideTerrain:install()
  local BattleBg = self.BattleBg
  local nextDraw = BattleBg.draw
  function BattleBg.draw(id, enemyOx, playerOx, bgOx)
    local x, y = self:scroll()
    local isSliding = (enemyOx or 0) ~= 0 or (playerOx or 0) ~= 0
    if not isSliding and (x ~= 0 or y ~= 0) and self:draw(BattleBg.sheetKey(id), x, y) then return true end
    return nextDraw(id, enemyOx, playerOx, bgOx)
  end
end

return WideTerrain
