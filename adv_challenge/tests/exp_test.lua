-- EXP SHARE's and EXP RATE's rules (src/ExpShare.lua, src/ExpRate.lua,
-- their pure part): run from the repository's root with
-- luajit adv_challenge/tests/exp_test.lua.
package.path = "./?.lua;" .. package.path
local ExpShare = require("adv_challenge.src.ExpShare")
local ExpRate = require("adv_challenge.src.ExpRate")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- EXP RATE.
check(ExpRate.apply(81, "100") == 81, "100%: all of it")
check(ExpRate.apply(81, "75") == 60, "75% of 81, rounded down")
check(ExpRate.apply(81, "50") == 40, "50% of 81")
check(ExpRate.apply(81, "25") == 20, "25% of 81")
check(ExpRate.apply(1, "25") == 1, "never below 1")
check(ExpRate.apply(0, "25") == 0, "nothing stays nothing")
check(ExpRate.apply(81, nil) == 81, "no value: all of it")
check(ExpRate.cut(81, ExpShare.REST.gen6) == 40, "GEN 6's rest: half")
check(ExpRate.cut(81, ExpShare.REST.reduced) == 20, "REDUCED's rest: a quarter")
check(ExpRate.cut(81, nil) == 81, "a fighter: all of it")
check(ExpShare.REST.game == nil, "GAME: the engine's own award")

-- Who is paid.
local function canEarn(mon) return mon.hp > 0 and not mon.isEgg end
local party = { { hp = 10 }, { hp = 0 }, { hp = 5, isEgg = true }, { hp = 7 }, { hp = 3 }, { hp = 9 } }
local function plan(fought, own)
  local fighters, rest = ExpShare.plan(party, fought, canEarn, own)
  return table.concat(fighters, ",") .. "|" .. table.concat(rest, ",")
end
check(plan({ [4] = true }) == "4|1,5,6", "fainted and Eggs left out: " .. plan({ [4] = true }))
check(plan({ [1] = true, [2] = true, [5] = true }) == "1,5|4,6", "a fighter that fainted is not paid")
check(plan({ [1] = true, [5] = true }, 3) == "1,5|", "a partner's bench is not paid")

-- Who fought, as awardFoe reads it.
local st = { player = { partyIndex = 2 } }
check(ExpShare.fought(st, {}, { 3 })[3], "the caller's slots")
check(ExpShare.fought(st, { participants = { [4] = true } })[4], "the foe's participants")
check(ExpShare.fought(st, { participants = {} })[2], "none noted: the one in battle")

-- Where the rest's line goes.
local function award(gained, rest) return { result = { gained = gained }, advChallengeRest = rest } end
check(ExpShare.firstRest({ award(80), award(0, true), award(40, true) }) == 3, "before the first that gained")
check(ExpShare.firstRest({ award(80), award(0, true) }) == nil, "none of the rest gained: no line")
check(ExpShare.firstRest({ award(80) }) == nil, "GAME: no line")
check(ExpShare.fraction() == nil, "nobody being paid: no fraction")

-- The held Exp. Share's mask: every other item keeps its effect and its
-- parameter (a Sitrus Berry's HP), which the battle reads.
local HELD = { HOLD = { EXP_SHARE = 25 }, effectOf = function(item) return item, 30 end }
local on = false
ExpShare.maskHeldShare(HELD, function() return on end)
local function held(item) return table.concat({ HELD.effectOf(item) }, " ") end
check(held(1) == "1 30" and held(25) == "25 30", "not masked: as the game")
on = true
check(held(1) == "1 30", "masked: other items the same")
check(held(25) == "0 0", "masked: the Exp. Share does nothing")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
