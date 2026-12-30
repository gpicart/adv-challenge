-- The abilities in front of a trainer's Pokemon
-- (docs/dev/boss-abilities-plan.md).
--
-- **What it knows.**  An ability of the later games (Advance Items) is not
-- known until the battle has shown it: it stopped a move (that mod notes it in
-- `st.advSeen`) or its Pokemon has used one.  Until then the whole choice, the
-- game's scripts and the damage too, is made as if the Pokemon had its
-- ordinary ability.  Those of Gen 3 the AI knows, as in the games.
--
-- **What it does about it.**  On IMPROVED and SHARP a move loses 10, what the
-- scripts take off a bad move, when the ability of its target makes it so:
--
--   Unaware                    a rise of the user's stats, but Speed's
--   Magic Guard                poison, Leech Seed, sandstorm, hail...
--   Quick Feet, Toxic Boost    the status that helps it
--   Infiltrator                a screen, Safeguard, Mist, a Substitute
--   Justified                  a Dark attack that does not knock it out
--
-- And in a double battle an Electric move aimed at one scores 0 when the other
-- one has Lightning Rod, which draws it, and it does nothing to that one.  If
-- it hurts, it stays: an attack is worth more than what would take its place.
--
-- In a double battle each target is judged apart, so what is bad against one
-- of the two can still be chosen for the other.
local FoeAbilities = {}

local E = {
  TOXIC = 33, LIGHT_SCREEN = 35, MIST = 46, REFLECT = 65, POISON = 66, PARALYZE = 67, SUBSTITUTE = 79,
  LEECH_SEED = 84, NIGHTMARE = 107, CURSE = 109, SANDSTORM = 115, SAFEGUARD = 124, BELLY_DRUM = 142, HAIL = 164,
  WILL_O_WISP = 167,
}
local GHOST, ELECTRIC, DARK = 7, 13, 17
local LAST_GEN3 = 77 -- the engine's own abilities; the later ones go from 1001
-- Move targets that go to one Pokemon the user picks.
local PICKED = 0

FoeAbilities.BAD = 10
FoeAbilities.stats = { lowered = 0, drawn = 0, hidden = 0 }

function FoeAbilities.resetStats() FoeAbilities.stats = { lowered = 0, drawn = 0, hidden = 0 } end

local function hp(b) return tonumber(b and b.mon and b.mon.hp) or 0 end

-- ------------------------------------------------------------ what it knows

local function ordinary(b)
  local own = tonumber(b.mon.ability or b.mon.abilityId)
  return own and own <= LAST_GEN3 and own or nil
end

-- Does a battler have an ability of the later games that nobody has seen?
function FoeAbilities.unseen(env, st, b)
  if not b or not b.mon or (tonumber(b.ability) or 0) <= LAST_GEN3 or not ordinary(b) then return false end
  if st.advSeen and st.advSeen[b.mon] then return false end
  return #env.shownMoves(st, b) == 0
end

local function finish(hidden, ok, ...)
  for b, ability in pairs(hidden) do b.ability = ability end
  if not ok then error((...), 0) end
  return ...
end

-- Runs fn(...) with the unseen abilities of those in front of battler `id` as
-- their ordinary ones, and puts them back.
function FoeAbilities.during(env, st, id, fn, ...)
  env.note(st)
  local hidden = {}
  for foe = 1 - id % 2, 3, 2 do
    local b = env.battler(st, foe)
    if FoeAbilities.unseen(env, st, b) then
      hidden[b], b.ability = b.ability, ordinary(b)
      FoeAbilities.stats.hidden = FoeAbilities.stats.hidden + 1
    end
  end
  return finish(hidden, pcall(fn, ...))
end

-- ------------------------------------------------------------ what it does

local function set(...)
  local out = {}
  for _, effect in ipairs({ ... }) do out[effect] = true end
  return out
end

local GUARDED = set(E.TOXIC, E.POISON, E.LEECH_SEED, E.NIGHTMARE, E.SANDSTORM, E.HAIL)
local WALLS = set(E.REFLECT, E.LIGHT_SCREEN, E.SAFEGUARD, E.MIST, E.SUBSTITUTE)
local STATUS = set(E.TOXIC, E.POISON, E.PARALYZE, E.WILL_O_WISP)
local POISONS = set(E.TOXIC, E.POISON)

local function ghost(b) return b.type1 == GHOST or b.type2 == GHOST end

-- Does the effect raise the user's stats, and Speed not among them?
local function raises(env, user, effect)
  if effect == E.BELLY_DRUM then return true end
  local stats = env.rises[effect]
  if not stats or effect == E.CURSE and ghost(user) then return false end
  for _, stat in ipairs(stats) do if stat == "speed" then return false end end
  return true
end

-- Ability -> function(env, x): is the move a bad one against it?  x = { st,
-- user, target, num, effect, type }.
FoeAbilities.RULES = {
  UNAWARE = function(env, x) return raises(env, x.user, x.effect) end,
  MAGIC_GUARD = function(_, x) return GUARDED[x.effect] or x.effect == E.CURSE and ghost(x.user) end,
  QUICK_FEET = function(_, x) return STATUS[x.effect] end,
  TOXIC_BOOST = function(_, x) return POISONS[x.effect] end,
  INFILTRATOR = function(_, x) return WALLS[x.effect] end,
  JUSTIFIED = function(env, x)
    if x.type ~= DARK then return false end
    local damage = env.damage(x.st, x.user, x.target, x.num)
    return damage > 0 and damage < hp(x.target)
  end,
}

-- Does the other one's Lightning Rod draw this move, and take nothing from it?
local function drawn(env, x)
  if not x.st.double or x.type ~= ELECTRIC or x.at ~= PICKED or env.ability(x.target) == "LIGHTNING_ROD" then
    return false
  end
  local mate = env.partner(x.st, x.target)
  return mate ~= nil and env.ability(mate) == "LIGHTNING_ROD" and env.immune(mate, x.type)
end

-- Rescores the enemy's moves (the engine's `scores`, slots 1..4) in place.
function FoeAbilities.apply(env, st, user, target, scores, bad)
  if hp(user) <= 0 or hp(target) <= 0 or user.side == target.side then return end
  local rule, stats = FoeAbilities.RULES[env.ability(target)], FoeAbilities.stats
  for slot = 1, 4 do
    local num = tonumber(user.mon.moves and user.mon.moves[slot]) or 0
    if num ~= 0 and not (bad and bad[slot]) and (scores[slot] or 0) > 0 then
      local row = env.row(num)
      local x = { st = st, user = user, target = target, num = num, effect = row.effect, type = row.type,
        at = row.target }
      if drawn(env, x) then
        scores[slot], stats.drawn = 0, stats.drawn + 1
      elseif rule and rule(env, x) then
        scores[slot], stats.lowered = math.max(0, scores[slot] - FoeAbilities.BAD), stats.lowered + 1
      end
    end
  end
end

-- What the rules read, on the engine: `base` is Weather.env's, `rises` the
-- stats each effect raises (src/SetUps.lua), `Switches` src/Switches.lua.
function FoeAbilities.env(base, rises, Switches)
  local eng, Types = Switches.env(), require("src.core.game3.battle.types")
  return {
    note = Switches.note, shownMoves = Switches.shownMoves, battler = eng.State.battler,
    damage = base.damage, partner = base.partner, rises = rises,
    ability = function(b) return eng.adapter():abilityOf(b) end,
    immune = function(b, kind)
      local _, _, times = Types.typeCalc(kind, b.type1, b.type2)
      return times == 0
    end,
    row = function(num)
      local ok, row = pcall(eng.Moves.get, num)
      row = ok and row or {}
      return { effect = tonumber(row.effect) or 0, type = tonumber(row.type) or 0, target = tonumber(row.target) or 0 }
    end,
  }
end

-- Wraps the engine's layer step, as src/Spent.lua does.  `raisedFor` is a
-- function(st) -> true when this battle plays IMPROVED or SHARP.
function FoeAbilities.install(ModBattle, raisedFor, env)
  if type(ModBattle) ~= "table" or type(ModBattle.applyLayers) ~= "function" then return false end
  if ModBattle._advChallengeFoeAbilities then return true end
  local original = ModBattle.applyLayers
  ModBattle._advChallengeFoeAbilities = true
  ModBattle.applyLayers = function(st, b, target, rng, scores, bad)
    original(st, b, target, rng, scores, bad)
    if type(st) ~= "table" or type(scores) ~= "table" or not raisedFor(st) then return end
    local ok, why = pcall(FoeAbilities.apply, env, st, b, target, scores, bad)
    if not ok then FoeAbilities.lastError = why end
  end
  return true
end

-- Hides what nobody has seen from both moments a trainer decides: its turn,
-- Ai.chooseAction (moves, switches and items; the player's ally's too), and
-- who comes in after a knock-out, Engine.mostSuitableMon.  Goes last, around
-- the wraps of the other rules.
function FoeAbilities.hide(Ai, Engine, raisedFor, env)
  if Ai._advChallengeUnseen then return true end
  Ai._advChallengeUnseen = true
  local choose, suitable = Ai.chooseAction, Engine.mostSuitableMon
  Ai.chooseAction = function(st, id, ...)
    if type(st) ~= "table" or not raisedFor(st) then return choose(st, id, ...) end
    return FoeAbilities.during(env, st, tonumber(id) or 1, choose, st, id, ...)
  end
  Engine.mostSuitableMon = function(st, adapter, side, ...)
    local id = tonumber(side) or type(side) == "table" and side.id or 1
    if type(st) ~= "table" or not raisedFor(st) then return suitable(st, adapter, side, ...) end
    return FoeAbilities.during(env, st, id, suitable, st, adapter, side, ...)
  end
  return true
end

return FoeAbilities
