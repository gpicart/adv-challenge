-- BATTLE HUD's card of a new level, the part with no drawing
-- (adv_battle/src/LevelCard.lua): run from the repository's root with
-- luajit adv_battle/tests/level_card_test.lua.
package.path = "./?.lua;" .. package.path
local LevelCard = require("adv_battle.src.LevelCard")
local t = require("shared.tests.kit").new()

local rows = LevelCard.rows({ maxHp = 20, atk = 11, spe = 9 }, { maxHp = 22, atk = 11, spe = 8 })
t.check(#rows == 6 and rows[1].stat == "maxHp" and rows[6].stat == "spe", "the six, HP first")
t.check(rows[1].before == 20 and rows[1].now == 22 and rows[1].gain == 2, "what it had, has and gained")
t.check(rows[2].gain == 0 and rows[6].gain == -1, "none, and one less")

local on, drawn = true, nil
local new = {}
local window = { _mon = { level = 9 }, _newStats = new, isOpen = function() return true end,
  draw = function() drawn = "engine" end }
local seq = { _i = 1, _steps = { { data = { newStats = new, level = 7 } } } }
local ui = {}
local card = LevelCard.new({ StatGrowth = window, ExpSeq = seq,
  Profile = { forSession = function() return { ui = ui } end },
  RomText = { plain = function(key) return key end, at = function(name, i) return name .. i end } },
  function() return on end)
t.check(card:level() == 7, "the step's level, not the last one the Pokemon got to")
seq._steps = nil
t.check(card:level() == 9, "the Pokemon's, without a step")
t.check(card:names().atk == "sLevelUpWindowStatNames1", "FireRed's names")
ui.party = { text = { levelUpStats = { "HP", "ATTACK", "DEFENSE", "SP. ATK", "SP. DEF", "SPEED" } } }
t.check(card:names().spe == "SPEED", "and the other games'")

card.draw = function() drawn = "ours" end
card:install()
window.draw()
t.check(drawn == "ours", "ours in its place")
on = false
window.draw()
t.check(drawn == "engine", "OFF: the engine's own")
t.finish()
