-- A box of BATTLE HUD: navy title bar, cream body, HP bar, status, and the
-- player's HP in numbers and EXP.
local Paint = require((...):gsub("[^%.]+$", "Paint"))
local BoxCard = {}

local TITLE = 12
local SMALL = { small = true, shadow = "283460" }

-- By the engine's ailment number: poison, paralysis, sleep, freeze, burn and
-- bad poison.
local STATUS = { { "PSN", "9448a0" }, { "PAR", "b88810" }, { "SLP", "787888" }, { "FRZ", "3898b0" },
  { "BRN", "d8602c" }, { "PSN", "703080" } }
local HP = { green = "40b850", yellow = "e8b020", red = "e04838" }

local GLYPHS = {
  M = { color = "7cc8ff", "..####", "....##", "...#.#", ".###..", "#...#.", "#...#.", ".###.." },
  F = { color = "ff9cb0", ".###.", "#...#", "#...#", ".###.", "..#..", ".###.", "..#.." },
  star = { color = "f8dc82", "...#...", "..###..", "#######", ".#####.", "..###..", ".##.##.", "##...##" },
  up = { color = "58d870", ".....", "..#..", ".###.", "#####", ".###.", ".###." },
  down = { color = "f06850", ".....", ".###.", ".###.", "#####", ".###.", "..#.." },
}
-- Darker, for the cream body.
local ON_PAPER = { star = "c08010", up = "2c8c40", down = "c03830" }

local function glyph(name, x, y, color)
  for r, row in ipairs(GLYPHS[name]) do
    for from, run in row:gmatch("()(#+)") do
      Paint.rect(color or GLYPHS[name].color, x + from - 1, y + r - 1, #run, 1)
    end
  end
  return #GLYPHS[name][1] + 2
end

function BoxCard.plate(x, y, w, h)
  Paint.round("black", x + 2, y + 2, w, h, 5, 0.3)
  Paint.round("edge", x, y, w, h, 5)
  Paint.round("paper", x + 1, y + 1, w - 2, h - 2, 4)
  Paint.round("navy", x + 1, y + 1, w - 2, TITLE, 4)
  Paint.rect("navy", x + 1, y + 6, w - 2, TITLE - 5)
  Paint.rect("light", x + 5, y + 1, w - 10, 1)
  Paint.rect("brass", x + 1, y + 1 + TITLE, w - 2, 1)
end

-- Name, level, and the marks that fit between them.  Answers the rest, for
-- the body: a long name must not run into the level.
function BoxCard.title(facts, x, y, w)
  local right = x + w - 5
  if facts.level then
    local level = "Lv" .. facts.level
    right = right - Paint.width(level, true)
    Paint.text(level, right, y, "bright", { small = true, shadow = "3c2c14" })
  end
  Paint.text(facts.name, x + 6, y, "white", SMALL)
  local at, rest = x + 8 + Paint.width(facts.name, true), {}
  for _, mark in ipairs({ facts.gender or false, facts.shiny and "star", facts.up and "up",
    facts.down and "down" }) do
    if mark and at + #GLYPHS[mark][1] < right then
      at = at + glyph(mark, at, y + 3)
    elseif mark and mark ~= facts.gender then
      rest[#rest + 1] = mark
    end
  end
  return rest
end

local function spill(marks, x, y)
  for _, mark in ipairs(marks) do x = x + glyph(mark, x, y, ON_PAPER[mark]) end
  return x
end

local function pill(facts, x, y)
  local known = STATUS[facts.ailment]
  local label = known and known[1] or facts.label and tostring(facts.label):sub(1, 4)
  if not label then return x end
  return x + Paint.pill(label, known and known[2] or "607080", x, y, 22) + 3
end

local function hpBar(facts, x, y, w)
  local color = HP[require("src.ui.game3.battle_chrome").hpColor(facts.hp, facts.max)] or HP.green
  Paint.round("edge", x, y, w, 7, 3)
  Paint.round("4c5470", x + 1, y + 1, w - 2, 5, 2)
  local full = math.min(w - 2, math.floor((w - 2) * facts.hp / facts.max))
  if facts.hp > 0 then full = math.max(1, full) end
  if full == 0 then return end
  Paint.round(color, x + 1, y + 1, full, 5, full > 4 and 2 or 0)
  if full > 4 then
    Paint.rect(Paint.shade(color, 1.35), x + 3, y + 2, full - 4, 1)
    Paint.rect(Paint.shade(color, 0.75), x + 3, y + 5, full - 4, 1)
  end
end

local function hpText(facts, x, right, y)
  local text = facts.hp .. "/" .. facts.max
  Paint.text(text, math.max(x, right - Paint.width(text, true)), y, "ink", { small = true, shadow = "fold" })
end

-- One row below the title: caught mark, status, marks and the bar.  The
-- foes', and everyone's in a double battle.
function BoxCard.short(facts, x, y, w)
  BoxCard.plate(x, y, w, BoxCard.SHORT)
  local rest, at, row = BoxCard.title(facts, x, y, w), x + 6, y + 16
  if facts.caught then
    require("src.ui.game3.battle_chrome").drawPartyBall(at - 1, row - 1, "caught")
    at = at + 10
  end
  at = spill(rest, pill(facts, at, row - 2), row - 1)
  if facts.asText then
    hpText(facts, at, x + w - 7, y + 11)
  else
    hpBar(facts, at, row, x + w - 6 - at)
  end
end

-- The player's in a single battle: the bar, then status and HP, then EXP.
function BoxCard.tall(facts, x, y, w)
  BoxCard.plate(x, y, w, BoxCard.TALL)
  local rest = BoxCard.title(facts, x, y, w)
  hpBar(facts, x + 6, y + 16, w - 12)
  spill(rest, pill(facts, x + 6, y + 24), y + 25)
  local text = facts.hp .. "/" .. facts.max
  Paint.text(text, x + w - 7 - Paint.width(text), y + 22, "ink", { shadow = "fold" })
  Paint.rect("rule", x + 4, y + 35, w - 8, 2)
  Paint.rect("3c98e8", x + 4, y + 35, math.floor((w - 8) * math.max(0, math.min(1, facts.exp or 0))), 2)
end

function BoxCard.safari(label, balls, x, y, w)
  BoxCard.plate(x, y, w, BoxCard.SAFARI)
  Paint.text(label, x + 6, y, "white", SMALL)
  Paint.ball(5, x + 8, y + 13)
  Paint.text("x" .. balls, x + 28, y + 13, "ink", { shadow = "fold" })
end

BoxCard.SHORT, BoxCard.TALL, BoxCard.SAFARI = 25, 39, 29

return BoxCard
