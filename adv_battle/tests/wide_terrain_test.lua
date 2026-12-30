-- The background while a move shakes it (adv_battle/src/WideTerrain.lua):
-- which screens are drawn and where.  Run from the repository's root with
-- luajit adv_battle/tests/wide_terrain_test.lua.
package.path = "./?.lua;" .. package.path
local WideTerrain = require("adv_battle.src.WideTerrain")
local t = require("shared.tests.kit").new()

local drawn
love = { graphics = {
  setColor = function() end,
  draw = function(image, x, y) drawn[#drawn + 1] = ("%s@%d,%d"):format(image, x, y) end,
} }

-- What a background moved to `scroll` draws; "game" is the engine's own.
local function draw(scroll, enemyOx, terrain)
  drawn = {}
  local BattleBg = { sheetKey = function() return "grass" end }
  function BattleBg.draw() drawn[#drawn + 1] = "game"; return true end
  WideTerrain.new({
    Anim = { vm = function() return { active = true, bg3 = scroll } end }, BattleBg = BattleBg,
    Chrome = { terrain = function() return terrain or { image = "first", postDexImage = "second" } end },
  }):install()
  t.check(BattleBg.draw(nil, enemyOx or 0, 0, 0) == true, "it says it drew")
  return table.concat(drawn, " ")
end

t.check(draw({ x = 0, y = 0 }) == "game", "at rest: the game's own")
t.check(draw(false) == "game", "no scroll: the game's own")
t.check(draw({ x = 13, y = 0 }) == "first@0,0", "a little to the right the first screen is enough")
t.check(draw({ x = 20, y = 0 }) == "first@0,0 second@256,0", "further, the second one follows")
t.check(draw({ x = -13, y = 0 }) == "second@-256,0 first@0,0", "to the left, the second one is there")
t.check(draw({ x = 499, y = 0 }) == "second@256,0 first@512,0", "499 is -13: it goes round")
t.check(draw({ x = 0, y = -5 }) == "first@0,-256 first@0,0", "upwards it goes round too")
t.check(draw({ x = 13, y = 0 }, 40) == "game", "sliding in at the start: the game's own")
t.check(draw({ x = 13, y = 0 }, 0, { image = "first" }) == "game", "without the second screen: the game's own")
t.finish()
