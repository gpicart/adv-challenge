-- Moves that would do nothing now (docs/dev/challenge-plan.md, "AI").
--
-- The game's scripts only check some of the reasons a status move fails.
-- They mark the others as normal, so a trainer uses Yawn on a drowsy
-- Pokemon, Taunt on a taunted one, a second Wish, Toxic on a Substitute...
-- On IMPROVED and SHARP, in single battles, a move that is sure to fail
-- scores 0, by what the trainer can see: the field, its own Pokemon, and
-- the moves the player's Pokemon has used.
--
-- Protect, Detect and Endure can work, but they only pass the turn.  They
-- score 0 right after one that worked (half of them fail, then more), and
-- Protect and Detect lose 10, what the scripts take off a bad move, when
-- the turn they pass brings nothing (Spent.turnPays).
local Spent = {}

local E = {
  SLEEP = 1, CONVERSION = 30, TOXIC = 33, LIGHT_SCREEN = 35, MIST = 46, CONFUSE = 49, REFLECT = 65,
  POISON = 66, PARALYZE = 67, MIMIC = 82, LEECH_SEED = 84, DISABLE = 86, CONVERSION_2 = 93, SKETCH = 95,
  SPITE = 100, PROTECT = 111, ENDURE = 116, SWAGGER = 118, SAFEGUARD = 124, FUTURE_SIGHT = 148,
  SPIT_UP = 161, SWALLOW = 162, FLATTER = 166, WILL_O_WISP = 167, TAUNT = 175, WISH = 179,
  INGRAIN = 181, YAWN = 187, IMPRISON = 192, TICKLE = 205, CAMOUFLAGE = 213,
}
Spent.EFFECT = E
Spent.BAD = 10
Spent.stats = { spent = 0, stalls = 0 }

function Spent.resetStats() Spent.stats = { spent = 0, stalls = 0 } end

local function turns(value) return (tonumber(value) or 0) > 0 end

local function pending(side, id)
  for _, token in ipairs(side and side.tokens or {}) do
    if token.id == id then return true end
  end
  return false
end

local function hasType(b, t) return b.type1 == t or b.type2 == t end

-- No move of its own has a type it lacks.
local function nothingToConvert(env, _, user)
  for _, num in ipairs(env.moves(user)) do
    if not hasType(user, env.type(num)) then return false end
  end
  return true
end

-- None of its moves is one the player's Pokemon has used.
local function nothingShared(env, st, user, target)
  local own = {}
  for _, num in ipairs(env.moves(user)) do own[num] = true end
  for _, num in ipairs(env.shownMoves(st, target)) do
    if own[num] then return false end
  end
  return true
end

local function noStockpile(_, _, user) return not turns(user.expStockpile) end

local function noLastMove(env, _, _, target) return env.lastMove(target) == 0 end

-- Effect -> function(env, st, user, target): is the move sure to fail?
local RULES = {
  [E.YAWN] = function(env, _, _, target) return turns(target.expYawnTurns) or env.status(target) end,
  [E.TAUNT] = function(_, _, _, target) return turns(target.expTauntedTurns) end,
  [E.WISH] = function(env, st, user) return pending(env.sides.own(st, user), "EXP_WISH") end,
  [E.FUTURE_SIGHT] = function(env, st, user)
    return pending(env.sides.other(st, user), "EXP_FUTURE_SIGHT")
  end,
  [E.REFLECT] = function(env, st, user) return turns(env.sides.own(st, user).expReflectTurns) end,
  [E.LIGHT_SCREEN] = function(env, st, user) return turns(env.sides.own(st, user).expLightScreenTurns) end,
  [E.SAFEGUARD] = function(env, st, user) return turns(env.sides.own(st, user).expSafeguardTurns) end,
  [E.MIST] = function(env, st, user) return turns(env.sides.own(st, user).expMistTurns) end,
  [E.INGRAIN] = function(_, _, user) return user.rooted or user.expIngrain or false end,
  [E.CAMOUFLAGE] = function(env, st, user) return hasType(user, env.terrainType(st)) end,
  [E.CONVERSION] = nothingToConvert,
  [E.CONVERSION_2] = function(_, _, user) return user.expLastHitByType == nil end,
  [E.IMPRISON] = function(env, st, user, target)
    return user.expImprison or nothingShared(env, st, user, target)
  end,
  [E.DISABLE] = function(env, st, user, target)
    return target.expDisabledMove ~= nil or noLastMove(env, st, user, target)
  end,
  [E.SPIT_UP] = noStockpile, [E.SWALLOW] = noStockpile,
  [E.SPITE] = noLastMove, [E.MIMIC] = noLastMove, [E.SKETCH] = noLastMove,
}

-- What a Substitute stops.  Stat drops are 18-24 (one stage) and 58-64 (two).
local BLOCKED = {}
for _, effect in ipairs({ E.SLEEP, E.TOXIC, E.CONFUSE, E.POISON, E.PARALYZE, E.LEECH_SEED, E.SWAGGER,
  E.FLATTER, E.WILL_O_WISP, E.YAWN, E.MIMIC, E.SKETCH, E.TICKLE }) do BLOCKED[effect] = true end
for drop = 18, 24 do BLOCKED[drop], BLOCKED[drop + 40] = true, true end

function Spent.fails(env, st, user, target, effect)
  if BLOCKED[effect] and turns(target.substituteHP) then return true end
  local rule = RULES[effect]
  return rule ~= nil and (rule(env, st, user, target) and true or false)
end

-- Does a turn that only passes help?  The player's Pokemon loses HP or time
-- in it (weather apart: a sixteenth is not worth a turn), or the enemy heals.
function Spent.turnPays(env, st, user, target)
  local status = env.status(target)
  if status == "PSN" or status == "TOX" or status == "BRN" then return true end
  if target.leechSeed or target.cursed or target.expNightmare or target.perishSong then return true end
  if turns(target.expYawnTurns) or turns(target.expTrapTurns) then return true end
  return pending(env.sides.own(st, user), "EXP_WISH") or user.rooted or env.leftovers(user) or false
end

local function stalls(effect) return effect == E.PROTECT or effect == E.ENDURE end

-- One of them worked last turn: the next is a coin toss at best.
local function justStalled(env, user)
  return turns(user.expProtectStreak) and stalls(env.effect(env.lastMove(user)))
end

-- Rescores the enemy's moves (the engine's `scores`, slots 1..4) in place.
function Spent.apply(env, st, user, target, scores, bad)
  if st.double or not target or not target.mon or not user or not user.mon then return end
  for slot = 1, 4 do
    local num = tonumber(user.mon.moves and user.mon.moves[slot]) or 0
    if num ~= 0 and not (bad and bad[slot]) and (scores[slot] or 0) > 0 then
      local effect = env.effect(num)
      if Spent.fails(env, st, user, target, effect) or (stalls(effect) and justStalled(env, user)) then
        scores[slot] = 0
        Spent.stats.spent = Spent.stats.spent + 1
      elseif effect == E.PROTECT and not Spent.turnPays(env, st, user, target) then
        scores[slot] = math.max(0, scores[slot] - Spent.BAD)
        Spent.stats.stalls = Spent.stats.stalls + 1
      end
    end
  end
end

-- What the rules read, on the engine: `note` and `shownMoves` keep and list
-- the moves the player's Pokemon has used (src/Switches.lua).
function Spent.env(note, shownMoves, Sides)
  local Moves = require("src.core.game3.battle.moves")
  local HeldItems = require("src.core.game3.battle.held_items")
  local function row(num)
    local ok, m = pcall(Moves.get, num)
    return ok and m or {}
  end
  return {
    note = note,
    sides = Sides,
    shownMoves = shownMoves,
    effect = function(num) return tonumber(row(num).effect) or 0 end,
    type = function(num) return tonumber(row(num).type) or 0 end,
    moves = function(b)
      local out = {}
      for i = 1, 4 do
        local num = tonumber(b.mon.moves and b.mon.moves[i]) or 0
        if num ~= 0 then out[#out + 1] = num end
      end
      return out
    end,
    lastMove = function(b) return tonumber(b.lastMoveId or b.lastMove) or 0 end,
    status = function(b) return b.status or b.mon.status end,
    leftovers = function(b) return (HeldItems.effectOf(b.item)) == HeldItems.HOLD.LEFTOVERS end,
    terrainType = function(st)
      local Setup = require("src.core.game3.battle.effects.setup")
      local terrain = require("src.core.game3.battle.engine").terrainOf(st)
      return Setup.TERRAIN_TYPE[terrain] or 0
    end,
  }
end

-- Wraps the engine's layer step, as src/Screens.lua does.  `raisedFor` is a
-- function(st) -> true when this battle plays IMPROVED or SHARP.
function Spent.install(ModBattle, raisedFor, env)
  if type(ModBattle) ~= "table" or type(ModBattle.applyLayers) ~= "function" then return false end
  if ModBattle._advChallengeSpent then return true end
  local original = ModBattle.applyLayers
  ModBattle._advChallengeSpent = true
  ModBattle.applyLayers = function(st, b, target, rng, scores, bad)
    original(st, b, target, rng, scores, bad)
    if type(st) ~= "table" or type(scores) ~= "table" or not raisedFor(st) then return end
    pcall(env.note, st)
    local ok, why = pcall(Spent.apply, env, st, b, target, scores, bad)
    if not ok then Spent.lastError = why end
  end
  return true
end

return Spent
