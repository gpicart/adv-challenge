-- The marks of EFFECTIVENESS, pixel by pixel, and the card of the foe pointed
-- at.  Their shapes tell them apart without the colours.
local Paint = require((...):gsub("[^%.]+$", "Paint"))
local MarkArt = {}

local UP = { "..#..", ".###.", "#####" }
local DOWN = { "#####", ".###.", "..#.." }
-- Two arrows in the height of a small plate.
local UP2 = { "..#..", ".###.", "..#..", ".###.", "#####" }
local DOWN2 = { "#####", ".###.", "..#..", ".###.", "..#.." }
local GREEN, RED, GREY = "2c8c40", "c03830", "687088"

local MARKS = {
  super = { color = GREEN, shape = UP, words = { "Super", "effective" } },
  super2 = { color = GREEN, shape = UP, double = UP2, words = { "Super", "effective" } },
  weak = { color = RED, shape = DOWN, words = { "Not very", "effective" } },
  weak2 = { color = RED, shape = DOWN, double = DOWN2, words = { "Not very", "effective" } },
  none = { color = GREY, shape = { "#...#", ".#.#.", "..#..", ".#.#.", "#...#" }, words = { "No", "effect" } },
  same = { color = "8c8c78", shape = { "#####" }, words = { "Normal", "damage" } },
  -- An empty place: nothing is told of that foe.
  unknown = { color = "28386c", shape = {} },
}

local function shape(rows, x, y, color)
  for r, row in ipairs(rows) do
    for from, run in row:gmatch("()(#+)") do Paint.rect(color, x + from - 1, y + r - 1, #run, 1) end
  end
end

-- Five pixels wide from `x`, its middle at `y`.
local function sign(mark, x, y, color)
  local h = #mark.shape
  if not mark.double then return shape(mark.shape, x, y - math.floor(h / 2), color) end
  shape(mark.shape, x, y - h, color)
  shape(mark.shape, x, y + 1, color)
end

function MarkArt.badge(name, x, y)
  local mark = MARKS[name]
  Paint.round("edge", x - 1, y - 1, 11, 11, 4)
  Paint.round(mark.color, x, y, 9, 9, 3)
  sign(mark, x + 2, y + 4, "white")
end

-- Two smaller ones side by side, up to `edge`: no long name is covered.
function MarkArt.pair(left, right, edge, y)
  Paint.round("edge", edge - 17, y - 1, 17, 9, 3)
  for i, mark in ipairs({ MARKS[left], MARKS[right] }) do
    local x, rows = edge - 24 + 8 * i, mark.double or mark.shape
    Paint.round(mark.color, x, y, 7, 7, 2)
    shape(rows, x + 1, y + 3 - math.floor(#rows / 2), "white")
  end
end

function MarkArt.plain(name, x, y) sign(MARKS[name], x, y, MARKS[name].color) end

-- Over a card at `at` (x, y, w, h): the foe's name and what the move does.
function MarkArt.target(target, at)
  local mark = MARKS[target.mark]
  local x, y, w, h = at.x + 1, at.y + 12, at.w - 2, at.h - 13
  local style = { small = true, shadow = Paint.shade(mark.color, 0.5) }
  Paint.centered(target.name, at.x + math.floor(at.w / 2), at.y - 1, "ink", { small = true, shadow = "fold" })
  Paint.round(mark.color, x, y, w, h, 4)
  Paint.rect(mark.color, x, y, w, 5)
  Paint.rect(Paint.shade(mark.color, 1.3), x, y, w, 1)
  sign(mark, x + 5, y + 13, "white")
  for i, word in ipairs(mark.words) do Paint.centered(word, x + 40, y + 11 * (i - 1), "white", style) end
end

return MarkArt
