-- What a trainer's Pokemon does with an ability of the later games of its own
-- (docs/dev/boss-abilities-plan.md).  On IMPROVED and SHARP:
--
--   Speed Boost   Protect on its first turn, when one in front is faster now
--                 and will not be with the stage it gains
--   Prankster     no status move against a Dark type: it fails
--
-- Regenerator's switch is in src/Switches.lua, and the weathers they gain from
-- in src/Weather.lua.  Two rules were tried and left out, as the simulator
-- showed no gain: raising stats at full HP with Multiscale (the scripts do it
-- enough) and a status before falling with Prankster.
local OwnAbilities = {}

local PROTECT, DARK, PICKED = 111, 17, 0
OwnAbilities.BAD = 10
OwnAbilities.stats = { protects = 0, lowered = 0 }

function OwnAbilities.resetStats()
  OwnAbilities.stats = { protects = 0, lowered = 0 }
end

local function count(stat) OwnAbilities.stats[stat] = OwnAbilities.stats[stat] + 1 end

local function hp(b) return tonumber(b and b.mon and b.mon.hp) or 0 end

-- The slot of a Protect it may use, or nil.  Not one that src/Spent.lua left at
-- 0; the 10 it takes off a turn that brings nothing do not count, as this one
-- brings the stage.
local function protect(env, x)
  for slot = 1, 4 do
    local num = tonumber(x.user.mon.moves and x.user.mon.moves[slot]) or 0
    local score = tonumber(x.scores[slot]) or 0
    if num ~= 0 and not (x.bad and x.bad[slot]) and score > 0
      and env.moveRow(num).effect == PROTECT then return slot end
  end
end

-- Is one in front faster now, and slower than it with one more stage?
local function overtakes(env, st, user, target)
  local own, gained = env.speed(st, user), false
  if own < 0 then return false end -- Trick Room
  for _, foe in ipairs(env.foes(st, user, target)) do
    local theirs = env.speed(st, foe)
    gained = gained or theirs >= own and theirs < own * 1.5
  end
  return gained
end

local RULES = {}

function RULES.SPEED_BOOST(env, x)
  if not env.firstTurn(x.user) or not overtakes(env, x.st, x.user, x.target) then return end
  local slot, top = protect(env, x), 0
  if not slot then return end
  for other = 1, 4 do top = math.max(top, tonumber(x.scores[other]) or 0) end
  x.scores[slot] = top + 1
  count("protects")
end

-- A status move against a Dark type fails with it.
function RULES.PRANKSTER(env, x)
  if x.target.type1 ~= DARK and x.target.type2 ~= DARK then return end
  for slot = 1, 4 do
    local num = tonumber(x.user.mon.moves and x.user.mon.moves[slot]) or 0
    local score = tonumber(x.scores[slot]) or 0
    if num ~= 0 and score > 0 and env.aimedStatus(num) then
      x.scores[slot] = math.max(0, score - OwnAbilities.BAD)
      count("lowered")
    end
  end
end

-- Rescores the user's moves (the engine's `scores`, slots 1..4) in place.
function OwnAbilities.apply(env, st, user, target, scores, bad)
  if hp(user) <= 0 or hp(target) <= 0 or user.side == target.side then return end
  local rule = RULES[env.ability(user)]
  if rule then rule(env, { st = st, user = user, target = target, scores = scores, bad = bad }) end
end

-- What the rules read, on the engine: `base` is Finish.env's.
function OwnAbilities.env(base)
  local Moves = require("src.core.game3.battle.moves")
  local env = setmetatable({}, { __index = base })
  -- Is it a status move aimed at one Pokemon?
  function env.aimedStatus(num)
    local ok, row = pcall(Moves.get, num)
    return ok and row ~= nil and (tonumber(row.power) or 0) == 0 and (tonumber(row.target) or 0) == PICKED
  end
  return env
end

-- Wraps the engine's layer step, as src/Spent.lua does.  `raisedFor` is a
-- function(st) -> true when this battle plays IMPROVED or SHARP.
function OwnAbilities.install(ModBattle, raisedFor, env)
  if type(ModBattle) ~= "table" or type(ModBattle.applyLayers) ~= "function" then return false end
  if ModBattle._advChallengeOwnAbilities then return true end
  local original = ModBattle.applyLayers
  ModBattle._advChallengeOwnAbilities = true
  ModBattle.applyLayers = function(st, b, target, rng, scores, bad)
    original(st, b, target, rng, scores, bad)
    if type(st) ~= "table" or type(scores) ~= "table" or not raisedFor(st) then return end
    local ok, why = pcall(OwnAbilities.apply, env, st, b, target, scores, bad)
    if not ok then OwnAbilities.lastError = why end
  end
  return true
end

return OwnAbilities
