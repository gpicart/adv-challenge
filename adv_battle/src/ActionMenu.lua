-- FIGHT, BAG, POKéMON and RUN, or the Safari Zone's four, with the question
-- beside them.
local Paint = require((...):gsub("[^%.]+$", "Paint"))
local Panel = require((...):gsub("[^%.]+$", "Panel"))
local ActionMenu = {}
ActionMenu.__index = ActionMenu

local RED, AMBER, GREEN, BLUE, BROWN = "d04840", "d08c20", "40a058", "4478c8", "8c7050"
local BATTLE = { { "FIGHT", RED }, { "BAG", AMBER }, { "POKéMON", GREEN }, { "RUN", BLUE } }
local HOENN = { { "BALL", RED }, { "POKéBLOCK", AMBER }, { "GO NEAR", BROWN }, { "RUN", BLUE } }
local KANTO = { { "BALL", RED }, { "BAIT", AMBER }, { "ROCK", BROWN }, { "RUN", BLUE } }

local W, H = 54, 17
local ROOM = 50   -- a label wider than this goes in small letters

-- `engine`: BattleUi, BattleText, Chrome, Profile (the battle's).
-- `hasChip()`: whether the ball's chip takes the panel's lower left.
function ActionMenu.new(engine, hasChip)
  return setmetatable({ engine = engine, hasChip = hasChip }, ActionMenu)
end

function ActionMenu:rows(state)
  if not state.safari then return BATTLE end
  return self.engine.Chrome.isHoenn() and HOENN or KANTO
end

-- The engine's own question for each kind of battle.
function ActionMenu:question(state)
  local Text = self.engine.BattleText
  if state.safari then
    return Text.get(self.engine.Profile.of(state).strings.safariPrompt, { playerName = state.playerName })
  elseif state.oldManTutorial then
    return Text.get("gText_WhatWillOldManDo")
  elseif state.kinds and state.kinds.tutorial == "wally" then
    return Text.get("gText_WhatWillWallyDo")
  end
  local active = state.double and self.engine.BattleUi.activeBattlerObject() or state.player
  return Text.get("gText_WhatWillPkmnDo", { active = active, trainer = not state.wild })
end

local function button(row, i, on)
  local x, y = 122 + 58 * ((i - 1) % 2), 118 + 20 * math.floor((i - 1) / 2)
  local small = Paint.width(row[1]) > ROOM
  Panel.button(x, y, W, H, row[2], on)
  Paint.centered(row[1], x + W / 2, y + 1, Panel.letters(on), { small = small, shadow = Paint.shade(row[2], 0.4) })
end

function ActionMenu:draw(state, picking)
  local rows, at = self:rows(state), self.engine.BattleUi._menuIndex
  if not picking then
    local small = self.hasChip()
    Panel.lines(tostring(self:question(state) or ""), 8, small and 114 or 120, small and 11 or 16, "white",
      { small = small, shadow = "shadow" })
  end
  for i, row in ipairs(rows) do if i ~= at then button(row, i, false) end end
  if rows[at] then button(rows[at], at, true) end
end

return ActionMenu
