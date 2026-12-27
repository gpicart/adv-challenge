-- A foe's move and target in a double battle (src/DoubleChoice.lua) on
-- stand-in scores: run from the repository's root with luajit
-- adv_difficulty/tests/double_choice_test.lua.
package.path = "./?.lua;" .. package.path
local DoubleChoice = require("adv_difficulty.src.DoubleChoice")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- Moves: 1 and 2 at one, 3 at both, 4 on the user.
local BYTES = { 0, 0, 0x08, 0x10 }
local function battler(id, hp)
  return { id = id, side = id % 2 == 0 and "player" or "enemy", mon = { hp = hp or 50, moves = { 1, 2, 3, 4 } } }
end
local function battle()
  return { double = true, battlers = { [0] = battler(0), [1] = battler(1), [2] = battler(2), [3] = battler(3) } }
end
-- `table_[id]` are the scores against each battler; `partner` as Emerald.
local function envOf(table_, more)
  local env = {
    roll = function() return 1 end,
    scores = function(_, _, target) return table_[target.id] end,
    limits = function() return more and more.bad or {} end,
    targetByte = function(num) return BYTES[num] end,
    scoresPartner = function() return more and more.partner or false end,
    ally = function() return more and more.ally or false end,
    brain = function() return more and more.brain or false end,
    danger = function(_, foe) return foe.danger or 0 end,
    damage = function(_, _, target, num) return more and more.damage and more.damage[target.id][num] or 0 end,
  }
  return env
end
local GAMES = { kind = "move", move = 1, slot = 1, target = 0, user = "enemy", battler = 1 }
-- The slot and target after the choice, as "slot>target".
local function chosen(table_, more, st, id)
  local act = DoubleChoice.apply(envOf(table_, more), st or battle(), id or 1, GAMES)
  return act.slot .. ">" .. act.target
end
local FLAT = { 100, 100, 100, 100 }

check(chosen({ [0] = FLAT, [2] = { 90, 104, 100, 100 } }) == "2>2", "the best score over the two")
local HURTS = { [0] = { 10, 0, 0, 0 }, [2] = { 20, 0, 0, 0 } }
local weak = battle()
weak.battlers[2].mon.hp = 100
check(chosen({ [0] = FLAT, [2] = FLAT }, { damage = HURTS }) == "1>2", "the same score: at whom it hurts more")
check(chosen({ [0] = FLAT, [2] = FLAT }, { damage = HURTS }, weak) == "1>0", "in shares of the HP left")
check(chosen({ [0] = { 101, 0, 0, 0 }, [2] = FLAT }, { damage = HURTS }) == "1>0", "a better score goes before it")
check(chosen({ [0] = { 90, 104, 0, 0 }, [2] = { 90, 104, 0, 0 } }, { damage = HURTS }) == "2>0",
  "a move that does no damage stays")
check(chosen({ [0] = { 100, 99, 0, 0 }, [2] = { 99, 100, 0, 0 } }, { damage = { [0] = { 10, 0, 0, 0 },
  [2] = { 0, 30, 0, 0 } } }) == "2>2", "with the move that suits that one")
check(chosen({ [0] = { 0, 0, 100, 0 }, [2] = FLAT }, { damage = { [0] = { 0, 0, 5, 0 }, [2] = { 20, 0, 5, 0 } } })
  == "3>0", "a move at both stays")
check(chosen({ [0] = { 100, 120, 0, 0 }, [2] = { 101, 100, 0, 0, ko = 1 } }) == "1>2",
  "a knock-out before a higher score on the other")
local st = battle()
st.battlers[2].danger = 40
check(chosen({ [0] = { 101, 0, 0, 0, ko = 1 }, [2] = { 0, 101, 0, 0, ko = 2 } }, nil, st) == "2>2",
  "of two knock-outs, the one that hurts it most")
check(chosen({ [0] = { 0, 0, 101, 0, ko = 3, both = true }, [2] = { 0, 101, 0, 0, ko = 2 } }, nil, st) == "3>0",
  "one that takes both before it")
check(chosen({ [0] = { 0, 0, 0, 110 }, [2] = FLAT }) == "4>1", "a move on itself is aimed at itself")
st = battle()
st.absent = { [0] = true }
check(chosen({ [2] = { 0, 0, 105, 0 } }, nil, st) == "3>2", "a move at both, with the first one gone")
st = battle()
st.battlers[0].mon.hp = 0
check(chosen({ [2] = FLAT }, nil, st) == "1>2", "never at a fainted one")
check(chosen({ [0] = { 120, 100, 0, 0 }, [2] = FLAT }, { bad = { true } }) == "2>0", "nor a move it can't use")

local swap = { [0] = FLAT, [2] = FLAT, [3] = { 0, 107, 0, 0 } }
check(chosen(swap, { partner = true }) == "2>3", "Emerald: its partner, when something is good for it")
check(chosen(swap) == "1>0", "the other games never score it")
swap[3] = { 70, 99, 0, 0 }
swap[0], swap[2] = { 90, 80, 0, 0 }, { 80, 80, 0, 0 }
check(chosen(swap, { partner = true }) == "1>0", "and never under 100")

-- On the engine's function.
local locked
local Ai = { chooseAction = function() return locked or GAMES end }
local raised, env = true, envOf({ [0] = FLAT, [2] = { 90, 104, 100, 100 } })
check(DoubleChoice.install(Ai, function() return raised end, env), "installed")
check(Ai.chooseAction(battle(), 1).slot == 2 and GAMES.slot == 1, "ours, and the game's stays whole")
raised = false
check(Ai.chooseAction(battle(), 1) == GAMES, "GAME: the game's")
raised = true
st = battle()
st.double = false
check(Ai.chooseAction(st, 1) == GAMES, "a single battle: the game's")
check(Ai.chooseAction(battle(), 2) == GAMES, "not the player's own side")
local foes = { [1] = { 100, 100, 105, 0 }, [3] = { 100, 104, 0, 0 } }
check(chosen(foes, nil, nil, 2) == "3>1", "the player's ally against the two foes")
env.ally = function() return true end
env.scores = function(_, _, target) return foes[target.id] or FLAT end
check(Ai.chooseAction(battle(), 2).slot == 3, "and through the engine's function")
env.scores = function(_, _, target) return ({ [0] = FLAT, [2] = { 90, 104, 100, 100 } })[target.id] end
st = battle()
st.battlers[1].expLockedMove = 1
check(Ai.chooseAction(st, 1) == GAMES, "a locked move goes on")
locked = { kind = "switch", slot = 3 }
check(Ai.chooseAction(battle(), 1) == locked, "a switch goes on")
locked = nil
env.brain = function() return true end
check(Ai.chooseAction(battle(), 1) == GAMES, "another mod's trainer thinks by itself")
env.brain = function() return false end
env.scores = function() error("broken") end
check(Ai.chooseAction(battle(), 1) == GAMES and DoubleChoice.lastError, "a failure: the game's, and it is told")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
