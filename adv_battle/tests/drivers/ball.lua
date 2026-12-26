-- Driver: the last ball and its chance on the real game (tools/driver.sh):
--
--   VERSION=emerald|ruby|sapphire|firered|leafgreen tools/driver.sh adv_battle/tests/drivers/ball.lua
--
-- A ball thrown as the bag does it is the last one, in the next battle too;
-- the chance follows the foe's HP and status.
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
  Kit.stop()
end

return Kit.run({ options, throw, sure })
