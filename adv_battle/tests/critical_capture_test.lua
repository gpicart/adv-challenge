-- CRITICAL CATCH's roll and the chance that counts it, against the engine's
-- own throws: run from the repository's root with
-- luajit adv_battle/tests/critical_capture_test.lua.
local ENGINE = os.getenv("ENGINE") or ".upstream"
package.path = "./?.lua;" .. ENGINE .. "/?.lua;" .. ENGINE .. "/?/init.lua;" .. package.path
local CriticalCapture = require("adv_battle.src.CriticalCapture")
local CriticalShow = require("adv_battle.src.CriticalShow")
local CriticalSparks = require("adv_battle.src.CriticalSparks")
local CatchChance = require("adv_battle.src.CatchChance")
local Catching = require("src.core.game3.battle.catching")
local t = require("shared.tests.kit").new()
local MASTER, ULTRA, POKE, SURE = 1, 2, 4, 60

for _, case in ipairs({ { 0, 0 }, { 17, 0 }, { 18, 0.5 }, { 88, 0.5 }, { 89, 1 }, { 178, 1.5 }, { 268, 2 },
  { 357, 2.5 }, { 386, 2.5 } }) do
  t.check(CriticalCapture.factor(case[1]) == case[2], case[1] .. " caught: x" .. case[2])
end
t.check(CriticalCapture.under(78, 89) == 13, "odds 78 with 89 caught: 13 of 256")
t.check(CriticalCapture.under(255, 386) == 106, "the best there is: 106 of 256")

local on, caught = true, 386
local critical = CriticalCapture.new({ Catching = Catching, isOn = function() return on end,
  caught = function() return caught end })
Catching.modBalls[SURE] = { autoCatch = true }

local seed = 2024
local function rng(lo, hi)
  seed = (seed * 1103515245 + 12345) % 2147483648
  return lo + math.floor(seed / 2147483648 * (hi - lo + 1))
end
local THROWS = 20000
-- Thrown as the engine does it: catch.rate, and its own roll behind.
local function throws(ball, target, state)
  local odds, all, criticals = Catching.catchOdds(ball, target, state, {}), 0, 0
  for _ = 1, THROWS do
    local came = critical:answer(function() return Catching.tryCatch(ball, target, state, {}, rng) end,
      nil, nil, nil, { ballId = ball, rate = odds, rng = rng })
    local wasCritical = critical:take()
    if wasCritical then criticals = criticals + 1 end
    if came then all = all + 1 end
    if wasCritical and not came then t.check(false, "a critical capture always catches") end
  end
  return all / THROWS * 100, criticals / THROWS * 100
end
local target = { species = 1, mon = { hp = 20, maxHp = 100, level = 30 } }
local state = { enemy = target, turn = 1 }
local function said(ball)
  return CatchChance.of(Catching, ball, state, {}, function(...) return critical:threshold(...) end)
end
for _, count in ipairs({ 0, 18, 89, 178, 268, 357 }) do
  caught = count
  local all, criticals = throws(ULTRA, target, state)
  local odds = Catching.catchOdds(ULTRA, target, state, {})
  t.check(math.abs(said(ULTRA) - all) < 1.6, ("%d caught: said %d, caught %.1f"):format(count, said(ULTRA), all))
  t.check(math.abs(CriticalCapture.under(odds, count) / 256 * 100 - criticals) < 1, count .. ": criticals")
end

local best = said(POKE)
on = false
local _, off = throws(POKE, target, state)
t.check(off == 0 and said(POKE) == CatchChance.of(Catching, POKE, state, {}) and said(POKE) < best,
  "off: none, and the chance of before")
on = true
for _, ball in ipairs({ MASTER, SURE }) do
  critical:force()
  local _, criticals = throws(ball, target, state)
  t.check(criticals == 0 and critical:threshold(ball, 255) == 0, "never with a ball that cannot fail: " .. ball)
end
local came, shakes = critical:answer(nil, nil, nil, nil, { ballId = POKE, rate = 1, rng = rng })
t.check(came == true and shakes == 4 and critical:take() and not critical:take(), "forced: once, and told once")

local lines = {}
local push = CriticalShow.withLine(function(text) lines[#lines + 1] = text end)
for _, text in ipairs({ "used", "Gotcha!", "dex" }) do push(text) end
t.check(table.concat(lines, "|") == "used|" .. CriticalShow.LINE .. "|Gotcha!|dex", table.concat(lines, "|"))

local sparks = CriticalSparks.new()
t.check(sparks:isOver(), "nothing to draw at first")
for x = 1, 40 do sparks:follow(x, x) sparks:tick() end
t.check(#sparks.trail <= 15, "the trail keeps its length: " .. #sparks.trail)
sparks:burst(20, 20, 8, { speed = 1 })
sparks:startFlash()
sparks:darken(10)
for _ = 1, 40 do sparks:tick() end
t.check(sparks.dark == 10 and not sparks:isOver(), "dark until told")
sparks:darken(0)
for _ = 1, 40 do sparks:tick() end
t.check(sparks:isOver(), "and then all of it goes")
t.finish()
