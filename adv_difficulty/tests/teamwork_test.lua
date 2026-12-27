-- Two foes as a team (src/Teamwork.lua): run from the repository's root with
-- luajit adv_difficulty/tests/teamwork_test.lua.
package.path = "./?.lua;" .. package.path
local Teamwork = require("adv_difficulty.src.Teamwork")
local DoubleChoice = require("adv_difficulty.src.DoubleChoice")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- Moves: what they take from the one at 0, at 2 and from a partner.
local MOVES = {
  { 60, 60, 0, target = 0 }, -- 1 an attack
  { 50, 50, 90, target = 32 }, -- 2 Earthquake
  { 0, 0, 0, target = 0, effect = 67 }, -- 3 Thunder Wave
  { 0, 0, 0, target = 0, effect = 167 }, -- 4 Will-O-Wisp
  { 0, 0, 0, target = 16, effect = 136 }, -- 5 Rain Dance
  { 0, 0, 0, target = 16, effect = 137 }, -- 6 Sunny Day
  { 0, 0, 0, target = 16, effect = 65 }, -- 7 Reflect
  { 0, 0, 0, target = 16, effect = 111 }, -- 8 Protect
  { 0, 0, 0, target = 16, effect = 0, name = "TRICK_ROOM" }, -- 9
  { 60, 60, 0, target = 8 }, -- 10 Surf
}
local left, right = { id = 0, side = "player", speed = 50 }, { id = 2, side = "player", speed = 50 }
local mate = { id = 1, side = "enemy", speed = 80 }
local me = { id = 3, side = "enemy", speed = 20 }
local function lives(a, b, partner)
  left.mon, right.mon, mate.mon = { hp = a }, { hp = b }, { hp = partner or 100 }
end
local function damage(_, _, target, num)
  return MOVES[num][target.id == 0 and 1 or target.id == 2 and 2 or 3]
end
local env = {
  damage = damage, hits = damage,
  moveRow = function(num)
    local move = MOVES[num]
    return { target = move.target, effect = move.effect or 0, name = move.name, priority = 0 }
  end,
  partner = function() return mate.mon.hp > 0 and mate or nil end,
  foes = function() return { left, right } end,
  speed = function(_, b) return b.speed end,
  finish = function(_, user, target)
    for slot, num in ipairs(user.mon.moves) do
      if damage(nil, user, target, num) >= target.mon.hp then return slot end
    end
  end,
}
local function first(num, target) return { user = mate, num = num, target = target } end
local function adjusted(num, target, other)
  me.mon = { hp = 100, moves = { num } }
  local scores = { 100, 0, 0, 0 }
  Teamwork.adjust(env, {}, me, target, scores, other)
  return scores[1]
end

lives(100, 100, 200)
check(adjusted(2, left) == 100, "Earthquake that takes less from the partner")
lives(100, 100, 90)
check(adjusted(2, left) == Teamwork.BAD, "not when it knocks it out")
lives(200, 200, 150)
check(adjusted(2, left) == Teamwork.BAD, "nor when it takes more from it than from the two")
lives(200, 200, 0)
check(adjusted(2, left) == 100, "alone it does as it likes")

lives(100, 100)
check(adjusted(4, left, first(3, 0)) == 0, "one status is enough for a Pokemon")
check(adjusted(4, right, first(3, 0)) == 100, "the other one is free")
check(adjusted(6, left, first(5)) == 0 and adjusted(7, left, first(7)) == 0, "one weather, one screen")
check(adjusted(9, left, first(9)) == 0, "Trick Room twice would undo it")
check(adjusted(8, left, first(8)) == 100 and adjusted(1, left, first(1, 0)) == 100,
  "each protects itself, and both attack")

local function joins(target, other)
  me.mon = { hp = 100, moves = { 1 } }
  return Teamwork.join(env, {}, me, target, { 100, 0, 0, 0 }, nil, other)
end
check(joins(left, first(1, 0)) == 1, "60 and 60 take one of 100")
check(joins(right, first(1, 0)) == nil and joins(left, nil) == nil, "only on the first one's target")
check(joins(right, first(10, 0)) == 1, "a move at both opens either")
lives(130, 100)
check(joins(left, first(1, 0)) == nil, "not when the two fall short")
lives(50, 100)
check(joins(left, first(1, 0)) == nil, "nor when the first is enough")

local function left_(other, score)
  local list = { { target = left, score = 100 }, { target = right, score = score or 100 } }
  return #Teamwork.leave(env, {}, me, list, other)
end
check(left_(first(1, 0)) == 1, "one the first knocks out is left to it")
check(left_(first(1, 0), 80) == 2, "unless there is nothing useful for the other")
check(left_(nil) == 2 and left_(first(1, 2)) == 2, "or nobody takes it")
mate.speed = 40
check(left_(first(1, 0)) == 2, "or it would move before the first")

-- What the partner answered, through the choice's own wrap.
local st = { double = true, turn = 4, battlers = { [0] = left, [1] = mate, [2] = right, [3] = me } }
local seen
local spy = setmetatable({ adjust = function(_, _, _, _, _, f) seen = f end }, { __index = Teamwork })
local act = { kind = "move", move = 1, slot = 1, target = 2, battler = 1 }
local Ai = { chooseAction = function() return act end }
DoubleChoice.install(Ai, function() return false end, { brain = function() return false end })
Ai.chooseAction(st, 1)
local team = DoubleChoice.teams(spy, env, function() return true end)
team(st, 3).adjust(st, me, left, {})
check(seen and seen.user == mate and seen.num == 1 and seen.target == 2, "the second knows the first's move")
st.turn = 5
seen = nil
team(st, 3).adjust(st, me, left, {})
check(seen == nil, "never last turn's")
local function never() return false end
check(DoubleChoice.teams(spy, env, never)(st, 3) == nil, "under SHARP each foe plays alone")

-- The player's ally, who knows what the player chose.
local choice = { kind = "move", move = 3, target = 1 }
local beside = DoubleChoice.teams(spy, env, never, function() return choice end)
beside(st, 2).adjust(st, right, mate, {})
check(seen and seen.user == left and seen.num == 3 and seen.target == 1, "the ally goes with the player's choice")
choice = { kind = "bag" }
beside(st, 2).adjust(st, right, mate, {})
check(seen == nil, "an item says nothing")
st._advActs[2] = { turn = 5, act = act }
team(st, 3).adjust(st, me, left, {})
check(seen == nil, "and no foe knows what the ally does")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
