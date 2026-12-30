-- Driver: IDLE ANIMS on the real game (tools/driver.sh):
--
--   VERSION=emerald|ruby|sapphire|firered|leafgreen tools/driver.sh adv_battle/tests/drivers/idle.lua
--
-- Each Pokemon moves again while the menu waits, in a single and in a double
-- battle; asleep it does not; a move chosen halfway starts with everyone in
-- its place; OFF none.  Without Emerald's animations nothing moves and the
-- option is not there.  IDLE_FILM=<folder> keeps every frame of ten seconds
-- (with DRIVER_SPEED=1).
local Kit = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_battle/tests/drivers/kit.lua")
local U, M = Kit.U, Kit.M
local SPLASH = 150
local TEAM = { { 157, 42, { SPLASH, 98 } }, { 181, 40, { SPLASH, 85 } } }
local idle, now
local HAS = Kit.version == "emerald"

-- The clock is ours: a frame of the game is a sixtieth of a second.
local function setUp()
  idle, now = Kit.mod.idleAnims, 0
  Kit.check(idle ~= nil, "IDLE ANIMS is in")
  idle.clock = function() return now end
end

local function rest(id)
  local p = M.Anim.present(id)
  return p.ox == 0 and p.oy == 0 and p.sx == 1 and p.sy == 1 and p.rotation == 0
    and (p.monFrame or 0) == 0 and (p.blendCoeff or 0) == 0
end

-- Waits on the menu; answers which ones left their place, and how many times
-- one began.
local function watch(seconds, each)
  local moved, starts, own = {}, 0, idle.start
  idle.start = function(...) starts = starts + 1 return own(...) end
  for frame = 1, seconds * 60 do
    now = now + 1 / 60
    U.wait(1)
    for id = 0, 3 do if M.Anim.present(id) and not rest(id) then moved[id] = true end end
    if each then each(frame) end
  end
  idle.start = own
  local ids = {}
  for id = 0, 3 do if moved[id] then ids[#ids + 1] = id end end
  return table.concat(ids, " "), starts
end

local function film(name, seconds)
  local folder = os.getenv("IDLE_FILM")
  if not folder then return end
  watch(seconds, function(frame)
    if frame % 2 == 0 then U.shot(Kit.game, ("%s/%s-%04d.png"):format(folder, name, frame)) end
  end)
end

local function single()
  setUp()
  Kit.team(TEAM)
  if not Kit.wild(25, 36) then return end
  Kit.equal(watch(13), HAS and "0 1" or "", "both move while the menu waits")
  film("single", 10)
  Kit.mod.setOption("idle", "off")
  watch(1)
  Kit.equal(watch(13), "", "OFF: none")
  Kit.mod.setOption("idle", "on")
  M.Battle.getState().enemy.mon.status = "SLP"
  watch(1)
  Kit.equal(watch(13), HAS and "0" or "", "the foe asleep stays still")
  M.Battle.getState().enemy.mon.status = nil
end

-- A move chosen in the middle of the foe's.
local function halfway()
  if HAS then
    Kit.check(Kit.waitFor(function() now = now + 1 / 60 return not rest(1) end, 1200), "the foe is moving")
  end
  Kit.press("a", function() return Kit.mode() == "moves" end, 30)
  Kit.press("a", function() return Kit.mode() == "none" end, 30)
  Kit.check(rest(0) and rest(1) and next(idle.playing) == nil, "the turn begins with both in their place")
  Kit.check(Kit.press("b", function() return Kit.mode() == "menu" end), "and the battle goes on")
  Kit.stop()
end

local function double()
  Kit.team(TEAM)
  if not Kit.trainer(true) then return end
  Kit.equal(watch(13), HAS and "0 1 2 3" or "", "the four of a double battle")
  film("double", 10)
  Kit.stop()
end

local function row()
  local rows = require("src.mods.Runtime").call("ui.options.rows", function(_, list) return list end, Kit.game, {})
  local there = false
  for _, one in ipairs(rows) do there = there or one.id == "adv_battle.idle" end
  Kit.equal(there, HAS, "IDLE ANIMS in OPTIONS")
end

return Kit.run({ single, halfway, double, row })
