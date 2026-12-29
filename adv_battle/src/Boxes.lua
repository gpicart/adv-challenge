-- BATTLE HUD's boxes in the place of the engine's (Healthbox.draw): where
-- each one goes, sliding and bouncing with the battle's own animations.
local BoxCard = require((...):gsub("[^%.]+$", "BoxCard"))
local Paint = require((...):gsub("[^%.]+$", "Paint"))
local TeamTray = require((...):gsub("[^%.]+$", "TeamTray"))
local Boxes = {}
Boxes.__index = Boxes

-- By battler: 0 and 2 the player's side, 1 and 3 the foe's.
local SINGLE = { [0] = { 124, 70, 112 }, [1] = { 6, 10, 110 } }
local DOUBLE = { [0] = { 128, 60, 108 }, [1] = { 6, 3, 108 }, [2] = { 131, 86, 108 }, [3] = { 1, 29, 108 } }
-- Lower by this much, the foes' leave room for their team's balls.
local UNDER_TRAY = { single = { [1] = 1 }, double = { [1] = 9, [3] = 8 } }
local SAFARI = { 136, 79, 98 }

-- `parts`: engine (Anim, Healthbox, RomText...), facts (BoxFacts), team
-- (FoeTeam), state(), isOn().
function Boxes.new(parts) return setmetatable(parts, Boxes) end

local function idOf(side)
  if side == "player" then return 0 end
  if side == "enemy" then return 1 end
  return tonumber(side)
end

-- The box's own part of the battle's stage: hidden, or on its way in.
function Boxes:entry(id)
  local stage = self.engine.Anim.stage()
  local all = stage and stage.healthbox or {}
  return all[id] or all[id == 0 and "player" or id == 1 and "enemy" or id] or {}
end

local function plain(RomText, ...)
  for _, key in ipairs({ ... }) do
    if RomText.has(key) then return RomText.plain(key) end
  end
  return "SAFARI BALLS"
end

function Boxes:drawSafari(state, ox, oy)
  local label = plain(self.engine.RomText, "gText_SafariBalls", "BattleText_SafariBalls")
  local balls = state.safariState and tonumber(state.safariState.balls) or 0
  BoxCard.safari(label, math.max(0, math.floor(balls)), SAFARI[1] + ox, SAFARI[2] + oy, SAFARI[3])
end

-- The flash of a new level, over the box.
local function shine(entry, x, y, w, h)
  local blend = entry.levelUpBlend
  local strength = blend and tonumber(blend.coeff) or 0
  if strength > 0 then Paint.round("bright", x + 1, y + 1, w - 2, h - 2, 4, math.min(1, strength / 16) * 0.6) end
end

-- The balls go over the first foe's box, or over the other's once that one
-- is alone.
local function holdsTray(state, id)
  return id == 1 or id == 3 and state.absent and state.absent[1]
end

-- Where the box goes, with the foe's balls drawn if they are on it.
function Boxes:place(state, id, ox, oy)
  local kind = state.double and "double" or "single"
  local at = (state.double and DOUBLE or SINGLE)[id]
  local x, y = at[1] + ox, at[2] + oy
  local team = id % 2 == 1 and self.team:of(state)
  if team then
    y = y + UNDER_TRAY[kind][id]
    if holdsTray(state, id) then TeamTray.draw(team, x, y) end
  end
  return x, y, at[3]
end

function Boxes:draw(side, battler, opts)
  local id, state = idOf(side), opts and opts.st or self.state()
  local entry = self:entry(id)
  if entry.visible == false then return end
  local ox = (entry.ox or 0) + (opts and opts.ox or 0)
  local oy = (entry.oy or 0) + (opts and opts.oy or 0)
  if id == 0 and state.safari then return self:drawSafari(state, ox, oy) end
  local x, y, w = self:place(state, id, ox, oy)
  local tall = id == 0 and not state.double
  BoxCard[tall and "tall" or "short"](self.facts:of(state, id, battler), x, y, w)
  shine(entry, x, y, w, tall and BoxCard.TALL or BoxCard.SHORT)
end

function Boxes:install()
  local Healthbox = self.engine.Healthbox
  local own = Healthbox.draw
  Healthbox.draw = function(side, battler, opts)
    if not battler then return end
    if not self.isOn() or not self.state() then return own(side, battler, opts) end
    return self:draw(side, battler, opts)
  end
end

return Boxes
