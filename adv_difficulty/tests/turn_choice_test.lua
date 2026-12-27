-- The foe's choice before the player's item (src/TurnChoice.lua): run from
-- the repository's root with luajit adv_difficulty/tests/turn_choice_test.lua.
package.path = "./?.lua;" .. package.path
local TurnChoice = require("adv_difficulty.src.TurnChoice")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- A stand-in engine: the foe's action records what it saw, and an item heals.
local asked
local Battle = { _phase = "command" }
local Items = { use = function(st, item)
  if item == "nothing" then return "error", nil, false, false end
  st.hp = 100
  return "heal", { "msg" }, true, false, "text"
end }
local Commands = { enemyAction = function(st, battler)
  asked = asked + 1
  if st.breaks then error("no choice") end
  return { kind = "move", saw = st.hp, turn = st.turn, battler = battler }
end }
local State = {
  battler = function(st, id) return st.there[id] end,
  isAbsent = function(st, id) return st.absent == id end,
}
local parts = { Battle = Battle, BattleItems = Items, Commands = Commands, State = State }
check(TurnChoice.install(parts), "installed")
local wrapped = Commands.enemyAction
check(TurnChoice.install(parts) and Commands.enemyAction == wrapped, "a second install wraps nothing")
check(not TurnChoice.install(nil), "nothing off a Gen 3 boot")

local function battle(fields)
  local st = { turn = 3, hp = 5, there = { [1] = {}, [3] = {} } }
  for k, v in pairs(fields or {}) do st[k] = v end
  Battle._st, Battle._phase, asked = st, "command", 0
  return st
end
-- The engine's single turn: counted up, then the foe is asked.
local function singleTurn(st)
  st.turn = st.turn + 1
  return Commands.enemyAction(st)
end

local st = battle()
local result, _, ends, over, text = Items.use(st, "potion")
check(result == "heal" and ends == true and over == false and text == "text", "the item's answers all come back")
check(st.turn == 3, "the turn count is as it was")
local act = singleTurn(st)
check(act.saw == 5 and act.turn == 4 and act.battler == nil, "single: chosen before the item, on the new turn")
check(asked == 1, "single: asked once, " .. asked)
act = singleTurn(st)
check(act.saw == 100 and asked == 2, "the next turn is chosen anew")

st = battle()
act = singleTurn(st)
check(act.saw == 5 and asked == 1, "without an item the foe is asked at the engine's moment")

st = battle()
Items.use(st, "nothing")
Items.use(st, "potion")
check(singleTurn(st).saw == 5 and asked == 1, "an item that does nothing, then one that works: one choice")

st = battle({ double = true })
Items.use(st, "potion")
Items.use(st, "potion")
check(asked == 2, "double: each foe is asked once with two items, " .. asked)
local left, right = Commands.enemyAction(st, 1), Commands.enemyAction(st, 3)
check(left.saw == 5 and left.battler == 1 and left.turn == 3, "double: the left foe")
check(right.saw == 5 and right.battler == 3, "double: the right foe")

st = battle({ double = true, absent = 3 })
Items.use(st, "potion")
check(asked == 1, "double: one that is out is not asked")

st = battle({ breaks = true })
Items.use(st, "potion")
check(st.turn == 3, "an error leaves the turn count")
st.breaks = nil
check(singleTurn(st).saw == 100, "and the engine asks as always")

for _, name in ipairs({ "link", "pokedude", "oldManTutorial", "over" }) do
  st = battle({ [name] = true })
  Items.use(st, "potion")
  check(asked == 0, name .. ": left alone")
end
st = battle()
Battle._phase = "actions"
Items.use(st, "potion")
check(asked == 0, "an item during the turn is left alone")
battle()
Items.use({ turn = 0, hp = 1 }, "potion")
check(asked == 0, "another battle's state is left alone")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
