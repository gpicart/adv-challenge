-- The chip with the ball SELECT throws, how many are left and its chance,
-- and the picker that opens over it while SELECT is held.
local Paint = require((...):gsub("[^%.]+$", "Paint"))

local BallChip = { HEIGHT = 17, CORNER = 16, PICKER = 27, WIDTH = 112 }
local KEY, KEY_WIDTH = "SELECT", 35

local function plate(x, y, w, h, drop)
  Paint.round("black", x + 1, y + drop, w, h, 5, 0.3)
  Paint.round("edge", x, y, w, h, 5)
  Paint.round("paper", x + 1, y + 1, w - 2, h - 2, 4)
end

-- The plate, or with `corner` one that comes out of the screen's top left
-- corner: only its lower right corner is round.
local function back(x, y, w, corner)
  if not corner then return plate(x, y, w, BallChip.HEIGHT, 2) end
  plate(x - 6, y - 6, w + 6, BallChip.CORNER + 6, 1)
end

local function tone(chance)
  return chance >= 60 and "good" or chance >= 25 and "fair" or "poor"
end

-- As wide as what it has to say, up to WIDTH.
function BallChip.widthOf(view)
  if view.wide or view.key and view.chance then return BallChip.WIDTH end
  return view.key and 72 or 76
end

-- `view`: ball, count, chance (nil for none), key (whether SELECT
-- throws), wide (as wide as the picker).
function BallChip.draw(view, x, y, corner)
  local w = BallChip.widthOf(view)
  back(x, y, w, corner)
  local at = x + 4
  if view.key then
    Paint.round("navy", x + 3, y + 3, KEY_WIDTH, 11, 3)
    Paint.centered(KEY, x + 3 + math.ceil(KEY_WIDTH / 2), y + 1, "white", { small = true, shadow = "shadow" })
    at = x + 3 + KEY_WIDTH + 1
  end
  Paint.ball(view.ball, at, y + 1)
  Paint.text("x" .. view.count, at + 16, y + 2, "ink", { small = true })
  if view.chance then
    local text = view.chance .. "%"
    Paint.text(text, x + w - 6 - Paint.width(text), y + 1, tone(view.chance), { shadow = "fold" })
  end
end

local function arrows(x, y, w)
  for i = 0, 3 do
    Paint.rect("bright", x + 4 + i, y - i, 1, 1 + 2 * i)
    Paint.rect("bright", x + w - 5 - i, y - i, 1, 1 + 2 * i)
  end
end

local function choice(ball, x, y, on)
  if on then
    Paint.round("bright", x, y, 32, 24, 5)
    Paint.round("edge", x + 1, y + 1, 30, 22, 4)
    Paint.round("light", x + 2, y + 2, 28, 20, 3)
  end
  Paint.ball(ball.ball, x + 8, y + (on and 0 or 1))
  local text = ball.chance and ball.chance .. "%" or "x" .. ball.count
  Paint.centered(text, x + 16, y + 11, on and "white" or "dim", { small = true, shadow = "shadow" })
end

-- `balls`: the one before, the one ready and the one after; the sides may
-- be nil.  Drawn on navy: the panel's, or with `corner` a card of its own
-- that comes out from behind the chip.
function BallChip.picker(balls, x, y, corner)
  local w = BallChip.WIDTH
  if corner then
    local tall = BallChip.PICKER + 8
    Paint.round("black", x - 5, y - 4, w + 6, tall, 5, 0.3)
    Paint.round("edge", x - 6, y - 6, w + 6, tall, 5)
    Paint.round("navy", x - 5, y - 5, w + 4, tall - 2, 4)
  end
  local middle = x + math.floor(w / 2) - 16
  for k = -1, 1 do
    if balls[k] then choice(balls[k], middle + k * 34, y + 1, k == 0) end
  end
  if balls[-1] or balls[1] then arrows(x, y + 13, w) end
end

return BallChip
