-- Who fights again and with which team (src/Rematch.lua), and the question's
-- script (src/RematchTalk.lua): run from the repository's root with
-- luajit adv_challenge/tests/rematch_test.lua.
package.path = "./?.lua;" .. package.path
local Rematch = require("adv_challenge.src.Rematch")
local RematchTalk = require("adv_challenge.src.RematchTalk")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

local bosses = {
  untouched = function(_, id) return id == 1 end,
  isBoss = function(_, id, class) return id == 2 or class == 32 end,
  isLeader = function(_, class) return class == 32 end,
}
local function covers(id, class, kind, map)
  local trainer = { id = id, class = class, type = kind, map = map or "EM_ROUTE102" }
  return Rematch.covers("trainers", Rematch.kind(trainer, bosses))
end

check(covers(318, 5, 0), "an ordinary trainer")
check(covers(318, 5, 2), "one whose script goes on after the battle")
check(covers(318, 5, 4), "a pair")
check(not covers(318, 5, 3), "not a battle inside a scene")
check(not covers(318, 5, 5), "not a game's own rematch")
check(not covers(318, 5, 9), "not the Battle Pyramid's type")
check(not covers(1, 5, 0), "not the first rival battle")
check(not covers(2, 5, 0), "not a boss by name")
check(not covers(265, 32, 0), "not a leader")
check(not covers(nil, 5, 0), "nobody without a trainer number")
check(not covers(318, 5, 0, "FR_SEVEN_ISLAND_TRAINER_TOWER"), "not in the Trainer Tower")
check(covers(318, 5, 0, "FR_POKEMON_TOWER_3F"), "Pokemon Tower is a map like any other")

local function leader(value, kind, map)
  return Rematch.covers(value, Rematch.kind({ id = 265, class = 32, type = kind, map = map or "GYM" }, bosses))
end
check(leader("all", 1), "ALL: a leader")
check(leader("all", 3), "ALL: Norman, whose battle is inside a scene")
check(not leader("trainers", 1) and not leader("off", 1), "a leader only on ALL")
check(not leader("all", 1, "BATTLE_FRONTIER"), "no leader in a facility")
check(Rematch.covers("all", "trainer"), "ALL: the ordinary trainers too")
check(not Rematch.covers("off", "trainer"), "OFF: nobody")

local function isLeader(id) return id == 269 end
local scripts = {
  a = { { op = "goto_if", target = "b" }, { op = "goto", target = "c" } },
  b = { { op = "trainerbattle", trainer = 5, type = 0 }, { op = "goto", target = "a" } },
  c = { { op = "trainerbattle", trainer = 269, type = 3 } },
}
local found, kind = Rematch.leaderBattle(scripts, "a", isLeader)
check(found == 269 and kind == 3, "a leader's battle behind a jump, not another's")
check(Rematch.leaderBattle(scripts, "b", function() return false end) == nil, "none, and a loop ends")
check(Rematch.leaderBattle(scripts, nil, isLeader) == nil, "a person without a script")

local function last(id, teams, won)
  local set = {}
  for _, w in ipairs(won) do set[w] = true end
  return Rematch.lastBeaten(id, teams, function(t) return set[t] == true end)
end
check(last(318, nil, { 318 }) == 318, "one team: that one")
check(last(318, { 318, 328, 329, 0, 0 }, { 318 }) == 318, "only the first beaten")
check(last(318, { 318, 328, 329, 0, 0 }, { 318, 328 }) == 328, "the second beaten")
check(last(89, { 89, 101, 0xFFFF, 498 }, { 89, 101, 498, 0xFFFF }) == 498, "a gap is no team")
check(last(318, { 318, 0 }, { 318, 0 }) == 318, "0 is no team")

local rows = RematchTalk.script(328)
local battle
for _, row in ipairs(rows) do if row.op == "trainerbattle" then battle = row end end
check(battle and battle.trainer == 328 and battle.type == 3, "the battle that skips the beaten flag")
check(rows[#rows].op == "end", "the script ends")
check(not RematchTalk.fighting(328), "nothing is fought until YES")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
