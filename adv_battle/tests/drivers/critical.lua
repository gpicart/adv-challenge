-- Driver: critical captures on the real game (tools/driver.sh), with pictures
-- of each step at the game's own speed:
--
--   DRIVER_SPEED=1 VERSION=emerald|ruby|sapphire|firered|leafgreen \
--     tools/driver.sh adv_battle/tests/drivers/critical.lua
--
-- A critical throw wiggles three times in the air, shakes once, says its line
-- and catches; a Master Ball and a throw with the option off do as the game
-- does; the Safari Zone has them; the chance counts them.
local Kit = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_battle/tests/drivers/kit.lua")
local M = Kit.M
local MASTER, ULTRA = 1, 2
local LINE = "A critical capture!"
local FOE, FOE_LEVEL = "RALTS", 24
-- Frames after the ball leaves, and the picture taken there.
local STEPS = { { 26, "trail" }, { 94, "wiggle" }, { 126, "third" }, { 148, "flash" }, { 220, "fall" } }

local function species(name) return require("src.core.game3.pokemon").speciesFromName(name) end

-- What a throw did: how often the ball's sound played, and what was said.
local heard
local function listen()
  local Audio, SeIds = require("src.core.game3.audio"), require("src.core.game3.se_ids")
  local playSe, pushTimed = Audio.playSe, M.BattleUi.pushTimed
  Audio.playSe = function(id, ...)
    if id == SeIds.SE_BALL then heard.shakes = heard.shakes + 1 end
    return playSe(id, ...)
  end
  M.BattleUi.pushTimed = function(text, ...)
    if text == LINE then heard.line = true end
    return pushTimed(text, ...)
  end
end

local function options()
  Kit.equal(Kit.mod.option("critical"), "on", "critical of a new game")
  listen()
end

local function battle(balls, opts)
  Kit.team({ { species("SWAMPERT"), 42, {} } })
  Kit.balls(balls)
  return Kit.wild(species(FOE), FOE_LEVEL, opts)
end

local function pictures(name)
  local CatchSeq = require("src.core.game3.battle.catch_seq")
  Kit.waitFor(function() return CatchSeq._ball ~= nil end, 300)
  local now = 0
  for _, step in ipairs(STEPS) do
    Kit.U.wait(step[1] - now - 5)
    Kit.shot(name .. "-" .. step[2])
    now = step[1]
  end
end

local function throw(ball, name)
  heard = { shakes = 0 }
  if ball then
    M.BattleUi._pendingCommand, M.BattleUi._mode = { kind = "bag", user = "player", itemId = ball }, "none"
  else
    Kit.tap("select", 4)
  end
  if name then pictures(name) end
  Kit.throwEnds()
  return heard
end

local function critical()
  if not battle({ [ULTRA] = 5 }) then return end
  Kit.mod.critical:force()
  local was = throw(ULTRA, "critical")
  Kit.equal(was.shakes, 4, "three wiggles in the air and one shake")
  Kit.check(was.line, "it says so")
  Kit.check(not M.Battle.isActive(), "and it is caught")
end

local function plain(what, ball)
  if not battle({ [ball] = 5 }) then return end
  if ball == ULTRA then
    local foe = M.Battle.getState().enemy
    foe.mon.hp, foe.status, foe.mon.status = 1, "SLP", "SLP"
  end
  Kit.mod.critical:force()
  local was = throw(ball)
  Kit.check(was.shakes == 3 and not was.line, what .. ": the game's three shakes and no line: " .. was.shakes)
  Kit.check(not M.Battle.isActive(), what .. ": caught")
end

local function master()
  plain("a Master Ball", MASTER)
  Kit.mod.critical.forced = nil
end

local function off()
  Kit.mod.setOption("critical", "off")
  plain("CRITICAL CATCH off", ULTRA)
  Kit.mod.critical.forced = nil
  Kit.mod.setOption("critical", "on")
end

local function safari()
  if not battle({}, { safari = true }) then return end
  Kit.mod.critical:force()
  local was = throw(nil, "safari")
  Kit.check(was.shakes == 4 and was.line and not M.Battle.isActive(), "in the Safari Zone too: " .. was.shakes)
end

local function chance()
  local dex = Kit.session().dex
  if not battle({ [ULTRA] = 5 }) then return end
  M.Battle.getState().enemy.mon.hp = M.Battle.getState().enemy.mon.maxHp
  local Dex = require("src.core.game3.dex")
  local before, had = Kit.mod.critical.caught(), Kit.mod.critical:threshold(ULTRA, 100)
  Kit.check(before < 18 and had == 0, "none with " .. before .. " caught")
  for id = 1, 151 do Dex.setCaught(dex, id) end
  Kit.check(Kit.mod.critical.caught() >= 151, "caught now: " .. Kit.mod.critical.caught())
  Kit.equal(Kit.mod.critical:threshold(ULTRA, 100), 16, "a byte under, at odds 100")
  Kit.shot("chance")
  Kit.stop()
end

return Kit.run({ options, critical, master, off, safari, chance })
