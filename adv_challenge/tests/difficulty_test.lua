-- The difficulty's rules (src/Difficulty.lua): run from the repository's
-- root with luajit adv_challenge/tests/difficulty_test.lua.
package.path = "./?.lua;" .. package.path
local D = require("adv_challenge.src.Difficulty")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end
local function sum(evs)
  local n = 0
  for _, k in ipairs(D.STATS) do n = n + (evs[k] or 0) end
  return n
end

-- The option.
check(D.normalize("hard") == "hard" and D.normalize("x") == "normal", "normalize")
check(not D.raised("normal") and D.raised("hard") and D.raised("ultra"), "raised")

-- The share: Hard by badges, Ultra all, Normal none.
check(D.share("normal", 8) == 0, "Normal: no share")
check(D.share("hard", 0) == 1 and D.share("hard", 1) == 1, "Hard: a third with 0-1 badges")
check(D.share("hard", 2) == 2, "Hard: two thirds with 2")
check(D.share("hard", 3) == 3 and D.share("hard", 8) == 3, "Hard: all from 3")
check(D.share("ultra", 0) == 3, "Ultra: all from the first boss")

-- The side: the moves vote, a tie to the higher base.
local cat = { EARTHQUAKE = "physical", SURF = "special", ICE_BEAM = "special", PROTECT = "status" }
local function categoryOf(m) return cat[m] end
check(D.side({ "EARTHQUAKE", "SURF", "ICE_BEAM" }, {}, categoryOf) == "spa", "two special moves win")
check(D.side({ "EARTHQUAKE", "PROTECT" }, { spa = 100 }, categoryOf) == "atk", "one physical move wins")
check(D.side({ "PROTECT" }, { atk = 50, spa = 90 }, categoryOf) == "spa", "no damaging move: higher base")
check(D.side(nil, { atk = 90, spa = 90 }, categoryOf) == "atk", "tie: Attack")

-- The full spread.
local swampert = { hp = 100, atk = 110, def = 90, spe = 60, spa = 85, spd = 90 }
local spread, first = D.fullSpread(swampert, "atk")
check(spread.atk == 252 and spread.hp == 252 and spread.def == 6, "slow attacker: atk/hp/def")
check(first[1] == "atk" and first[2] == "hp", "its order")
local crobat = { hp = 85, atk = 90, def = 80, spe = 130, spa = 70, spd = 80 }
spread = D.fullSpread(crobat, "atk")
check(spread.atk == 252 and spread.spe == 252 and spread.hp == 6, "fast attacker: atk/spe/hp")
local skarmory = { hp = 65, atk = 80, def = 140, spe = 70, spa = 40, spd = 70 }
spread = D.fullSpread(skarmory, "atk")
check(spread.atk == 252 and spread.hp == 252, "Skarmory attacks (80 Attack)")
local chansey = { hp = 250, atk = 5, def = 5, spe = 50, spa = 35, spd = 105 }
spread = D.fullSpread(chansey, "spa")
check(spread.hp == 252 and spread.spd == 252 and spread.spa == 6, "wall: hp/spd/spa")
for _, base in ipairs({ swampert, crobat, skarmory, chansey }) do
  local s = D.fullSpread(base, "atk")
  check(sum(s) == 510 and D.evProblem(s) == nil, "full spread legal")
end

-- The share of it, always legal.
spread, first = D.fullSpread(swampert, "atk")
local third = D.atShare(spread, 1, first)
check(third.atk == 84 and third.hp == 84 and third.def == 2, "a third")
local twoThirds = D.atShare(spread, 2, first)
check(twoThirds.atk == 168 and twoThirds.hp == 168 and twoThirds.def == 4, "two thirds")
check(sum(D.atShare(spread, 3, first)) == 510, "all of it")

-- A written spread is cut to legal, its biggest stats first.
local own, ownFirst = D.ownSpread({ hp = 300, atk = 252, def = 252, spd = 10 })
check(own.hp == 252 and own.atk == 252, "each stat at most 252")
local cut = D.atShare(own, 3, ownFirst)
check(sum(cut) == 510 and cut.spd == 0 and D.evProblem(cut) == nil, "cut to 510: " .. sum(cut))
check(D.evProblem({ hp = 253 }) ~= nil, "253 is not legal")
check(D.evProblem({ hp = 252, atk = 252, def = 252 }) ~= nil, "756 in all is not legal")
check(D.evProblem({ hp = 252, atk = 252, def = 6 }) == nil, "510 is legal")

-- IVs: towards 31 by the share, never down.
local ivs = D.raiseIvs(nil, 0, 1)
check(ivs.hp == 10 and ivs.spe == 10, "a third of the way from 0: " .. ivs.hp)
ivs = D.raiseIvs({ hp = 31, atk = 12, def = 12, spe = 12, spa = 12, spd = 12 }, nil, 2)
check(ivs.hp == 31 and ivs.atk == 24, "two thirds of the way from 12: " .. ivs.atk)
ivs = D.raiseIvs(nil, 6, 3)
check(ivs.hp == 31 and ivs.spd == 31, "Ultra: 31")
ivs = D.raiseIvs(nil, 6, 0)
check(ivs.hp == 6, "no share: the ROM's")

-- Natures.
check(D.NATURES[D.natureId("atk", "spa")] == "ADAMANT", "Adamant")
check(D.NATURES[D.natureId("spe", "atk")] == "TIMID", "Timid")
check(D.NATURES[D.natureId("spe", "spa")] == "JOLLY", "Jolly")
check(D.NATURES[D.natureId("spa", "atk")] == "MODEST", "Modest")
check(D.NATURES[D.natureId("def", "spa")] == "IMPISH", "Impish")
check(D.NATURES[D.natureId("spd", "atk")] == "CALM", "Calm")
check(D.natureOf("adamant") == 3 and D.natureOf(24) == 24 and D.natureOf("X") == nil, "natureOf")
check(D.NATURES[D.natureFor("atk", D.fullSpread(swampert, "atk"))] == "ADAMANT", "slow attacker: Adamant")
check(D.NATURES[D.natureFor("atk", D.fullSpread(crobat, "atk"))] == "JOLLY", "fast attacker: Jolly")
check(D.NATURES[D.natureFor("spa", D.fullSpread(chansey, "spa"))] == "CALM", "special wall: Calm")

-- The personality: nature set, low byte kept.
for nature = 0, 24 do
  local p = D.personalityFor(0x12345688, nature)
  if p % 25 ~= nature or p % 256 ~= 0x88 then check(false, "personality for nature " .. nature) end
end
check(D.personalityFor(0xFFFFFF88, 3) % 25 == 3, "wraps at 2^32")
local skipped = D.personalityFor(0x88, 0x88 % 25, function(p) return p == 0x88 end)
check(skipped ~= 0x88 and skipped % 25 == 0x88 % 25, "avoid skips a step")

local withSlot = D.personalityFor(0x1088, 3, nil, 1)
check(withSlot % 2 == 1 and withSlot % 25 == 3 and withSlot % 256 == 0x89, "ability slot 1: low bit set, nature kept")
check(D.personalityFor(0x1089, 3, nil, 1) % 256 == 0x89, "slot already right: low byte kept")
check(D.personalityFor(0x1089, 3, nil, 0) % 256 == 0x88, "slot 0: low bit cleared")

-- The team.
local function team()
  return {
    { species = "SWAMPERT", level = 40, moves = { "EARTHQUAKE", "SURF" }, ivs = { hp = 12, atk = 12, def = 12,
      spe = 12, spa = 12, spd = 12 }, iv = 12, personality = 0x1088, evs = { hp = 0 } },
    { species = "CHANSEY", level = 40, personality = 0x2078, iv = 0,
      adv_row = { evs = { hp = 252, def = 252, spd = 6 }, nature = "BOLD" } },
  }
end
local env = {
  base = function(s) return ({ SWAMPERT = swampert, CHANSEY = chansey })[s] end,
  moves = function(mon) return mon.moves or {} end,
  categoryOf = categoryOf,
}
local party = team()
env.difficulty, env.badges = "normal", 8
check(D.trainTeam(party, env) == 0 and party[1].evs.hp == 0 and party[1].personality == 0x1088, "Normal: untouched")
env.difficulty, env.badges = "hard", 1
party = team()
check(D.trainTeam(party, env) == 2, "Hard: two trained")
check(party[1].evs.atk == 84 and party[1].evs.hp == 84, "Hard, 1 badge: a third")
check(party[1].ivs.atk == 18, "Hard, 1 badge: IVs a third of the way: " .. party[1].ivs.atk)
check(D.NATURES[party[1].personality % 25] == "ADAMANT" and party[1].personality % 256 == 0x88,
  "Swampert Adamant, gender kept")
check(party[2].evs.hp == 84 and party[2].evs.def == 84, "written spread at the share")
check(D.NATURES[party[2].personality % 25] == "BOLD" and party[2].personality % 256 == 0x78, "written nature")
env.difficulty = "ultra"
party = team()
D.trainTeam(party, env)
check(sum(party[1].evs) == 510 and party[1].ivs.spe == 31 and party[2].ivs.hp == 31, "Ultra: all, IVs 31")
party = { { species = "SWAMPERT", level = 40, moves = { "EARTHQUAKE" } } }
env.random32 = function() return 0xABCDEF78 end
D.trainTeam(party, env)
check(party[1].personality % 256 == 0x78, "no personality: a random one, then the nature")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
