-- EFFECTIVENESS: which mark each move has, and where it goes, on BATTLE
-- HUD's buttons or in the game's own window.
local MarkArt = require((...):gsub("[^%.]+$", "MarkArt"))
local MoveMarks = {}
MoveMarks.__index = MoveMarks

local LEFT, RIGHT = 3, 1   -- the foes, as they stand on the screen
-- After each column's names, by the game's own window.
local PLAIN = { emerald = { 76, 149 }, frlg = { 74, 147 }, rs = { 81, 160 } }

-- `parts`: engine (BattleUi, Moves, State, Rules, Chrome), matchup
-- (Matchup), known (KnownFoes), adapter(), isVeiled(state, id), option(key).
function MoveMarks.new(parts) return setmetatable(parts, MoveMarks) end

function MoveMarks:canSee(state, id, foe)
  local value = self.option("effectiveness")
  if value == "off" or self.isVeiled(state, id) then return false end
  return value == "always" or self.known:isKnown(foe)
end

-- What the player may know of that foe, for Matchup.
function MoveMarks:look(foe)
  local adapter, shape = self.adapter(), foe.expTransform or foe
  return {
    type1 = shape.type1 or foe.type1, type2 = shape.type2 or foe.type2,
    identified = foe.expIdentified and true or false,
    -- Flying types too; an Air Balloon says so as its holder comes in.
    floats = adapter and adapter:hasType(foe, self.matchup.Types.ID.FLYING) or false,
    ability = adapter and self.known:abilityOf(foe, adapter:abilityOf(foe)) or nil,
  }
end

function MoveMarks:against(state, mon, slot, id)
  local move, foe = mon.moves and mon.moves[slot], self.engine.State.battler(state, id)
  if not (foe and move and move ~= 0 and move ~= "") or not self:canSee(state, id, foe) then return nil end
  local adapter, weather = self.adapter(), self.engine.Rules.weather
  return self.matchup:of(self.engine.Moves.get(move), self:look(foe),
    adapter and weather.effective(state, adapter) or weather.kind(state.weather))
end

local function foesOf(self, state)
  local foes = {}
  for _, id in ipairs({ LEFT, RIGHT }) do
    if self.engine.State.isPresent(state, id) then foes[#foes + 1] = id end
  end
  return foes
end

function MoveMarks:pointed()
  local at = self.engine.BattleUi.targetCursor()
  return (at == LEFT or at == RIGHT) and at or nil
end

-- What stands in a foe's place when its mark is nil.
function MoveMarks:blank(state, id)
  return self:canSee(state, id, self.engine.State.battler(state, id)) and "same" or "unknown"
end

-- The marks of one move, from the left foe's to the right one's.  Two foes:
-- both or none, "same" standing for normal damage and "unknown" for a foe
-- not known yet.
function MoveMarks:of(state, mon, slot)
  local foes = state.double and foesOf(self, state) or { RIGHT }
  if #foes < 2 then return { foes[1] and self:against(state, mon, slot, foes[1]) } end
  local left, right = self:against(state, mon, slot, LEFT), self:against(state, mon, slot, RIGHT)
  if not left and not right then return {} end
  return { left or self:blank(state, LEFT), right or self:blank(state, RIGHT) }
end

-- The only one there is room for in the game's own window: with two foes,
-- the chosen move's for the one pointed at.
function MoveMarks:single(state, mon, slot)
  if not state.double or #foesOf(self, state) < 2 then return self:of(state, mon, slot)[1] end
  local at = slot == self.engine.BattleUi._moveIndex and self:pointed()
  return at and self:against(state, mon, slot, at) or nil
end

local function userOf(self, state)
  local battler = state.double and self.engine.BattleUi.activeBattlerObject() or state.player
  return battler and battler.mon or {}
end

-- On BATTLE HUD's button of that move, whose right end is `right`.
function MoveMarks:drawOn(state, slot, right, y)
  local marks = self:of(state, userOf(self, state), slot)
  if #marks == 2 then return MarkArt.pair(marks[1], marks[2], right + 3, y - 4) end
  if marks[1] then MarkArt.badge(marks[1], right - 7, y - 2) end
end

-- The foe pointed at and its mark, for the card; nil without one.
function MoveMarks:target(state)
  local id = state.double and self:pointed()
  local mark = id and self:against(state, userOf(self, state), self.engine.BattleUi._moveIndex, id)
  if not mark then return nil end
  return { name = self.engine.State.displayName(self.engine.State.battler(state, id)), mark = mark }
end

-- In the game's own window: there is room for one after each name.
function MoveMarks:drawPlain(state)
  local columns = PLAIN[self.engine.Chrome.layout()] or PLAIN.emerald
  local mon = userOf(self, state)
  for slot = 1, 4 do
    local mark = self:single(state, mon, slot)
    if mark then
      MarkArt.plain(mark, columns[(slot - 1) % 2 + 1], 128 + 16 * math.floor((slot - 1) / 2))
    end
  end
end

return MoveMarks
