-- Which marks each move has (adv_battle/src/MoveMarks.lua), with a small
-- engine made here: run from the repository's root with
-- luajit adv_battle/tests/move_marks_test.lua.
package.path = "./?.lua;" .. package.path
local MoveMarks = require("adv_battle.src.MoveMarks")
local t = require("shared.tests.kit").new()

local ONE, BOTH = 1, 2
local value, pointed, veiled, present = "known", nil, false, { [1] = true, [3] = true }
local state = { double = false, battlers = {
  [1] = { id = 1, type1 = "super", known = true }, [3] = { id = 3, type1 = "none", known = true } } }
local Ui = { _moveIndex = 1, targetCursor = function() return pointed end }
local marks = MoveMarks.new({
  engine = {
    BattleUi = Ui, Moves = { get = function(id) return { target = id == BOTH and 8 or 0 } end },
    State = { battler = function(st, id) return st.battlers[id] end,
      isPresent = function(_, id) return present[id] end },
    Rules = { weather = { effective = function() end, kind = function() end } },
  },
  matchup = { Types = { ID = {} }, of = function(_, _, foe) return foe.type1 ~= "same" and foe.type1 or nil end },
  known = { isKnown = function(_, foe) return foe.known end, abilityOf = function() end },
  adapter = function() end, isVeiled = function() return veiled end, option = function() return value end,
})
local mon = { moves = { ONE, BOTH, 0 } }
local function is(slot, want, what)
  local got = table.concat(marks:of(state, mon, slot), " ")
  t.check(got == want, ("%s: '%s', expected '%s'"):format(what, got, want))
end

is(1, "super", "a single battle")
is(3, "", "an empty place")
is(4, "", "and a missing one")
state.battlers[1].known = false
is(1, "", "KNOWN: a foe not known")
value = "always"
is(1, "super", "ALWAYS")
veiled = true
is(1, "", "but not the Pokemon Tower's ghost")
value, veiled = "off", false
is(1, "", "OFF")

value, state.double, state.battlers[1].known = "known", true, true
is(1, "", "two foes: nothing until one is pointed at")
is(2, "none super", "a move that hits both has both, from the left")
pointed = 1
is(1, "super", "the foe pointed at")
Ui._moveIndex = 2
is(1, "", "only for the move chosen")
Ui._moveIndex, pointed = 1, 2
is(1, "", "the player's partner")
state.battlers[3].type1, pointed = "same", nil
is(2, "same super", "normal damage keeps its place")
state.battlers[1].type1 = "same"
is(2, "", "normal damage to both: none")
state.battlers[1].type1, present[3] = "weak", nil
is(1, "weak", "one foe left: as in a single battle")
present[1] = nil
is(1, "", "none left")
t.finish()
