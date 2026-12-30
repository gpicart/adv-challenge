-- adv_moves' new moves in a boss's set on HARD and ULTRA
-- (docs/dev/challenge-plan.md, "New moves"; gpicart approved the teams it
-- makes as tables, 2026-12-24).  The written set stays, and each new move
-- the Pokemon may have at that fight (src/Known.lua) goes in
--   1. for a status move, when the species is one of Upgrade.STATUS;
--   2. for an attack of its own type that is clearly weaker;
--   3. for a move that does little, or the weakest attack, when it brings
--      a type the set has none of.
-- Where 2 or 3 put one in and the Pokemon may have a plain older attack of that
-- type clearly worth more, that one goes in: Shadow Ball, not Hex.
-- Without adv_moves nothing changes.
--
-- With `env.all` 2 and 3 take any move it may have, not only the new ones: for
-- a team LEVEL SCALING raised past what its written moves are for.
--
-- Pure Lua: `env.data` is src/shared/GameData.lua's table (or a test's),
-- `env.badges` the player's badges.
local Known = require((...):gsub("Upgrade$", "Known"))
local NewMoves = require((...):gsub("Upgrade$", "NewMoves"))
local Sets = require((...):gsub("Upgrade$", "Sets"))

local Upgrade = {}

local function set(words)
  local out = {}
  for word in words:gmatch("%S+") do out[word] = true end
  return out
end

-- How much more a new move must be worth than what it takes the place of:
-- of the same type, and of a new one.  A move that does little counts as
-- FILLER_WORTH.
Upgrade.STRONGER, Upgrade.NEW_TYPE, Upgrade.FILLER_WORTH = 1.15, 1.3, 30
-- And an older attack than the new one it goes in for: below it the new one's
-- effect (Scald's burn, Flame Charge's speed) is worth the difference.
Upgrade.OLDER = 1.2
-- Types added to a set, at most.
Upgrade.MOST_TYPES = 2
-- What healing by an old attack adds to it.
Upgrade.FACTOR = { GIGA_DRAIN = 1.35 }

-- Eruption and Water Spout: weak once hurt.
Upgrade.BY_HEALTH = 190

-- New moves that never go in on their own: they need a plan, or switch out.
Upgrade.SKIP = set("PHANTOMFORCE GYRO_BALL ACROBATICS U_TURN VOLT_SWITCH FOUL_PLAY GIGA_IMPACT")

-- Attacks the Pokemon has for more than their power: they stay.
Upgrade.KEEP = set([[
  FAKE_OUT QUICK_ATTACK MACH_PUNCH EXTREMESPEED RAPID_SPIN EXPLOSION SELFDESTRUCT HYPER_BEAM
  KNOCK_OFF PURSUIT COUNTER MIRROR_COAT FOCUS_PUNCH DREAM_EATER SOLARBEAM ROLLOUT WATER_SPOUT
  SEISMIC_TOSS NIGHT_SHADE FISSURE SHEER_COLD GUILLOTINE REVERSAL FLAIL ENDEAVOR FUTURE_SIGHT
  PAY_DAY TRI_ATTACK
]])

-- And those written for what they hit, which `env.all` leaves alone too.
Upgrade.COVERAGE = set("DIG")
-- Nearly everyone can learn it: `env.all` never puts it in, or all bosses would
-- have the same attack.
Upgrade.COMMON = set("SEISMIC_TOSS")

-- Status moves that do little: they go first.
Upgrade.FILLER = set([[
  HOWL LEER GROWL TAIL_WHIP HARDEN SAND_ATTACK SMOKESCREEN FOCUS_ENERGY SUPERSONIC SCREECH
  SCARY_FACE SWAGGER ROAR DOUBLE_TEAM MINIMIZE SPITE GRUDGE TORMENT WITHDRAW COTTON_SPORE
  FEATHERDANCE FAKE_TEARS METAL_SOUND ATTRACT SAFEGUARD TICKLE KINESIS DISABLE SNATCH SKILL_SWAP
  POISON_GAS POISONPOWDER FORESIGHT MEDITATE AGILITY MEAN_LOOK SPIDER_WEB REFRESH LICK BARRIER
  ACID_ARMOR CHARM WHIRLWIND BLOCK MIST DEFENSE_CURL MUD_SPORT WATER_SPORT TEETER_DANCE LOCK_ON
]])

-- New status moves, who uses them, and what each goes in for: the first of
-- the list the Pokemon has.
Upgrade.STATUS = {
  { move = "NASTY_PLOT", who = set("HOUNDOOM NINETALES MISDREAVUS JYNX SLOWKING PERSIAN HYPNO SHIFTRY GENGAR"),
    instead = { "CALM_MIND", "ROAR", "HOWL", "FAKE_TEARS", "ATTRACT", "MEAN_LOOK", "TORMENT", "SWAGGER",
      "QUICK_ATTACK" } },
  { move = "SHELL_SMASH", who = set("CLOYSTER OMASTAR"), instead = { "SUPERSONIC", "PROTECT", "WITHDRAW" } },
  { move = "ROOST", who = set("SKARMORY ALTARIA XATU PIDGEOT PELIPPER NOCTOWL TROPIUS"),
    instead = { "PROTECT", "REST", "SAFEGUARD", "REFRESH", "FEATHERDANCE", "WHIRLWIND", "SUPERSONIC" } },
  { move = "TOXIC_SPIKES", who = set("FORRETRESS TENTACRUEL QWILFISH"),
    instead = { "PROTECT", "SPIDER_WEB", "SUPERSONIC" } },
}

local function slotOf(moves, wanted)
  for i, move in ipairs(moves) do
    if move == wanted then return i end
  end
end

-- The moves in `can` a rule may put in, and the older ones, each by name.
local function byAge(can, all)
  local new, old = {}, {}
  for move in pairs(can) do
    if NewMoves.IS[move] then
      new[#new + 1] = move
    elseif not Upgrade.COMMON[move] then
      local list = all and new or old
      list[#list + 1] = move
    end
  end
  table.sort(new)
  table.sort(old)
  return new, old
end

-- What the rule asks about one Pokemon's moves.
local function judge(mon, env)
  local data = env.data
  local J = { data = data, all = env.all, placed = {} } -- placed: the attacks the rule put in, which stay
  local setsEnv = { move = data.move, types = data.types, base = data.base, categoryOf = data.categoryOf }
  function J.type(move) return (data.move(move) or {}).type end
  function J.attack(move) return ((data.move(move) or {}).power or 0) > 0 end
  function J.worth(move)
    if Upgrade.SKIP[move] then return 0 end
    return Sets.worth(mon, move, setsEnv) * (Upgrade.FACTOR[move] or 1)
  end
  -- The new move worth most among those `fits(type)` is true for.
  function J.best(moves, fits)
    local best, worth = nil, 0
    for _, move in ipairs(J.new) do
      if J.attack(move) and fits(J.type(move)) and not slotOf(moves, move) then
        local value = J.worth(move)
        if value > worth then best, worth = move, value end
      end
    end
    return best, worth
  end
  J.can = Known.of(mon, env)
  J.new, J.old = byAge(J.can, env.all)
  return J
end

-- An older attack that can go in for `new`: same type and side, no drawback.
local function plain(move, new, J)
  local effect = (J.data.move(move) or {}).effect
  return J.attack(move) and J.type(move) == J.type(new) and J.data.categoryOf(move) == J.data.categoryOf(new)
    and not Sets.FACTOR[effect] and effect ~= Upgrade.BY_HEALTH
end

-- Puts `new` in, or the best of those older ones when it is clearly better.
-- A new move worth more than its power (it strikes first, it heals) stays.
local function place(moves, slot, new, J)
  local best, worth = new, J.worth(new) * Upgrade.OLDER
  if (NewMoves.FACTOR[new] or 1) <= 1 then
    for _, move in ipairs(J.old) do
      if plain(move, new, J) and not slotOf(moves, move) and J.worth(move) > worth then
        best, worth = move, J.worth(move)
      end
    end
  end
  moves[slot], J.placed[best] = best, true
end

local function status(mon, moves, J)
  for _, row in ipairs(Upgrade.STATUS) do
    if row.who[mon.species] and J.can[row.move] and not slotOf(moves, row.move) then
      for _, old in ipairs(row.instead) do
        local slot = slotOf(moves, old)
        if slot then moves[slot] = row.move; break end
      end
    end
  end
end

-- May this attack be given up?
local function replaceable(move, J)
  if J.all and Upgrade.COVERAGE[move] then return false end
  return J.attack(move) and not Upgrade.KEEP[move] and not NewMoves.IS[move] and not J.placed[move]
end

-- Has the set, besides `slot`, an attack of that type worth as much?
local function hasTwin(moves, slot, kind, worth, J)
  for i, move in ipairs(moves) do
    if i ~= slot and J.attack(move) and J.type(move) == kind and J.worth(move) >= worth then return true end
  end
  return false
end

local function stronger(moves, J)
  for slot, old in ipairs(moves) do
    if replaceable(old, J) then
      local kind, worth = J.type(old), J.worth(old)
      local best, value = J.best(moves, function(type) return type == kind end)
      if best and worth > 0 and value >= Upgrade.STRONGER * worth and not hasTwin(moves, slot, kind, value, J) then
        place(moves, slot, best, J)
      end
    end
  end
end

-- The slot to give up for a new type, and what it is worth.
local function leastSlot(moves, J)
  for slot, move in ipairs(moves) do
    if Upgrade.FILLER[move] and not (move == "DEFENSE_CURL" and slotOf(moves, "ROLLOUT")) then
      return slot, Upgrade.FILLER_WORTH
    end
  end
  local least, worth
  for slot, move in ipairs(moves) do
    local value = replaceable(move, J) and J.worth(move) or 0
    if value > 0 and (not worth or value < worth) then least, worth = slot, value end
  end
  return least, worth
end

local function newTypes(moves, J)
  for _ = 1, Upgrade.MOST_TYPES do
    local slot, worth = leastSlot(moves, J)
    if not slot then return end
    local have = {}
    for _, move in ipairs(moves) do
      if J.attack(move) then have[J.type(move)] = true end
    end
    local best, value = J.best(moves, function(type) return not have[type] end)
    if not best or value < Upgrade.NEW_TYPE * worth then return end
    place(moves, slot, best, J)
  end
end

-- The set of a Pokemon ({ species, level }) with the new moves in: a new
-- list, or the same one when there is none for it.
function Upgrade.moves(mon, moves, env)
  local J = judge(mon, env)
  if #J.new == 0 then return moves end
  local out = {}
  for i, move in ipairs(moves) do out[i] = move end
  status(mon, out, J)
  stronger(out, J)
  newTypes(out, J)
  return out
end

-- The same for a whole team (party rows with names), in place.
function Upgrade.team(party, env)
  for _, mon in ipairs(party) do
    local was = env.data.moves(mon)
    local now = Upgrade.moves(mon, was, env)
    if now ~= was then mon.moves, mon.moveIds = now, nil end
  end
end

return Upgrade
