-- BATTLE HUD's bottom panel and its buttons.  Navy: the engine writes the
-- battle's messages on it in white.
local Paint = require((...):gsub("[^%.]+$", "Paint"))
local Panel = {}

local TOP, HEIGHT, WIDTH = 112, 48, 240
local STITCH = "16244e"

function Panel.draw()
  Paint.rect("edge", 0, TOP, WIDTH, HEIGHT)
  Paint.rect("navy", 0, TOP + 2, WIDTH, HEIGHT - 2)
  Paint.rect("brass", 0, TOP, WIDTH, 1)
  Paint.rect("bronze", 0, TOP + 1, WIDTH, 1)
  Paint.rect("light", 0, TOP + 2, WIDTH, 1)
  for x = 4, WIDTH - 4, 6 do Paint.rect(STITCH, x, TOP + HEIGHT - 3, 3, 1) end
end

-- A button of that colour; the one under the cursor (`on`) is brighter, with
-- a gold ring.  Draw it last: its ring goes over its neighbours.
function Panel.button(x, y, w, h, color, on)
  if on then Paint.round("bright", x - 2, y - 2, w + 4, h + 4, 6) end
  Paint.round("edge", x - 1, y - 1, w + 2, h + 2, 5)
  local face = on and color or Paint.shade(color, 0.72)
  Paint.round(Paint.shade(face, 0.7), x, y, w, h, 4)
  Paint.round(face, x, y, w, h - 2, 4)
  Paint.rect(Paint.shade(face, 1.3), x + 4, y + 1, w - 8, 1)
end

-- An empty place.
function Panel.hole(x, y, w, h)
  Paint.round(STITCH, x, y, w, h, 4)
  Paint.centered("-", x + math.floor(w / 2), y + 1, "seam")
end

-- A cream card, for what the buttons say more of.
function Panel.card(x, y, w, h)
  Paint.round("edge", x, y, w, h, 5)
  Paint.round("paper", x + 1, y + 1, w - 2, h - 2, 4)
end

-- `text` on its lines from (x, y).
function Panel.lines(text, x, y, step, color, style)
  for line in (text:gsub("\\n", "\n") .. "\n"):gmatch("(.-)\n") do
    Paint.text(line, x, y, color, style)
    y = y + step
  end
end

function Panel.letters(on) return on and "white" or "e8e4d8" end

return Panel
