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

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
