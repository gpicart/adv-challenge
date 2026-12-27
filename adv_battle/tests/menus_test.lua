-- BATTLE HUD's menus, the part with no drawing (adv_battle/src/MoveMenu.lua,
-- ActionMenu.lua, Menus.lua): run from the repository's root with
-- luajit adv_battle/tests/menus_test.lua.
package.path = "./?.lua;" .. package.path
local MoveMenu = require("adv_battle.src.MoveMenu")
local ActionMenu = require("adv_battle.src.ActionMenu")
local Menus = require("adv_battle.src.Menus")
local t = require("shared.tests.kit").new()

local moves = MoveMenu.new({
  BattleUi = { moveTypeOf = function(mon, slot, move) return mon.moveTypes and mon.moveTypes[slot] or move.type end },
  Moves = { get = function() return { pp = 15, type = 10 } end, displayName = function(id) return "MOVE " .. id end },
  Types = { name = function(id) return "\252\17\18TYPE" .. id end },
})
local rows = moves:rows({ moves = { 53, 9, 0 }, pp = { 12, 0 }, maxPp = { 24 }, moveTypes = { [2] = 13 } })
t.check(rows[1].name == "MOVE 53" and rows[1].pp == 12 and rows[1].max == 24, "name and PP")
t.check(rows[1].type == "TYPE10", "the type's letters alone, without adv_split's spaces")
t.check(rows[2].type == "TYPE13" and rows[2].max == 15, "the type another mod gives it; its PP when none is kept")
t.check(rows[3] == false and rows[4] == false, "empty places")

local hoenn = true
local actions = ActionMenu.new({ Chrome = { isHoenn = function() return hoenn end } })
t.check(actions:rows({})[1][1] == "FIGHT", "a battle's four")
t.check(actions:rows({ safari = true })[2][1] == "POKéBLOCK", "Hoenn's Safari Zone")
hoenn = false
t.check(actions:rows({ safari = true })[2][1] == "BAIT", "Kanto's")

-- The engine's draw runs with no mode, and gets it back, also when it fails.
local on, seen, drawn, broken = true, nil, 0, false
local Ui = { _st = {}, _mode = "moves" }
Ui.drawMenuFrames = function() end
Ui.draw = function()
  seen = Ui._mode
  Ui.drawMenuFrames()
  if broken then error("broken", 0) end
end
local plain = 0
local marks = { drawPlain = function() plain = plain + 1 end }
local menu = { draw = function() drawn = drawn + 1 end }
Menus.new({ BattleUi = Ui, Chrome = { drawPanel = function() end }, actions = menu, moves = menu, marks = marks,
  isPicking = function() return false end, isOn = function() return on end }):install()
Ui.draw()
t.check(seen == "none" and Ui._mode == "moves" and drawn == 1 and plain == 0, "ours in its place")
broken = true
local ok, why = pcall(Ui.draw)
t.check(not ok and why == "broken" and Ui._mode == "moves", "an error goes up, and the mode is back")
broken, on = false, false
Ui.draw()
t.check(seen == "moves" and drawn == 2 and plain == 1, "OFF: the engine's own, with the marks of the moves")
Ui._mode = "menu"
Ui.draw()
t.check(plain == 1, "and none on the menu with FIGHT")
on, Ui._mode = true, "none"
Ui.draw()
t.check(drawn == 2, "a message: no menu")
t.finish()
