-- CATCH CHANCE's sum (adv_battle/src/CatchChance.lua) against the engine's
-- own throws: run from the repository's root with
-- luajit adv_battle/tests/catch_chance_test.lua.
local ENGINE = os.getenv("ENGINE") or ".upstream"
package.path = "./?.lua;" .. ENGINE .. "/?.lua;" .. ENGINE .. "/?/init.lua;" .. package.path
local CatchChance = require("adv_battle.src.CatchChance")
local Catching = require("src.core.game3.battle.catching")
local t = require("shared.tests.kit").new()

t.check(CatchChance.percent(255) == 100, "sure odds: 100")
t.check(CatchChance.percent(254) == 99, "almost sure: 99, never 100")
t.check(CatchChance.percent(1) == 1, "the worst odds: 1, never 0")
local last = 0
for odds = 1, 255 do
  local chance = CatchChance.percent(odds)
  t.check(chance >= last and chance % 1 == 0, "it only goes up, in whole numbers: odds " .. odds)
  last = chance
end

-- Every kind of throw a battle has, thrown 20000 times with the engine's dice.
local seed = 12345
local function rng(lo, hi)
  seed = (seed * 1103515245 + 12345) % 2147483648
  return lo + math.floor(seed / 2147483648 * (hi - lo + 1))
end
local function foe(hp, status) return { species = 1, status = status, mon = { hp = hp, maxHp = 100, level = 30 } } end
local THROWS = 20000
local function thrown(ball, target, state)
  local caught = 0
  for _ = 1, THROWS do
    if Catching.tryCatch(ball, target, state, {}, rng) then caught = caught + 1 end
  end
  return caught / THROWS * 100
end
for _, case in ipairs({
  { "a Poke Ball at full HP", 4, foe(100) },
  { "a Great Ball at half HP", 3, foe(50) },
  { "an Ultra Ball on a sleeping one", 2, foe(20, "SLP") },
  { "a Poke Ball on a paralyzed one", 4, foe(10, "PAR") },
  { "a Timer Ball on turn 20", 10, foe(60), 20 },
  { "a Nest Ball", 8, foe(60) },
  { "a Master Ball", 1, foe(100) },
}) do
  local state = { enemy = case[3], turn = case[4] or 1 }
  local said, was = CatchChance.of(Catching, case[2], state, {}), thrown(case[2], case[3], state)
  t.check(said and math.abs(said - was) < 1.6, ("%s: said %s, caught %.1f"):format(case[1], tostring(said), was))
end
t.check(CatchChance.of(Catching, 4, nil, {}) == nil, "no battle: no chance to tell")
t.finish()
