-- The AI and adv_moves' new moves (docs/dev/challenge-plan.md, "AI").
--
-- The engine gives every new move battle effect 0, so the game's scripts
-- read Shell Smash, Hone Claws and Roost as moves with nothing to judge,
-- and Sucker Punch or Draco Meteor as plain attacks.  On IMPROVED and
-- SHARP:
--
--   * Shell Smash and Hone Claws gain 2 when there is a turn to spend (half
--     the HP or more, no stage of that kind already at +2, and a hit from
--     the player's Pokemon, from each of its two in a double battle, that
--     leaves the user standing after), else they lose 10;
--   * Roost gains 2 under half the HP and loses 10 over 70%;
--   * Sucker Punch loses 10 when the player's Pokemon last used a move that
--     is no attack.
--
-- What Close Combat, Draco Meteor and the like cost their user only counts
-- between two knock-outs (src/Finish.lua): holding them back for an attack
-- three quarters as strong won no more in the simulator.
--
-- Trick Room and Toxic Spikes have their rules in adv_moves.  Without
-- adv_moves no Pokemon knows any of these, and nothing changes.
local NewMovesAi = {}

-- The stat each set-up raises, and how much of the user's HP the player's
-- best hit may take now (Shell Smash drops both defences by one stage).
NewMovesAi.SETUP = {
  SHELL_SMASH = { stats = { "attack", "spAtk" }, risk = 0.6 },
  HONE_CLAWS = { stats = { "attack" }, risk = 0.5 },
}
NewMovesAi.BAD, NewMovesAi.GOOD = 10, 2

NewMovesAi.stats = { setup = 0, lowered = 0 }

function NewMovesAi.resetStats() NewMovesAi.stats = { setup = 0, lowered = 0 } end

local function hp(b) return tonumber(b and b.mon and b.mon.hp) or 0 end
local function maxHp(b) return math.max(1, tonumber(b and b.mon and b.mon.maxHp) or 1) end

local function strongest(env, st, attacker, defender, moves)
  local most = 0
  for _, move in ipairs(moves) do most = math.max(most, env.damage(st, attacker, defender, move)) end
  return most
end

local function setUp(env, st, user, target, rule)
  if hp(user) * 2 < maxHp(user) then return -NewMovesAi.BAD end
  for _, stat in ipairs(rule.stats) do
    if (tonumber(user.stages and user.stages[stat]) or 0) >= 2 then return -NewMovesAi.BAD end
  end
  local hit = 0
  for _, foe in ipairs(env.foes(st, user, target)) do
    hit = hit + strongest(env, st, foe, user, env.threatMoves(st, foe))
  end
  return hit > hp(user) * rule.risk and -NewMovesAi.BAD or NewMovesAi.GOOD
end

local function roost(user)
  local share = hp(user) / maxHp(user)
  if share < 0.5 then return NewMovesAi.GOOD end
  return share > 0.7 and -NewMovesAi.BAD or 0
end

-- Did the player's Pokemon last use a move that is no attack?
function NewMovesAi.passive(env, target)
  local last = env.lastMove(target)
  return last ~= 0 and env.power(last) == 0
end

-- What a move gains or loses, by its engine name.
function NewMovesAi.change(env, st, user, target, num)
  local name = env.move(num)
  if NewMovesAi.SETUP[name] then return setUp(env, st, user, target, NewMovesAi.SETUP[name]) end
  if name == "ROOST" then return roost(user) end
  if name == "SUCKER_PUNCH" then return NewMovesAi.passive(env, target) and -NewMovesAi.BAD or 0 end
  return 0
end

-- Rescores the enemy's moves (the engine's `scores`, slots 1..4) in place.
function NewMovesAi.apply(env, st, user, target, scores, bad)
  if hp(target) <= 0 or hp(user) <= 0 then return end
  for slot = 1, 4 do
    local num = tonumber(user.mon.moves and user.mon.moves[slot]) or 0
    if num ~= 0 and not (bad and bad[slot]) and (scores[slot] or 0) > 0 then
      local change = NewMovesAi.change(env, st, user, target, num)
      scores[slot] = math.max(0, scores[slot] + change)
      if change > 0 then NewMovesAi.stats.setup = NewMovesAi.stats.setup + 1 end
      if change < 0 then NewMovesAi.stats.lowered = NewMovesAi.stats.lowered + 1 end
    end
  end
end

-- For src/Finish.lua: can the move be a sure knock-out this turn, and what
-- it costs its user (Finish's COSTS)?
local COSTS = {
  GIGA_IMPACT = 3, DRACO_METEOR = 2, CLOSE_COMBAT = 2,
  FLARE_BLITZ = 1, BRAVE_BIRD = 1, WAVE_CRASH = 1, WILD_CHARGE = 1,
}
function NewMovesAi.cost(name) return COSTS[name] end
function NewMovesAi.notNow(env, name, target)
  return name == "PHANTOMFORCE" or (name == "SUCKER_PUNCH" and NewMovesAi.passive(env, target))
end

-- What the rules read, on the engine: `base` is Weather.env's.
function NewMovesAi.env(base)
  local Moves = require("src.core.game3.battle.moves")
  local env = setmetatable({}, { __index = base })
  function env.lastMove(b) return tonumber(b.lastMoveId or b.lastMove) or 0 end
  function env.power(num)
    local ok, row = pcall(Moves.get, num)
    return ok and row and tonumber(row.power) or 0
  end
  return env
end

-- Wraps the engine's layer step, as src/Weather.lua does.  `raisedFor` is a
-- function(st) -> true when this battle plays IMPROVED or SHARP.
function NewMovesAi.install(ModBattle, raisedFor, env)
  if type(ModBattle) ~= "table" or type(ModBattle.applyLayers) ~= "function" then return false end
  if ModBattle._advChallengeNewMoves then return true end
  local original = ModBattle.applyLayers
  ModBattle._advChallengeNewMoves = true
  ModBattle.applyLayers = function(st, b, target, rng, scores, bad)
    original(st, b, target, rng, scores, bad)
    if type(st) ~= "table" or type(scores) ~= "table" or not raisedFor(st) then return end
    local ok, why = pcall(NewMovesAi.apply, env, st, b, target, scores, bad)
    if not ok then NewMovesAi.lastError = why end
  end
  return true
end

return NewMovesAi
