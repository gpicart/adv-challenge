-- Driver: BATTLE HUD on the real game (tools/driver.sh), for its
-- pictures:
--
--   VERSION=emerald|ruby|sapphire|firered|leafgreen tools/driver.sh adv_battle/tests/drivers/hud.lua
--
-- A wild battle, the longest names at LV 100 with every mark, new levels, a trainer's,
-- the Safari Zone and a double battle, whose START swaps bars and numbers.
-- Checks that every box is drawn without an error, and that OFF is the game's.
local Kit = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_battle/tests/drivers/kit.lua")
local M = Kit.M
local TEAM = { { 157, 42, { 53, 9, 98, 129 } }, { 181, 40, { 85, 113, 7, 86 } }, { 130, 41, { 57, 63, 37, 89 } } }

local function hurt(id, share, status)
  local state = M.Battle.getState()
  local battler = id == 0 and state.player or id == 1 and state.enemy or state.battlers[id]
  local present = M.Anim.present(id)
  battler.mon.hp = math.max(1, math.floor(battler.mon.maxHp * share))
  battler.status, battler.mon.status = status, status
  present.displayHp, present.displayStatus = battler.mon.hp, status
  return battler
end

local function wild()
  Kit.team(TEAM)
  Kit.balls({ [2] = 14, [3] = 5, [4] = 5 })
  require("src.core.game3.dex").registerCapture(Kit.session().dex, 181)
  if not Kit.wild(181, 36) then return end
  hurt(1, 0.38, "PAR")
  hurt(0, 0.7)
  M.Anim.present(0).displayExp = 0.62
  Kit.shot("wild")
  local boxes = M.Anim.stage().healthbox
  local entry = boxes and boxes.player
  if Kit.check(entry ~= nil, "the box is on the battle's stage") then
    entry.levelUpBlend = { coeff = 16 }
    Kit.shot("level-up")
    entry.levelUpBlend = nil
  end
  Kit.mod.setOption("hud", "off")
  Kit.shot("wild-off")
  Kit.mod.setOption("hud", "on")
  Kit.tap("down")
  Kit.shot("cursor")
  Kit.tap("up")
  local mon = M.Battle.getState().player.mon
  mon.pp[1], mon.pp[2], mon.moves[4], mon.pp[4] = 12, 3, 0, 0
  Kit.tap("a", 12)
  Kit.equal(Kit.mode(), "moves", "FIGHT opens the moves")
  Kit.shot("moves")
  Kit.tap("right")
  Kit.shot("moves-low")
  Kit.tap("select")
  Kit.tap("down")
  Kit.check(M.BattleUi._swap ~= nil, "SELECT in the moves still swaps two")
  Kit.shot("moves-swap")
  Kit.tap("b")
  Kit.tap("a", 6)
  Kit.waitFor(function() return M.BattleUi._showing end, 60)
  Kit.U.wait(110)
  Kit.shot("message")
  Kit.stop()
end

local function longest()
  Kit.team({ { 157, 100 } })
  local mine = Kit.session().party[1]
  mine.nickname, mine.isShiny, mine.gender = "WWWWWWWWWW", true, "F"
  if not Kit.wild(160, 100) then return end
  local foe = hurt(1, 0.1, "SLP")
  foe.mon.nickname, foe.mon.isShiny, foe.stages.attack, foe.stages.speed = "FERALIGATR", true, 2, -1
  local own = hurt(0, 1, "BRN")
  own.stages.attack, own.stages.speed = 1, -2
  Kit.shot("longest")
  Kit.stop()
end

-- Several levels from one battle: a card for each, with its two pages.
local function levels()
  Kit.team({ { 158, 8, { 55, 10 } } })
  if not Kit.wild(74, 24) then return end
  hurt(1, 0.01, "SLP")
  local Growth = require("src.ui.game3.stat_growth")
  Kit.tap("a", 12)
  Kit.tap("a", 6)
  if not Kit.check(Kit.press("a", Growth.isOpen), "a new level opens its card") then return Kit.stop() end
  Kit.shot("level-gain")
  Kit.mod.setOption("hud", "off")
  Kit.shot("level-off")
  Kit.mod.setOption("hud", "on")
  Kit.tap("a")
  Kit.equal(Growth._page, 2, "A shows the new stats")
  Kit.shot("level-new")
  Kit.tap("a")
  Kit.check(Kit.press("a", function() return Growth.isOpen() and Growth._page == 1 end), "the next level has its own")
  Kit.shot("level-next")
  Kit.stop()
end

local function trainer(double)
  Kit.team(TEAM)
  if not Kit.trainer(double) then return end
  hurt(1, 0.2, "FRZ")
  hurt(0, 0.45, "BRN").stages.attack = 2
  Kit.shot(double and "double" or "trainer")
  if not double then
    M.BattleUi.askYesNo(function() end)
    Kit.U.wait(20)
    Kit.shot("yes-no")
    Kit.press("b", function() return not M.BattleUi.choiceActive() end)
  end
  if double then
    Kit.tap("start", 6)
    Kit.shot("double-numbers")
    Kit.tap("a", 12)
    Kit.shot("double-moves")
    Kit.tap("a", 12)
    Kit.shot("double-target")
  end
  Kit.stop()
end

local function safari()
  if not Kit.wild(128, 27, { safari = true }) then return end
  Kit.shot("safari-hud")
  Kit.stop()
end

return Kit.run({ wild, longest, levels, function() trainer(false) end, safari, function() trainer(true) end })
