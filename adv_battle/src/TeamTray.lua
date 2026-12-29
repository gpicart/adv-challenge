-- The foe's team as a row of small balls on a tab that comes out from behind
-- its box: red for one that can fight, yellow with a status, grey fainted.
local Paint = require((...):gsub("[^%.]+$", "Paint"))
local TeamTray = { RISE = 10 }

local STEP, GAP, TAB = 9, 7, 16
local BALL = { "..###..", ".#ttt#.", "#thttt#", "###w###", "#wwwws#", ".#wss#.", "..###.." }
-- "#" outline, t top, h its shine, w white, s shade.
local COLORS = {
  ok = { ["#"] = "edge", t = "e04838", h = "ffb0a0", w = "f8f8f8", s = "c0c4d0" },
  status = { ["#"] = "edge", t = "e8a820", h = "fff0a0", w = "f8f8f8", s = "c0c4d0" },
  faint = { ["#"] = "8c8c84", t = "b8b4a4", h = "b8b4a4", w = "d4ceb8", s = "c4beaa" },
}

local function ball(look, x, y)
  for r, row in ipairs(BALL) do
    for c = 1, #row do
      local color = COLORS[look][row:sub(c, c)]
      if color then Paint.rect(color, x + c - 1, y + r - 1, 1, 1) end
    end
  end
end

-- `team` as FoeTeam:of answers it; (x, y) is the box's corner, which is
-- drawn after it.
function TeamTray.draw(team, x, y)
  local half = team.half and team.half < #team and team.half or nil
  local left, top, w = x + 6, y - TeamTray.RISE, #team * STEP + 7 + (half and GAP or 0)
  Paint.round("black", left + 2, top + 2, w, TAB, 4, 0.3)
  Paint.round("edge", left, top, w, TAB, 4)
  Paint.round("paper", left + 1, top + 1, w - 2, TAB - 2, 3)
  if half then Paint.rect("rule", left + 6 + half * STEP, top + 2, 1, 7) end
  for i, look in ipairs(team) do
    ball(look, left + 4 + (i - 1) * STEP + (half and i > half and GAP or 0), top + 2)
  end
end

return TeamTray
