-- BATTLE HUD's card of a new level, in the place of the game's window
-- (src/ui/game3/stat_growth.lua): what each stat had and gained, then, with A,
-- what it has.
local BoxCard = require((...):gsub("[^%.]+$", "BoxCard"))
local Paint = require((...):gsub("[^%.]+$", "Paint"))
local LevelCard = {}
LevelCard.__index = LevelCard

-- Over the player's box and as wide, clear of the panel with the message.
local X, Y, WIDTH, HEIGHT = 124, 8, 112, 101
local TOP, STEP = 14, 14
local STATS = { "maxHp", "atk", "def", "spa", "spd", "spe" }
local COLORS = { maxHp = "e04838", atk = "e8883c", def = "e0b828", spa = "5078d8", spd = "48a858", spe = "d85890" }

-- `engine`: StatGrowth, ExpSeq, Pokemon, Profile, RomText.
function LevelCard.new(engine, isOn) return setmetatable({ engine = engine, isOn = isOn }, LevelCard) end

-- The stats' names as the game being played writes them, by stat.
function LevelCard:names()
  local ui, RomText = self.engine.Profile.forSession(nil).ui or {}, self.engine.RomText
  local keys = ui.party and ui.party.text and ui.party.text.levelUpStats
  local names = {}
  for i, stat in ipairs(STATS) do
    names[stat] = keys and RomText.plain(keys[i]) or RomText.at("sLevelUpWindowStatNames", i - 1)
  end
  return names
end

-- The level the window is about.  With several in one battle the Pokemon has
-- the last one already; the engine's step being played says which it is.
function LevelCard:level()
  local ExpSeq, window = self.engine.ExpSeq, self.engine.StatGrowth
  local step = ExpSeq._steps and ExpSeq._steps[ExpSeq._i]
  local data = step and step.data
  if data and data.newStats == window._newStats and data.level then return data.level end
  return window._mon and window._mon.level
end

-- A row for each stat: what it had, what it has and the difference.
function LevelCard.rows(old, new)
  local rows = {}
  for i, stat in ipairs(STATS) do
    local before, now = tonumber(old[stat]) or 0, tonumber(new[stat]) or 0
    rows[i] = { stat = stat, before = before, now = now, gain = now - before }
  end
  return rows
end

local function rightText(value, right, y, color)
  local text = tostring(value)
  Paint.text(text, right - Paint.width(text), y, color, { shadow = "fold" })
end

local function gainOf(row)
  local tone = row.gain > 0 and "good" or row.gain < 0 and "poor" or "rule"
  return (row.gain < 0 and "-" or "+") .. math.abs(row.gain), tone
end

local function drawRow(row, name, y, isFirst)
  Paint.rect(COLORS[row.stat], X + 5, y + 2, 2, STEP - 4)
  Paint.text(name, X + 11, y, "ink", { shadow = "fold" })
  if isFirst then
    local text, tone = gainOf(row)
    rightText(row.before, X + 84, y, "ink")
    rightText(text, X + WIDTH - 6, y, tone)
  else
    rightText(row.now, X + WIDTH - 6, y, row.gain > 0 and "good" or "ink")
  end
end

function LevelCard:draw()
  local window, names = self.engine.StatGrowth, self:names()
  local name = window._mon and self.engine.Pokemon.displayMonName(window._mon) or ""
  BoxCard.plate(X, Y, WIDTH, HEIGHT)
  BoxCard.title({ name = name, level = self:level() }, X, Y, WIDTH)
  for i, row in ipairs(LevelCard.rows(window._oldStats or {}, window._newStats or {})) do
    local y = Y + TOP + (i - 1) * STEP
    if i % 2 == 0 then Paint.rect("fold", X + 1, y, WIDTH - 2, STEP, 0.45) end
    drawRow(row, names[row.stat], y, window._page == 1)
  end
end

function LevelCard:install()
  local window = self.engine.StatGrowth
  local own = window.draw
  window.draw = function(...)
    if not (self.isOn() and window.isOpen()) then return own(...) end
    return self:draw()
  end
end

return LevelCard
