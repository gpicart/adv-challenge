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
  matchup = { Types = { ID = {} }, of = function(_, _, foe) return foe.type1 ~= "silent" and foe.type1 or nil end },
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
is(1, "none super", "two foes: both marks, from the left")
is(2, "none super", "and for a move that hits both")
local function plain(slot, want, what) t.check(marks:single(state, mon, slot) == want, what) end
plain(1, nil, "the game's window: nothing until one is pointed at")
pointed = 1
plain(1, "super", "then that foe's")
is(1, "none super", "the buttons keep both")
Ui._moveIndex = 2
plain(1, nil, "only for the move chosen")
Ui._moveIndex, pointed = 1, 2
plain(1, nil, "the player's partner")
state.battlers[3].known, pointed = false, nil
is(1, "unknown super", "a foe not known has its place, empty")
state.battlers[1].type1 = "same"
is(1, "unknown same", "normal damage to the one known")
state.battlers[3].known, state.battlers[1].type1, state.battlers[3].type1 = true, "super", "same"
is(1, "same super", "normal damage keeps its place")
state.battlers[1].type1 = "same"
is(1, "same same", "normal damage to both")
state.battlers[1].type1, state.battlers[3].type1 = "silent", "silent"
is(1, "", "a move there is nothing to say of: none")
state.battlers[1].type1, present[3] = "weak", nil
is(1, "weak", "one foe left: as in a single battle")
plain(1, "weak", "in the game's window too")
present[1] = nil
is(1, "", "none left")
t.finish()
