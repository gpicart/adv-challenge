-- The brush of Advance Battle: the POKéPAD's colours, rounded plates and the
-- game's own letters, pixel by pixel on the 240x160 screen.
local Paint = {}

Paint.COLORS = {
  edge = "080a1a", navy = "1c2c5c", deep = "121c40", light = "344e8c", seam = "607cbe",
  paper = "f8eed2", rule = "c4b488", fold = "dcd0a8", ink = "383c54",
  brass = "daa640", bright = "f8dc82", bronze = "a06c28",
  white = "ffffff", black = "000000", shadow = "0c1430", dim = "a8b4dc",
  good = "2c8c40", fair = "b87408", poor = "c03830",
}
local COLORS = Paint.COLORS

local CLEAR = { 0, 0, 0, 0 }
local parsed = {}

-- "rrggbb", or a name of COLORS, as the engine's fonts want it.
function Paint.rgba(color)
  local hex = COLORS[color] or color
  if not parsed[hex] then
    parsed[hex] = { tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255,
      tonumber(hex:sub(5, 6), 16) / 255, 1 }
  end
  return parsed[hex]
end

function Paint.rect(color, x, y, w, h, alpha)
  local c = Paint.rgba(color)
  love.graphics.setColor(c[1], c[2], c[3], alpha or 1)
  love.graphics.rectangle("fill", x, y, w, h)
  love.graphics.setColor(1, 1, 1, 1)
end

-- How far in a corner of radius `r` starts, `line` rows from its edge.
local function inset(r, line)
  if line >= r then return 0 end
  local d = r - line - 0.5
  return math.max(0, math.floor(r - math.sqrt(r * r - d * d) + 0.5))
end

function Paint.round(color, x, y, w, h, r, alpha)
  for line = 0, h - 1 do
    local cut = inset(r, math.min(line, h - 1 - line))
    Paint.rect(color, x + cut, y + line, w - 2 * cut, 1, alpha)
  end
end

-- The letters of the game being played.
local function face()
  local Profile, Runtime = require("src.core.game3.profile"), require("src.core.game3.runtime")
  return require(Profile.forSession(Runtime.getSession()).font.module)
end

-- Pixels up that bring a game's letters to where Emerald's are: Ruby and
-- Sapphire's small ones sit low, FireRed and LeafGreen's large ones high.
local LIFT = { rs = { small = 4, large = 0 }, frlg = { small = 0, large = -1 } }

local function lift(small)
  local own = LIFT[require("src.ui.game3.battle_chrome").layout()]
  return own and own[small and "small" or "large"] or 0
end

-- `style`: small, shadow (a colour; none without it).
function Paint.text(text, x, y, color, style)
  style = style or {}
  face().draw(text, x, y - lift(style.small), { small = style.small, colors = {
    fg = Paint.rgba(color), shadow = style.shadow and Paint.rgba(style.shadow) or CLEAR, bg = CLEAR } })
end

function Paint.width(text, small) return face().measure(text, { small = small }) end

-- Centred on `x`.
function Paint.centered(text, x, y, color, style)
  Paint.text(text, x - math.floor(Paint.width(text, style and style.small) / 2), y, color, style)
end

-- The colour, darker (`by` under 1) or lighter.
local shades = {}
function Paint.shade(color, by)
  local key = color .. by
  shades[key] = shades[key] or (COLORS[color] or color):gsub("%x%x", function(part)
    return ("%02x"):format(math.min(255, math.floor(tonumber(part, 16) * by)))
  end)
  return shades[key]
end

-- A label on its colour, `w` wide or as wide as it needs.  Answers its width.
function Paint.pill(label, color, x, y, w)
  w = w or Paint.width(label, true) + 6
  Paint.round(Paint.shade(color, 0.5), x, y, w, 10, 3)
  Paint.round(color, x + 1, y + 1, w - 2, 8, 2)
  local at = x + math.floor((w - Paint.width(label, true)) / 2 + 0.5)
  Paint.text(label, at, y - 2, "white", { small = true, shadow = Paint.shade(color, 0.5) })
  return w
end

-- A ball's picture by its item, as the one that is thrown: the engine knows
-- which, and other mods' balls too.
function Paint.picture(item)
  local id = require("src.core.game3.battle.ball_open").ballIdForItem(item)
  return require("src.core.game3.battle.ui").ballQuad(id, 0)
end

function Paint.ball(item, x, y)
  local image, quad = Paint.picture(item)
  if not image then return end
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(image, quad, x, y)
end

return Paint
