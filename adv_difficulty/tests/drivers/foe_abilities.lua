-- Driver: what trainers know of the player's abilities of the later games, and
-- what they do about them (src/FoeAbilities.lua), in real battles, single and
-- double (tools/driver.sh, with Advance Items given after the driver):
--
--   VERSION=emerald|... tools/driver.sh adv_difficulty/tests/drivers/foe_abilities.lua <adv-moves>/adv_items
--
-- A foe with one move the ability makes bad and Tackle: what it scores before
-- the player's Pokemon has shown the ability, and after.  Prints PASS/FAIL.
local VERSION = os.getenv("ADV_DRIVER_VERSION") or "?"
local U = require("tests.drivers.util")
local TACKLE, THUNDERBOLT = 33, 85
local fails, checks = 0, 0
local State, Ai, Battle, Bridge, NUMBER

local function check(cond, msg)
  checks = checks + 1
  if not cond then fails = fails + 1 end
  print((cond and "PASS " or "FAIL ") .. VERSION .. ": " .. msg)
end

-- Ability -> a move that is a bad one against it.
local CASES = { { "UNAWARE", 14 }, { "MAGIC_GUARD", 92 }, { "QUICK_FEET", 86 }, { "TOXIC_BOOST", 92 },
  { "INFILTRATOR", 115 }, { "JUSTIFIED", 44 } }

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

-- Both with plain types, much HP and nothing done yet.
local function reset(st, user, mine, ability)
  st._advShown, st.advSeen, st._advSwitch, st.trainerItems = nil, nil, nil, {}
  for id = 0, 3 do
    local b = State.battler(st, id)
    if b then
      b.type1, b.type2, b.lastMoveId, b.lastMove, b.item = 0, nil, nil, nil, 0
      b.mon.maxHp, b.mon.hp, b.ability = 900, 900, NUMBER.KEEN_EYE
    end
  end
  mine.ability, mine.mon.ability, mine.mon.abilityId = NUMBER[ability], NUMBER.KEEN_EYE, NUMBER.KEEN_EYE
  user.isFirstTurn = 0
  for _, mon in ipairs(st.foeParty) do -- nobody to change to
    if mon ~= user.mon and not (st.double and mon == State.battler(st, 3).mon) then mon.hp = 0 end
  end
end

-- What each choice scores against each target, as the rules leave it.
local scored = {}
local function watch(ModBattle)
  local original = ModBattle.applyLayers
  ModBattle.applyLayers = function(st, user, target, rng, scores, bad)
    original(st, user, target, rng, scores, bad)
    scored[#scored + 1] = { target = target, score = scores[1] }
  end
end

-- The least a move scores against `target` over some choices, as the scripts
-- roll dice.
local function least(st, user, target, move)
  user.mon.moves, user.mon.pp = { move, TACKLE, 0, 0 }, { 20, 20, 0, 0 }
  local low = 1000
  for _ = 1, 12 do
    scored = {}
    Ai.chooseAction(st, user.id)
    for _, row in ipairs(scored) do if row.target == target then low = math.min(low, row.score) end end
  end
  return low
end

local function learns(st, label)
  local user, mine = State.battler(st, 1), State.battler(st, 0)
  for _, case in ipairs(CASES) do
    reset(st, user, mine, case[1])
    local before = least(st, user, mine, case[2])
    check(mine.ability == NUMBER[case[1]], label .. case[1] .. " is back after the choice")
    mine.lastMoveId = TACKLE
    local after = least(st, user, mine, case[2])
    check(before < 1000 and after <= before - 6, ("%s%s: its move scores %s unseen and %s seen"):format(
      label, case[1], before, after))
  end
end

local function rod(st)
  local user, mine, other = State.battler(st, 1), State.battler(st, 0), State.battler(st, 2)
  reset(st, user, mine, "LIGHTNING_ROD")
  mine.type1, other.type1 = 4, 11
  local thrown = 0
  user.mon.moves, user.mon.pp = { THUNDERBOLT, TACKLE, 0, 0 }, { 20, 20, 0, 0 }
  for _ = 1, 12 do if Ai.chooseAction(st, 1).slot == 1 then thrown = thrown + 1 end end
  check(thrown == 0, "double: no Thunderbolt for a Ground type with Lightning Rod to take: " .. thrown)
  mine.ability = NUMBER.KEEN_EYE
  local act = Ai.chooseAction(st, 1)
  check(act.slot == 1 and act.target == 2, "double: without it, at the Water type")
end

local function run(game)
  State, Ai = require("src.core.game3.battle.state"), require("src.core.game3.battle.ai")
  Battle, Bridge = require("src.core.game3.battle"), require("src.core.game3.battle_bridge")
  NUMBER = {}
  for number, name in pairs(require("src.core.game3.battle.adapter").ABILITY_BY_ID) do NUMBER[name] = number end
  local ex = assert(game.mods.exports.adv_difficulty, "adv_difficulty did not load")
  assert(NUMBER.UNAWARE, "give Advance Items after the driver")
  ex.setOption("trainerAi", "sharp")
  watch(require("src.core.game3.battle.mod_registries"))
  local Party, session = require("src.core.game3.party"), require("src.core.game3.runtime").getSession()
  for _ = 1, 2 do Party.giveMon(session, 150, 50) end
  learns(start(game, false), "single: ")
  Bridge.finishPending("win")
  U.wait(60)
  local st = start(game, true)
  learns(st, "double: ")
  rod(st)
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
