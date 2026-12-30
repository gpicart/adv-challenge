-- Driver: what a trainer's Pokemon does with its own ability of the later games
-- (src/OwnAbilities.lua, Regenerator in src/Switches.lua), in real battles,
-- single and double (tools/driver.sh, with Advance Items given after the
-- driver):
--
--   VERSION=emerald|... tools/driver.sh adv_difficulty/tests/drivers/own_abilities.lua <adv-moves>/adv_items
--
-- Prints PASS/FAIL.
local VERSION = os.getenv("ADV_DRIVER_VERSION") or "?"
local U = require("tests.drivers.util")
local TACKLE, TOXIC, PROTECT, SLASH = 33, 92, 182, 163
local HIGH, LOW = 900, 400
local fails, checks = 0, 0
local State, Ai, Battle, Bridge, NUMBER, ex

local function check(cond, msg)
  checks = checks + 1
  if not cond then fails = fails + 1 end
  print((cond and "PASS " or "FAIL ") .. VERSION .. ": " .. msg)
end

local function anyTrainer(Trainers, count)
  for id = 1, 700 do
    local foe = Trainers.foeFromId(id)
    if foe and foe.party and #foe.party >= count and not foe.doubleBattle then return foe end
  end
end

local function start(game, double)
  local foe = anyTrainer(require("src.core.game3.scripting.trainers"), 2)
  assert(Bridge.start(nil, game, foe, { headless = true, autoFight = false, fade = false, double = double }))
  return Battle.getState()
end

local function setSpeed(b, speed) b.mon.speed, b.mon.spe = speed, speed end

-- All with plain types, much HP and nothing done yet; the user's own ability.
local function reset(st, user, ability)
  st._advShown, st.advSeen, st._advSwitch, st._aiHistory, st.trainerItems = nil, nil, nil, nil, {}
  for id = 0, 3 do
    local b = State.battler(st, id)
    if b then
      b.type1, b.type2, b.lastMoveId, b.lastMove, b.item = 0, nil, nil, nil, 0
      b.mon.maxHp, b.mon.hp, b.ability = HIGH, HIGH, NUMBER.KEEN_EYE
      setSpeed(b, 100)
    end
  end
  user.ability, user.isFirstTurn = NUMBER[ability], 2
end

local function give(user, first, second)
  user.mon.moves, user.mon.pp = { first, second or TACKLE, 0, 0 }, { 20, 20, 0, 0 }
end

-- How many of 12 choices are the first move.
local function chosen(st, user)
  local count = 0
  for _ = 1, 12 do
    local act = Ai.chooseAction(st, user.id)
    if act.kind == "move" and act.slot == 1 then count = count + 1 end
  end
  return count
end

local function speedBoost(st, label)
  local user = State.battler(st, 1)
  local function protects(ability, speed, turn)
    reset(st, user, ability)
    give(user, PROTECT)
    setSpeed(user, speed)
    user.isFirstTurn = turn
    ex.resetAiStats()
    return chosen(st, user), ex.ownAbilityStats().protects
  end
  local times, ruled = protects("SPEED_BOOST", 80, 2)
  check(times == 12 and ruled >= 12, label .. "Speed Boost: Protect on its first turn, " .. times)
  check(select(2, protects("SPEED_BOOST", 40, 2)) == 0, label .. "not when one stage is not enough")
  check(select(2, protects("SPEED_BOOST", 80, 0)) == 0, label .. "nor on the turns after")
  check(select(2, protects("KEEN_EYE", 80, 2)) == 0, label .. "nor without it")
end

local function prankster(st, label)
  local user, mine, other = State.battler(st, 1), State.battler(st, 0), State.battler(st, 2)
  reset(st, user, "PRANKSTER")
  mine.type2 = 17
  if other then other.type2 = 17 end
  give(user, TOXIC)
  local times = chosen(st, user)
  check(times == 0, label .. "Prankster: no Toxic against a Dark type, " .. times)
end

-- Hurt, slower and with an attack that does something, and one to change to.
local function regenerator(st)
  local user, mine = State.battler(st, 1), State.battler(st, 0)
  local function leaves(ability, hp)
    reset(st, user, ability)
    give(user, SLASH)
    setSpeed(user, 50)
    user.mon.hp = hp
    mine.mon.attack, mine.mon.atk = 5, 5
    for i, mon in ipairs(st.foeParty) do
      mon.attack, mon.atk = mon == user.mon and 120 or 300, mon == user.mon and 120 or 300
      if mon ~= user.mon then
        mon.maxHp, mon.hp, mon.moves, mon.pp = HIGH, i <= 2 and HIGH or 0, { SLASH, 0, 0, 0 }, { 20, 0, 0, 0 }
      end
    end
    st.turn, st._advSwitch = 5, { count = {}, [1] = { active = user.partyIndex, since = 0 } }
    local Switches = require("mods.adv_difficulty.src.Switches")
    mine.mon.hp = math.ceil(Switches.damage(Switches.env(), st, user, mine, SLASH, false) * 1.5)
    ex.resetSwitchStats()
    local act = Ai.chooseAction(st, 1)
    return act.kind == "switch" and ex.switchStats().rest == 1, act.kind
  end
  local goes, kind = leaves("REGENERATOR", LOW)
  check(goes, "Regenerator: it leaves to rest: " .. tostring(kind))
  check(not leaves("REGENERATOR", HIGH) and not leaves("KEEN_EYE", LOW), "not in good health, nor without it")
end

local function run(game)
  State, Ai = require("src.core.game3.battle.state"), require("src.core.game3.battle.ai")
  Battle, Bridge = require("src.core.game3.battle"), require("src.core.game3.battle_bridge")
  NUMBER = {}
  for number, name in pairs(require("src.core.game3.battle.adapter").ABILITY_BY_ID) do NUMBER[name] = number end
  ex = assert(game.mods.exports.adv_difficulty, "adv_difficulty did not load")
  assert(NUMBER.REGENERATOR, "give Advance Items after the driver")
  ex.setOption("trainerAi", "sharp")
  local Party, session = require("src.core.game3.party"), require("src.core.game3.runtime").getSession()
  for _ = 1, 2 do Party.giveMon(session, 150, 50) end
  local st = start(game, false)
  speedBoost(st, "single: ")
  prankster(st, "single: ")
  Bridge.finishPending("win")
  U.wait(60)
  regenerator(start(game, false))
  Bridge.finishPending("win")
  U.wait(60)
  st = start(game, true)
  speedBoost(st, "double: ")
  prankster(st, "double: ")
  Bridge.finishPending("win")
  local errors = ex.aiErrors()
  check(next(errors) == nil, "no rule failed: " .. tostring(next(errors) and select(2, next(errors))))
end

return function(game)
  for _ = 1, 900 do
    if game.phase == "boot" and game.boot then break end
    U.wait(1)
  end
  game:_handleBootAction({ action = "new_game", name = "ADV" })
  U.wait(240)
  local ok, err = xpcall(run, debug.traceback, game)
  if not ok then check(false, "driver error: " .. tostring(err)) end
  print(("%s: %d/%d checks passed"):format(VERSION, checks - fails, checks))
  love.event.quit(fails == 0 and 0 or 1)
end
