-- SELECT on the battle's menu (adv_battle/src/BallKey.lua): run from the
-- repository's root with luajit adv_battle/tests/ball_key_test.lua.
package.path = "./?.lua;" .. package.path
local BallKey = require("adv_battle.src.BallKey")
local t = require("shared.tests.kit").new()

-- Plays frames: S pressed, s held, . nothing, l/r a side while held.
-- Answers what happened, and in how many frames SELECT had the pad.
local function play(frames, canPick, key)
  key = key or BallKey.new()
  local what, taken = {}, 0
  for c in frames:gmatch(".") do
    local pressed = { S = "select", l = "left", r = "right" }
    local input = {
      isDown = function(_, button) return button == "select" and c ~= "." end,
      wasPressed = function(_, button) return pressed[c] == button end,
    }
    local mine, action, dir = key:update(input, canPick)
    if mine then taken = taken + 1 end
    if action then what[#what + 1] = action .. (dir or "") end
  end
  return table.concat(what, ","), taken, key
end

t.check(play("Sss.", true) == "throw", "a tap throws")
t.check(play("S.", true) == "throw", "a tap of one frame too")
t.check(play("Ssrs.", true) == "move1", "SELECT and RIGHT changes it and does not throw")
t.check(play("Slrr.", true) == "move-1,move1,move1", "as many times as pressed")
local long = "S" .. ("s"):rep(BallKey.HOLD + 2)
local what, taken, key = play(long, true)
t.check(what == "" and key.picking and taken == #long, "held: the picker opens")
t.check(play(".", true, key) == "" and not key.picking, "and letting go does not throw")
t.check(play(long .. ".", false) == "throw", "one ball only: held or not, it throws")
t.check(play("Srs.", false) == "throw", "and the sides do nothing")
t.check(play("sss.", true) == "", "SELECT held from before the menu does nothing")
local _, idle = play("....", true)
t.check(idle == 0, "without SELECT the pad is the game's")
t.finish()
