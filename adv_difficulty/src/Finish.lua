-- The knock-out first (docs/dev/challenge-plan.md, "AI").
--
-- The game's scripts add a few points to a knock-out, but they skip fixed
-- damage (Seismic Toss, Sonicboom...) and count moves that do not land this
-- turn (Future Sight, Dig, Focus Punch), and a die roll can still put a
-- status move over it.  On IMPROVED and SHARP, in single battles:
--
--   * a sure knock-out this turn goes first: the lowest roll covers the
--     player's HP, the scripts do not call the move useless, and it hits
--     seven times in ten or more.  Among several, one that strikes first
--     when the user is slower, then the surest, then the one with no cost;
--   * Focus Punch loses 10 (what the scripts take off a bad move) unless the
--     user is behind a Substitute or the player's Pokemon can't act;
--   * an attack that charges in the open (SolarBeam out of the sun, Sky
--     Attack...) loses 10 when another does half its damage at once.
local Finish = {}

local EXPLOSION, BIDE, OHKO, RAZOR_WIND, SKY_ATTACK, RECHARGE = 7, 26, 38, 39, 75, 80
local COUNTER, SNORE, FALSE_SWIPE, PRESENT, MIRROR_COAT, SKULL_BASH = 89, 92, 101, 122, 144, 145
local FUTURE_SIGHT, SOLARBEAM, THUNDER, SEMI_INVULNERABLE, FOCUS_PUNCH = 148, 151, 152, 155, 170
local DREAM_EATER, RAMPAGE, RECOIL, DOUBLE_EDGE, SUPERPOWER, OVERHEAT = 8, 27, 48, 198, 182, 204
local FAKE_OUT = 158

-- Never a sure knock-out this turn.
local NOT_NOW = {
  [EXPLOSION] = true, [BIDE] = true, [OHKO] = true, [COUNTER] = true, [SNORE] = true, [FALSE_SWIPE] = true,
  [PRESENT] = true, [MIRROR_COAT] = true, [FUTURE_SIGHT] = true, [SEMI_INVULNERABLE] = true,
}
local CHARGES = { [RAZOR_WIND] = true, [SKY_ATTACK] = true, [SKULL_BASH] = true, [SOLARBEAM] = true }
-- What a knock-out costs its user.
local COSTS = {
  [RECHARGE] = 3, [RAMPAGE] = 2, [OVERHEAT] = 2, [SUPERPOWER] = 2, [DOUBLE_EDGE] = 1, [RECOIL] = 1,
}

Finish.BAD = 10
Finish.SUREST = 70 -- the least accuracy of a sure knock-out
Finish.USEFUL = 90 -- a score at or under it: the scripts call the move bad
Finish.stats = { first = 0, punches = 0, charges = 0 }

function Finish.resetStats() Finish.stats = { first = 0, punches = 0, charges = 0 } end

local function hp(b) return tonumber(b and b.mon and b.mon.hp) or 0 end
local function subbed(b) return (tonumber(b.substituteHP) or 0) > 0 end

local function charges(env, st, move)
  return CHARGES[move.effect] and not (move.effect == SOLARBEAM and env.weather(st) == "SUN") or false
end

-- Can the player's Pokemon not break a Focus Punch?
local function punchSafe(env, user, target)
  local status = env.status(target)
  return subbed(user) or status == "SLP" or status == "FRZ" or target.expMustRecharge or false
end

local function accuracy(env, st, move)
  if move.effect == THUNDER then
    local weather = env.weather(st)
    if weather == "RAIN" then return 100 elseif weather == "SUN" then return 50 end
  end
  return move.accuracy == 0 and 100 or move.accuracy
end

local function landsNow(env, st, user, target, move)
  if NOT_NOW[move.effect] or charges(env, st, move) or env.notNow(move, target) then return false end
  if move.effect == FOCUS_PUNCH then return punchSafe(env, user, target) end
  if move.effect == DREAM_EATER then return env.status(target) == "SLP" end
  if move.effect == FAKE_OUT and not env.firstTurn(user) then return false end
  return accuracy(env, st, move) >= Finish.SUREST
end

-- Is knock-out `a` a better pick than `b`?  `slower`: the user moves second.
local function better(a, b, slower)
  if not b then return true end
  if slower and (a.priority > 0) ~= (b.priority > 0) then return a.priority > 0 end
  if a.sure ~= b.sure then return a.sure > b.sure end
  if a.cost ~= b.cost then return a.cost < b.cost end
  return a.score > b.score
end

-- The user's attacks it may choose now: slot, move, damage and score.
local function attacks(env, st, user, target, scores, bad)
  local out = {}
  for slot = 1, 4 do
    local num = tonumber(user.mon.moves and user.mon.moves[slot]) or 0
    if num ~= 0 and not (bad and bad[slot]) then
      local damage = env.damage(st, user, target, num)
      if damage > 0 then
        out[#out + 1] = { slot = slot, move = env.moveRow(num), damage = damage,
          score = tonumber(scores[slot]) or 0 }
      end
    end
  end
  return out
end

-- The slot of the knock-out to take, or nil.
function Finish.pick(env, st, user, target, list)
  if subbed(target) or target.semiInvulnerable then return nil end
  local slower = env.speed(st, user) <= env.speed(st, target)
  local top
  for _, a in ipairs(list) do
    if a.score > Finish.USEFUL and a.damage >= hp(target) and landsNow(env, st, user, target, a.move) then
      a.sure, a.cost, a.priority = accuracy(env, st, a.move), a.move.cost or COSTS[a.move.effect] or 0, a.move.priority
      if better(a, top, slower) then top = a end
    end
  end
  return top and top.slot
end

local function halfOf(list, attack, env, st)
  for _, other in ipairs(list) do
    if other ~= attack and other.score > Finish.USEFUL and not charges(env, st, other.move)
      and other.damage * 2 >= attack.damage then return true end
  end
  return false
end

local function lower(scores, slot, stat)
  scores[slot] = math.max(0, (scores[slot] or 0) - Finish.BAD)
  Finish.stats[stat] = Finish.stats[stat] + 1
end

-- Rescores the enemy's moves (the engine's `scores`, slots 1..4) in place.
function Finish.apply(env, st, user, scores, bad)
  local target = st.player
  if st.double or hp(target) <= 0 or hp(user) <= 0 then return end
  local list = attacks(env, st, user, target, scores, bad)
  local slot = Finish.pick(env, st, user, target, list)
  if slot then
    local top = 0
    for other = 1, 4 do top = math.max(top, tonumber(scores[other]) or 0) end
    scores[slot] = top + 1
    Finish.stats.first = Finish.stats.first + 1
    return
  end
  for _, attack in ipairs(list) do
    if attack.move.effect == FOCUS_PUNCH and not punchSafe(env, user, target) then
      lower(scores, attack.slot, "punches")
    elseif charges(env, st, attack.move) and halfOf(list, attack, env, st) then
      lower(scores, attack.slot, "charges")
    end
  end
end

-- What the rules read, on the engine: `base` is NewMovesAi.env's, and
-- `NewMovesAi` (src/NewMovesAi.lua) knows adv_moves' moves, all of effect 0.
function Finish.env(base, NewMovesAi)
  local Moves = require("src.core.game3.battle.moves")
  local env = setmetatable({}, { __index = base })
  function env.moveRow(num)
    local ok, row = pcall(Moves.get, num)
    row = ok and row or {}
    local name = env.move(num)
    return { name = name, cost = NewMovesAi.cost(name), effect = tonumber(row.effect) or 0,
      accuracy = tonumber(row.accuracy) or 0, priority = tonumber(row.priority) or 0 }
  end
  function env.notNow(move, target) return NewMovesAi.notNow(env, move.name, target) end
  function env.status(b) return b.status or b.mon.status end
  -- The engine counts it down after the AI has chosen (src/ScriptFixes.lua).
  function env.firstTurn(b) return (tonumber(b.isFirstTurn) or 0) > 1 end
  return env
end

-- Wraps the engine's layer step, as src/Weather.lua does.  `raisedFor` is a
-- function(st) -> true when this battle plays IMPROVED or SHARP.
function Finish.install(ModBattle, raisedFor, env)
  if type(ModBattle) ~= "table" or type(ModBattle.applyLayers) ~= "function" then return false end
  if ModBattle._advChallengeFinish then return true end
  local original = ModBattle.applyLayers
  ModBattle._advChallengeFinish = true
  ModBattle.applyLayers = function(st, b, target, rng, scores, bad)
    original(st, b, target, rng, scores, bad)
    if type(st) ~= "table" or type(scores) ~= "table" or not raisedFor(st) then return end
    local ok, why = pcall(Finish.apply, env, st, b, scores, bad)
    if not ok then Finish.lastError = why end
  end
  return true
end

return Finish
