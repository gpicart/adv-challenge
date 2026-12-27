-- The four moves, each on its type's colour with its PP as a bar, and a card
-- with the type, category and PP of the one under the cursor.  EFFECTIVENESS
-- puts its marks on them (MoveMarks), and the card says it of the foe pointed at.
local Paint = require((...):gsub("[^%.]+$", "Paint"))
local Panel = require((...):gsub("[^%.]+$", "Panel"))
local MarkArt = require((...):gsub("[^%.]+$", "MarkArt"))
local MoveMenu = {}
MoveMenu.__index = MoveMenu

-- By the name the game writes, shortened or not.
local TYPES = {
  NORMAL = "8c8c78", FIGHT = "b83c34", FLYING = "7c88d8", POISON = "9448a0", GROUND = "b8903c",
  ROCK = "988440", BUG = "7c9820", GHOST = "605090", STEEL = "8890a8", FIRE = "d8602c", WATER = "3c7cd0",
  GRASS = "48a048", ELECTR = "d0a010", PSYCHC = "d84c80", ICE = "48a8b8", DRAGON = "5c48c8",
  DARK = "544840", FAIRY = "d878a8",
}
TYPES.FIGHTING, TYPES.ELECTRIC, TYPES.PSYCHIC = TYPES.FIGHT, TYPES.ELECTR, TYPES.PSYCHC
local OTHER = TYPES.NORMAL
-- By the engine's Ui.ppColorState: under half, a quarter or less, none, more.
local PP = { [0] = "fair", [1] = "poor", [2] = "poor", [3] = "ink" }

local W, H = 76, 17
local CARD = { x = 165, y = 116, w = 71, h = 40 }

-- `engine`: BattleUi, Moves, Types, RomText.  `split()`: adv_split's exports,
-- nil without it.  `marks`: a MoveMarks.
function MoveMenu.new(engine, split, marks)
  return setmetatable({ engine = engine, split = split, marks = marks, names = {} }, MoveMenu)
end

-- adv_split writes the category with the name in Ruby and Sapphire's own
-- menu, as spaces before it: only the letters count here.
function MoveMenu:typeName(mon, slot, move)
  local id = self.engine.BattleUi.moveTypeOf(mon, slot, move)
  if not self.names[id] then
    self.names[id] = tostring(self.engine.Types.name(id)):gsub("^\252..", "")
  end
  return self.names[id]
end

-- The four places: false for an empty one.
function MoveMenu:rows(mon)
  local rows = {}
  for slot = 1, 4 do
    local id = mon.moves and mon.moves[slot]
    if id and id ~= 0 and id ~= "" then
      local move = self.engine.Moves.get(id)
      local pp = mon.pp and tonumber(mon.pp[slot]) or 0
      rows[slot] = { id = id, name = self.engine.Moves.displayName(id), type = self:typeName(mon, slot, move),
        pp = pp, max = mon.maxPp and tonumber(mon.maxPp[slot]) or move.pp or pp }
    else
      rows[slot] = false
    end
  end
  return rows
end

local function placeOf(slot) return 5 + 80 * ((slot - 1) % 2), 118 + 20 * math.floor((slot - 1) / 2) end

local function button(row, slot, on)
  local x, y = placeOf(slot)
  if not row then return Panel.hole(x, y, W, H) end
  local color = TYPES[row.type] or OTHER
  local shadow = Paint.shade(color, 0.4)
  Panel.button(x, y, W, H, color, on)
  Paint.text(row.name, x + 5, y, Panel.letters(on), { small = true, shadow = shadow })
  local share = row.max > 0 and math.min(1, row.pp / row.max) or 0
  Paint.rect(Paint.shade(color, 0.35), x + 5, y + 13, W - 10, 2)
  Paint.rect(share > 0.25 and "f8f0d0" or "ff6048", x + 5, y + 13, math.ceil((W - 10) * share), 2)
end

function MoveMenu:mark(row)
  local split = self.split()
  local category = split and split.category and split.category(row.id)
  if category and split.Mark then split.Mark.draw(love.graphics, category, CARD.x + 50, CARD.y + 6) end
end

function MoveMenu:details(row)
  Paint.pill(row.type, TYPES[row.type] or OTHER, CARD.x + 5, CARD.y + 5, 42)
  self:mark(row)
  Paint.text("PP", CARD.x + 6, CARD.y + 19, "poor", { small = true })
  local text = row.pp .. "/" .. row.max
  local color = PP[self.engine.BattleUi.ppColorState(row.pp, row.max)]
  Paint.text(text, CARD.x + 65 - Paint.width(text), CARD.y + 19, color, { shadow = "fold" })
end

function MoveMenu:drawCard(row, swapping, target)
  Panel.card(CARD.x, CARD.y, CARD.w, CARD.h)
  if swapping then
    local text = tostring(self.engine.RomText.plain("gText_BattleSwitchWhich"))
    Panel.lines(text, CARD.x + 6, CARD.y + 3, 15, "ink", { shadow = "fold" })
  elseif target then
    MarkArt.target(target, CARD)
  elseif row then
    self:details(row)
  end
end

-- The rows first: asking for a name can make adv_split draw its mark, and the
-- panel goes over it.
function MoveMenu:draw(state)
  local Ui = self.engine.BattleUi
  local battler = state.double and Ui.activeBattlerObject() or state.player
  local rows = self:rows(battler and battler.mon or {})
  Panel.draw()
  local moving = Ui._swap and Ui._moveIndex
  local at = Ui._swap and Ui._swap.cursor + 1 or Ui._moveIndex
  for slot = 1, 4 do
    if slot ~= at then button(rows[slot], slot, slot == moving) end
  end
  button(rows[at], at, true)
  for slot = 1, 4 do
    local x, y = placeOf(slot)
    self.marks:drawOn(state, slot, x + W, y)
  end
  self:drawCard(rows[at], moving, self.marks:target(state))
end

return MoveMenu
