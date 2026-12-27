-- Whose side a battler is on (src/Sides.lua): run from the repository's
-- root with luajit adv_difficulty/tests/sides_test.lua.
package.path = "./?.lua;" .. package.path
local Sides = require("adv_difficulty.src.Sides")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

local st = { playerSide = { "p" }, enemySide = { "e" }, playerParty = { 1 }, foeParty = { 2 } }
local foe, ally = { side = "enemy" }, { side = "player" }
check(Sides.own(st, foe) == st.enemySide and Sides.other(st, foe) == st.playerSide, "a foe's side and the other")
check(Sides.own(st, ally) == st.playerSide and Sides.other(st, ally) == st.enemySide, "the player's side and the other")
check(Sides.party(st, foe) == st.foeParty and Sides.party(st, ally) == st.playerParty, "their parties")
check(Sides.own(st, {}) == st.enemySide, "a battler with no side is a foe")
check(next(Sides.own({}, foe)) == nil and next(Sides.party({}, ally)) == nil, "nothing there: an empty table")

-- Who stands in front.
local function at(side, hp) return { side = side, mon = { hp = hp } } end
local pair = { double = true, battlers = { [0] = at("player", 5), [1] = at("enemy", 5), [2] = at("player", 0),
  [3] = at("enemy", 5) } }
check(#Sides.foes({}, foe, ally) == 1 and Sides.foes({}, foe, ally)[1] == ally, "a single battle: the target")
check(#Sides.foes(pair, foe) == 1 and Sides.foes(pair, foe)[1] == pair.battlers[0], "a fainted one is not there")
check(#Sides.foes(pair, ally) == 2, "the ally has the two foes in front")
check(Sides.partner(pair, pair.battlers[1]) == pair.battlers[3], "each beside the other")
check(Sides.partner(pair, pair.battlers[0]) == nil and Sides.partner({}, foe) == nil, "or nobody")
pair.absent = { [3] = true }
check(#Sides.foes(pair, ally) == 1, "nor one whose place is empty")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
