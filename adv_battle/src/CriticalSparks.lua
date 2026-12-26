-- What a critical capture draws around its ball, pixel by pixel on the
-- 240x160 screen: the golden trail of the throw, sparkles, a flash, and the
-- battle gone dark.  CriticalShow.lua says when.
local CriticalSparks = {}
CriticalSparks.__index = CriticalSparks

local WHITE, YELLOW, GOLD, EMBER = { 1, 1, 1 }, { 1, 0.91, 0.42 }, { 0.98, 0.66, 0.16 }, { 0.78, 0.36, 0.10 }
local NIGHT = { 0.04, 0.04, 0.2 }
local SCREEN, PANEL = 240, 112    -- the battle ends where the panel starts
local TRAIL, TRAIL_WIDTH = 14, 7
-- The arms of a sparkle along its life, and of the flash, a frame each.
local LIFE = { 1, 2, 4, 5, 4, 3, 3, 2, 1, 0 }
local FLASH = { 5, 9, 13, 17, 19, 19, 17, 15, 13, 11, 9, 8, 6, 5, 4, 3, 2, 1 }

function CriticalSparks.new()
  return setmetatable({ sparkles = {}, trail = {}, dropped = 0, dark = 0, darkTo = 0 }, CriticalSparks)
end

-- One sparkle that drifts by `vx`, `vy` for `life` frames, `size` times as big.
function CriticalSparks:sparkle(x, y, vx, vy, life, size, weight)
  table.insert(self.sparkles, { x = x, y = y, vx = vx, vy = vy, life = life, size = size or 1,
    weight = weight or 0, age = 0 })
end

-- `count` sparkles out of x, y.  `spec`: speed, size, turn (of a step), weight.
function CriticalSparks:burst(x, y, count, spec)
  for i = 0, count - 1 do
    local angle = (i + (spec.turn or 0)) / count * 2 * math.pi
    local dx, dy = math.cos(angle), math.sin(angle)
    self:sparkle(x + dx * 7, y + dy * 7, dx * spec.speed, dy * spec.speed, 20 + (i % 2) * 6, spec.size, spec.weight)
  end
end

function CriticalSparks:startFlash() self.flash = 1 end
-- How dark the battle goes, in sixteenths, one a frame.
function CriticalSparks:darken(level) self.darkTo = level end

-- The ball passed by x, y.
function CriticalSparks:follow(x, y)
  self.follows = true
  table.insert(self.trail, { x, y })
  local n = #self.trail + self.dropped
  if n % 3 == 0 then self:sparkle(x + n * 7 % 9 - 4, y + n * 5 % 9 - 4, -0.35, 0.25, 18) end
end

function CriticalSparks:isOver()
  return #self.sparkles == 0 and #self.trail == 0 and not self.flash and self.dark == 0 and self.darkTo == 0
end

local function moveSparkles(sparkles)
  local left = {}
  for _, s in ipairs(sparkles) do
    s.age, s.x, s.y = s.age + 1, s.x + s.vx, s.y + s.vy
    s.vx, s.vy = s.vx * 0.96, s.vy * 0.96 + s.weight
    if s.age < s.life then left[#left + 1] = s end
  end
  return left
end

-- The trail keeps its length while the ball flies, and then runs into it.
function CriticalSparks:shorten()
  local cut = self.follows and #self.trail - TRAIL or 2
  for _ = 1, math.min(cut, #self.trail) do
    table.remove(self.trail, 1)
    self.dropped = self.dropped + 1
  end
  self.follows = false
end

function CriticalSparks:tick()
  self.sparkles = moveSparkles(self.sparkles)
  self:shorten()
  if self.flash then self.flash = self.flash < #FLASH and self.flash + 1 or nil end
  if self.dark ~= self.darkTo then self.dark = self.dark + (self.dark < self.darkTo and 1 or -1) end
end

local function color(c, alpha) love.graphics.setColor(c[1], c[2], c[3], alpha or 1) end
local function rect(c, x, y, w, h)
  color(c)
  love.graphics.rectangle("fill", x, y, w, h)
end

local function diamond(c, x, y, r)
  for i = -r, r do rect(c, x + i, y - (r - math.abs(i)), 1, 2 * (r - math.abs(i)) + 1) end
end

-- A star of four points, white in the middle and gold at the tips.
local function star(x, y, arm)
  x, y = math.floor(x + 0.5), math.floor(y + 0.5)
  if arm <= 0 then return rect(GOLD, x, y, 1, 1) end
  if arm >= 4 then diamond(GOLD, x, y, math.floor(arm * 0.4 + 0.5)) end
  for i = -arm, arm do
    local far = math.abs(i) / arm
    local tone = far > 0.75 and GOLD or far > 0.45 and YELLOW or WHITE
    local thick = arm >= 7 and far < 0.4 and 1 or 0
    rect(tone, x + i, y - thick, 1, 2 * thick + 1)
    rect(tone, x - thick, y + i, 2 * thick + 1, 1)
  end
  if arm >= 2 then diamond(arm >= 4 and WHITE or YELLOW, x, y, math.floor(arm / 3)) end
end

local function disc(x, y, r)
  x, y = math.floor(x + 0.5), math.floor(y + 0.5)
  for line = -r, r do
    local half = math.floor(math.sqrt(r * r + r * 0.8 - line * line))
    love.graphics.rectangle("fill", x - half, y + line, 2 * half + 1, 1)
  end
end

-- One colour over the other, each thinner, and all of them thinner far back.
local function drawTrail(trail)
  for layer, tone in ipairs({ EMBER, GOLD, YELLOW, WHITE }) do
    color(tone)
    for i = 2, #trail do
      local from, to = trail[i - 1], trail[i]
      local r = math.floor(i / #trail * TRAIL_WIDTH + 0.5) - (layer - 1) * 2 + (layer > 1 and 1 or 0)
      for step = 0, r >= 0 and 2 or -1 do
        disc(from[1] + (to[1] - from[1]) * step / 3, from[2] + (to[2] - from[2]) * step / 3, r)
      end
    end
  end
end

-- Behind the ball, which is at x, y: the dark, the trail and the flash.
function CriticalSparks:drawBehind(x, y)
  if self.dark > 0 then
    color(NIGHT, self.dark / 16)
    love.graphics.rectangle("fill", 0, 0, SCREEN, PANEL)
  end
  drawTrail(self.trail)
  if self.flash then star(x, y, FLASH[self.flash]) end
  color(WHITE)
end

function CriticalSparks:drawFront()
  for _, s in ipairs(self.sparkles) do
    local arm = LIFE[math.floor(s.age / s.life * #LIFE) + 1]
    star(s.x, s.y, math.floor(arm * s.size + 0.5))
  end
  color(WHITE)
end

return CriticalSparks
