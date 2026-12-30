-- Driver: the last ball and its chance on the real game (tools/driver.sh):
--
--   VERSION=emerald|ruby|sapphire|firered|leafgreen tools/driver.sh adv_battle/tests/drivers/ball.lua
--
-- A ball thrown as the bag does it is the last one, in the next battle too;
-- the chance follows the foe's HP and status.  Then SELECT with the pad: a
-- tap throws, held with RIGHT it changes the ball, and nothing happens in a
-- trainer's battle, with LAST BALL off or with the boxes full.  In the Safari
-- Zone it throws a Safari Ball.  Leaves pictures of the chip and the picker.
local Kit = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_battle/tests/drivers/kit.lua")
local M = Kit.M
local GREAT, POKE, ULTRA = 3, 4, 2
local CATERPIE = 10

local function rows() return M.Bag.listPocket(Kit.session().bag, "POKE_BALLS") end
local function last()
  local row = Kit.mod.lastBall:current(rows())
  return row and row.id
end

local function options()
  for _, key in ipairs({ "hud", "lastBall", "catchChance" }) do
    Kit.equal(Kit.mod.option(key), "on", key .. " of a new game")
  end
end

local function throw()
  Kit.team({ { 157, 42, { 53, 9, 98, 129 } } })
  Kit.balls({ [ULTRA] = 5, [GREAT] = 5, [POKE] = 5 })
  local first = last()
  Kit.equal(first, rows()[1].id, "none thrown: the bag's first")
  Kit.equal(Kit.mod.catchChance(POKE), nil, "no battle, no chance")
  if not Kit.wild(require("src.core.game3.pokemon").speciesFromName("BELDUM"), 20) then return end
  local full = Kit.mod.catchChance(POKE)
  Kit.equal(full, 1, "Beldum at full HP, never 0")
  local foe = M.Battle.getState().enemy
  foe.mon.hp, foe.status, foe.mon.status = 1, "SLP", "SLP"
  local asleep = Kit.mod.catchChance(POKE)
  Kit.check(asleep and asleep > full, "asleep with 1 HP: " .. tostring(asleep))
  Kit.check(Kit.mod.catchChance(ULTRA) > asleep, "an Ultra Ball: " .. tostring(Kit.mod.catchChance(ULTRA)))
  M.BattleUi._pendingCommand = { kind = "bag", user = "player", itemId = POKE }
  M.BattleUi._mode = "none"
  Kit.check(Kit.throwEnds(), "the Poke Ball's throw is over")
  Kit.equal(M.Bag.get(Kit.session().bag, POKE), 4, "Poke Balls left")
  Kit.equal(last(), POKE, "the last ball")
  if M.Battle.isActive() then Kit.stop() end
end

local function sure()
  Kit.balls({ [1] = 1, [POKE] = 1 })
  if not Kit.wild(CATERPIE, 3) then return end
  Kit.equal(Kit.mod.catchChance(1), 100, "a Master Ball")
  Kit.equal(last(), POKE, "still the last ball in the next battle")
  Kit.mod.lastBall:pick(1)
  Kit.tap("select", 4)
  Kit.throwEnds()
  Kit.check(not M.Battle.isActive(), "the Master Ball catches it")
  Kit.balls({ [1] = 1, [POKE] = 1 })
  if not Kit.wild(CATERPIE, 3) then return end
  Kit.equal(last(), 1, "and is the last ball in the next battle")
  Kit.shot("master")
  Kit.stop()
  Kit.mod.lastBall:thrown(POKE)
end

local function count(ball) return M.Bag.get(Kit.session().bag, ball) end

-- A wild Beldum, hard to catch, so that a throw leaves the battle going.
local function beldum(counts)
  Kit.team({ { 157, 42, { 53, 9, 98, 129 } } })
  Kit.balls(counts)
  return Kit.wild(require("src.core.game3.pokemon").speciesFromName("BELDUM"), 20)
end

local function selectThrows()
  if not beldum({ [ULTRA] = 5, [GREAT] = 5, [POKE] = 5 }) then return end
  Kit.mod.lastBall:pick(GREAT)
  Kit.shot("chip-hud")
  Kit.mod.setOption("hud", "off")
  Kit.shot("chip")
  Kit.tap("select", 4)
  Kit.check(Kit.mode() ~= "menu", "a tap of SELECT throws")
  Kit.throwEnds()
  Kit.equal(count(GREAT), 4, "Great Balls left")
  if not M.Battle.isActive() then return end
  Kit.mod.setOption("lastBall", "off")
  Kit.tap("select", 10)
  Kit.equal(Kit.mode(), "menu", "LAST BALL off: SELECT does nothing")
  Kit.shot("chance-only")
  Kit.mod.setOption("catchChance", "off")
  Kit.shot("both-off")
  Kit.mod.setOption("lastBall", "on")
  Kit.shot("no-chance")
  Kit.mod.setOption("catchChance", "on")
  Kit.mod.setOption("hud", "on")
  Kit.stop()
end

-- SELECT held for that many real seconds, whatever the game's speed.
local function holdFor(seconds, whileHeld)
  local input, clock = Kit.game.input, love.timer.getTime
  local isDown = input.isDown
  input.isDown = function(self, button) return button == "select" or isDown(self, button) end
  Kit.U.tap(Kit.game, "select")
  local start = clock()
  while clock() - start < seconds do Kit.U.wait(1) end
  if whileHeld then whileHeld() end
  input.isDown = isDown
  Kit.U.wait(4)
end

-- The driver runs the game at 10X unless told otherwise.
local function holdIsRealTime()
  if not beldum({ [ULTRA] = 5, [GREAT] = 5, [POKE] = 5 }) then return end
  local key = Kit.mod.ballTurn.key
  holdFor(0.7, function() Kit.check(key.picking, "SELECT held 0.7 s opens the picker") end)
  Kit.equal(Kit.mode(), "menu", "and letting go does not throw")
  holdFor(0.25, function() Kit.check(not key.picking, "held 0.25 s it does not open") end)
  Kit.check(Kit.mode() ~= "menu", "and letting go throws")
  Kit.throwEnds()
  if M.Battle.isActive() then Kit.stop() end
end

local function picker()
  if not beldum({ [ULTRA] = 5, [GREAT] = 5, [POKE] = 5 }) then return end
  local before, key = last(), Kit.mod.ballTurn.key
  Kit.mod.ballTurn.key.down, key.since, key.picking = true, 0, true
  local isDown = Kit.game.input.isDown
  Kit.game.input.isDown = function(self, button) return button == "select" or isDown(self, button) end
  Kit.shot("picker-hud")
  Kit.mod.setOption("hud", "off")
  Kit.shot("picker")
  Kit.mod.setOption("hud", "on")
  Kit.tap("right", 6)
  Kit.check(last() ~= before, "RIGHT changes the ball: " .. tostring(before) .. " to " .. tostring(last()))
  Kit.shot("picker-moved")
  Kit.game.input.isDown = isDown
  Kit.U.wait(10)
  Kit.equal(Kit.mode(), "menu", "letting go does not throw")
  Kit.check(not key.picking, "and closes the picker")
  Kit.stop()
end

-- As many kinds of ball as the bag takes, other mods' first (the highest
-- numbers: A Tale Across the Sea's seven of KURT's).
local function everyKind()
  local ItemsData, counts = require("src.core.game3.items_data"), 0
  for id = 999, 1, -1 do
    if id ~= 5 and ItemsData.pocketOf(id) == "POKE_BALLS" and M.Bag.add(Kit.session().bag, id, 5) then
      counts = counts + 1
    end
  end
  return counts
end

-- What a ball looks like, to tell two apart.
local function look(id)
  local image, quad = require("mods.adv_battle.src.Paint").picture(id)
  return tostring(image) .. " " .. table.concat({ quad:getViewport() }, ",")
end

-- RIGHT goes through them all, and each has a picture of its own.
local function every()
  if not beldum({}) then return end
  local kinds, seen, looks, twice = everyKind(), 0, {}, {}
  Kit.mod.lastBall:pick(rows()[1].id)
  for _ = 1, kinds do
    local id = last()
    local own = look(id)
    if looks[own] then twice[#twice + 1] = id .. " as " .. looks[own] else seen = seen + 1 end
    looks[own] = id
    Kit.mod.ballTurn.pouch:move(1)
  end
  Kit.equal(seen, kinds, "balls SELECT goes through, each with its picture")
  Kit.equal(table.concat(twice, ", "), "", "none looks like another")
  Kit.mod.setOption("hud", "off")
  for k = 1, kinds, 3 do
    Kit.mod.lastBall:pick(rows()[math.min(k + 1, kinds)].id)
    holdFor(0.7, function() Kit.shot("every-" .. k) end)
  end
  Kit.mod.setOption("hud", "on")
  Kit.mod.lastBall:pick(POKE)
  Kit.stop()
end

local function boxesFull()
  if not beldum({ [POKE] = 5 }) then return end
  local BagMenu = require("src.ui.game3.bag_menu")
  local own = BagMenu.partyAndStorageFull
  BagMenu.partyAndStorageFull = function() return true end
  Kit.tap("select", 6)
  Kit.equal(Kit.mode(), "selmsg", "boxes full: it says so")
  Kit.U.wait(80)
  Kit.shot("boxes-full")
  Kit.press("a", function() return Kit.mode() == "menu" end)
  Kit.equal(count(POKE), 5, "and keeps the ball")
  BagMenu.partyAndStorageFull = own
  Kit.stop()
end

local function safari()
  if not Kit.wild(128, 27, { safari = true }) then return end
  local state = M.Battle.getState()
  local balls = state.safariState.balls
  Kit.shot("safari")
  Kit.tap("select", 4)
  Kit.throwEnds()
  Kit.equal(state.safariState.balls, balls - 1, "Safari Balls left")
  Kit.equal(last(), POKE, "and it is not kept as the last ball")
  if M.Battle.isActive() then Kit.stop() end
end

local function trainer()
  if not Kit.trainer(false) then return end
  Kit.tap("select", 10)
  Kit.equal(Kit.mode(), "menu", "SELECT does nothing")
  Kit.shot("trainer")
  Kit.stop()
end

return Kit.run({ options, throw, sure, selectThrows, holdIsRealTime, picker, every, boxesFull, safari, trainer })
