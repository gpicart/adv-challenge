-- DIFFICULTY for the Gen 3 games (docs/dev/challenge-plan.md, "Difficulty",
-- PR 7): the rules a boss's team is trained by.  The teams themselves (who
-- brings what) are src/Teams.lua's; this file only trains them.
--
--   NORMAL  the ROM's teams, untouched.
--   HARD    a boss's Pokemon get a share of the full spread that grows
--           with the player's badges (Crystal's rule): a third with none or
--           one, two thirds with two, all of it from three on.  Their IVs go
--           up towards 31 by the same share, and they get a nature that
--           fits the spread.
--   ULTRA   the whole spread, IVs 31 and a fitting nature from the first
--           boss.
--
-- The spread is always legal (Gen 3's own rule): 510 in all, 252 a stat,
-- never 252 in all six.  Without a written spread a Pokemon gets 252 in the
-- side it attacks with, 252 in Speed when it is fast or in HP when it is
-- not, and the six left over; a slow wall with little attack gets HP and
-- its better defence.
--
-- The nature is a personality: Gen 3 reads the nature as personality mod
-- 25, the gender from its low byte and the ability slot from its low bit.
-- The new personality keeps the low byte (so the gender and the ability
-- stay the ROM's) and changes the high bytes until the nature is the one
-- wanted.  A written ability moves only the low bit, to its slot: the
-- ability stays a slot, as in the games, so a Pokemon that evolves later
-- (LEVEL SCALING) keeps the same slot of its new species.
--
-- Pure Lua: no engine module.  Everything the game knows comes in `env`.
-- Nothing is stored: every number is worked out when the team is built,
-- so the option can change in the middle of a game.
local Difficulty = {}

Difficulty.NORMAL, Difficulty.HARD, Difficulty.ULTRA = "normal", "hard", "ultra"
Difficulty.ORDER = { Difficulty.NORMAL, Difficulty.HARD, Difficulty.ULTRA }
Difficulty.DEFAULT = Difficulty.NORMAL

local RANK = {}
for i, id in ipairs(Difficulty.ORDER) do RANK[id] = i end

function Difficulty.normalize(value)
  if RANK[value] then return value end
  return Difficulty.DEFAULT
end

-- Hard or Ultra.
function Difficulty.raised(value)
  return Difficulty.normalize(value) ~= Difficulty.NORMAL
end

-- ------------------------------------------------------------ the share

-- The share of the full spread, in thirds: 0 on Normal, 3 on Ultra; on
-- Hard by the player's badges.
Difficulty.HARD_SHARES = { [0] = 1, [1] = 1, [2] = 2 }

function Difficulty.share(difficulty, badges)
  difficulty = Difficulty.normalize(difficulty)
  if difficulty == Difficulty.ULTRA then return 3 end
  if difficulty == Difficulty.HARD then
    local n = math.max(0, math.floor(tonumber(badges) or 0))
    return Difficulty.HARD_SHARES[n] or 3
  end
  return 0
end

-- An ordinary trainer's share, from the first badge: on Hard a third up to
-- three badges, two thirds with four or five, all of it from six on.
Difficulty.ORDINARY_HARD_SHARES = { [0] = 1, [1] = 1, [2] = 1, [3] = 1, [4] = 2, [5] = 2 }

function Difficulty.ordinaryShare(difficulty, badges)
  if Difficulty.normalize(difficulty) ~= Difficulty.HARD then return Difficulty.share(difficulty, badges) end
  return Difficulty.ORDINARY_HARD_SHARES[math.max(0, math.floor(tonumber(badges) or 0))] or 3
end

-- ------------------------------------------------------------ the spread

Difficulty.MAX_EV, Difficulty.TOTAL_EV = 252, 510
-- The engine's keys for the six stats (party rows' `evs` and `ivs`, and
-- the species' base stats).
Difficulty.STATS = { "hp", "atk", "def", "spe", "spa", "spd" }
-- Base Speed from which the second 252 goes to Speed rather than HP.
Difficulty.FAST = 80
-- A wall: its better attack below this, its better defence at least WALL_DEFENCE.
Difficulty.WALL_ATTACK, Difficulty.WALL_DEFENCE = 70, 90

-- The side a Pokemon attacks with: "atk" or "spa".  Its damaging moves vote
-- by category (`categoryOf(move)` answers "physical", "special" or
-- "status", or nil for a move it does not know); a tie, or no damaging
-- move, goes to the higher base stat.
function Difficulty.side(moves, base, categoryOf)
  local physical, special = 0, 0
  for _, move in ipairs(moves or {}) do
    local cat = categoryOf and categoryOf(move)
    if cat == "physical" then physical = physical + 1
    elseif cat == "special" then special = special + 1 end
  end
  if physical > special then return "atk" end
  if special > physical then return "spa" end
  base = base or {}
  if (base.spa or 0) > (base.atk or 0) then return "spa" end
  return "atk"
end

-- The full spread for one Pokemon (six keys, 510 in all) and its stats in
-- the order they keep their EVs, the biggest first.
function Difficulty.fullSpread(base, side)
  base = base or {}
  side = (side == "spa") and "spa" or "atk"
  local spread = {}
  for _, key in ipairs(Difficulty.STATS) do spread[key] = 0 end
  local offence = math.max(base.atk or 0, base.spa or 0)
  local bulk = ((base.def or 0) >= (base.spd or 0)) and "def" or "spd"
  local first
  if offence < Difficulty.WALL_ATTACK and (base[bulk] or 0) >= Difficulty.WALL_DEFENCE then
    first = { "hp", bulk, side }
  elseif (base.spe or 0) >= Difficulty.FAST then
    first = { side, "spe", "hp" }
  else
    first = { side, "hp", bulk }
  end
  spread[first[1]] = Difficulty.MAX_EV
  spread[first[2]] = Difficulty.MAX_EV
  spread[first[3]] = Difficulty.TOTAL_EV - 2 * Difficulty.MAX_EV
  return spread, first
end

-- A written spread (a team row's `evs`): six keys, each 0..252, and its
-- stats in the order they keep their EVs, the biggest first.
function Difficulty.ownSpread(evs)
  local spread, first = {}, {}
  for _, key in ipairs(Difficulty.STATS) do
    spread[key] = math.max(0, math.min(Difficulty.MAX_EV, math.floor(tonumber(evs[key]) or 0)))
    if spread[key] > 0 then first[#first + 1] = key end
  end
  table.sort(first, function(a, b)
    if spread[a] ~= spread[b] then return spread[a] > spread[b] end
    return a < b
  end)
  return spread, first
end

-- The spread at a share (thirds of it), cut to the legal total keeping the
-- stats in `first` order.
function Difficulty.atShare(spread, share, first)
  local out = {}
  for _, key in ipairs(Difficulty.STATS) do
    out[key] = math.floor((spread[key] or 0) * share / 3)
  end
  return Difficulty.legal(out, first)
end

-- Makes a spread legal (in place): each stat 0..252, 510 in all, the stats
-- in `first` keeping theirs before the rest.
function Difficulty.legal(evs, first)
  local order, seen = {}, {}
  for _, key in ipairs(first or {}) do
    if not seen[key] then order[#order + 1] = key; seen[key] = true end
  end
  for _, key in ipairs(Difficulty.STATS) do
    if not seen[key] then order[#order + 1] = key; seen[key] = true end
  end
  local left = Difficulty.TOTAL_EV
  for _, key in ipairs(order) do
    local v = math.max(0, math.min(Difficulty.MAX_EV, math.floor(tonumber(evs[key]) or 0)))
    v = math.min(v, left)
    evs[key] = v
    left = left - v
  end
  return evs
end

-- What is wrong with a spread, or nil when it is legal.
function Difficulty.evProblem(evs)
  if type(evs) ~= "table" then return "no EVs" end
  local total = 0
  for _, key in ipairs(Difficulty.STATS) do
    local v = tonumber(evs[key]) or 0
    if v < 0 or v > Difficulty.MAX_EV or v % 1 ~= 0 then
      return ("%s EVs %s"):format(key, tostring(evs[key]))
    end
    total = total + v
  end
  if total > Difficulty.TOTAL_EV then return ("%d EVs in all"):format(total) end
  return nil
end

-- ------------------------------------------------------------ the IVs

Difficulty.MAX_IV = 31

-- A Pokemon's IVs (a new table) raised by the share: every stat towards
-- 31, never down.  `ivs` is the row's table, or nil with `iv` for all six.
function Difficulty.raiseIvs(ivs, iv, share)
  local out = {}
  for _, key in ipairs(Difficulty.STATS) do
    local from = tonumber(type(ivs) == "table" and ivs[key]) or tonumber(iv) or 0
    from = math.max(0, math.min(Difficulty.MAX_IV, math.floor(from)))
    local to = from + math.floor((Difficulty.MAX_IV - from) * (share or 0) / 3)
    out[key] = math.max(from, math.min(Difficulty.MAX_IV, to))
  end
  return out
end

-- ------------------------------------------------------------ the nature

-- Gen 3's natures: id = 5 * (raised - 1) + (lowered - 1), the stats in
-- this order; raised == lowered is a neutral one.
Difficulty.NATURE_STATS = { "atk", "def", "spe", "spa", "spd" }
Difficulty.NATURES = {
  [0] = "HARDY", "LONELY", "BRAVE", "ADAMANT", "NAUGHTY",
  "BOLD", "DOCILE", "RELAXED", "IMPISH", "LAX",
  "TIMID", "HASTY", "SERIOUS", "JOLLY", "NAIVE",
  "MODEST", "MILD", "QUIET", "BASHFUL", "RASH",
  "CALM", "GENTLE", "SASSY", "CAREFUL", "QUIRKY",
}
local NATURE_INDEX = {}
for i, key in ipairs(Difficulty.NATURE_STATS) do NATURE_INDEX[key] = i - 1 end
local NATURE_BY_NAME = {}
for id = 0, 24 do NATURE_BY_NAME[Difficulty.NATURES[id]] = id end

function Difficulty.natureId(up, down)
  return 5 * NATURE_INDEX[up] + NATURE_INDEX[down]
end

-- A nature's id from its name ("ADAMANT", "Adamant") or id; nil if unknown.
function Difficulty.natureOf(ref)
  if type(ref) == "number" then return (ref >= 0 and ref <= 24 and ref % 1 == 0) and ref or nil end
  if type(ref) == "string" then return NATURE_BY_NAME[ref:upper()] end
  return nil
end

local OTHER = { atk = "spa", spa = "atk" }

-- The nature that fits a spread (Crystal's rule):
--   * fast (252 in Speed): Speed up, the other attack down (Jolly, Timid);
--   * a wall (252 in HP and a defence, less in its attack): that defence
--     up, the other attack down (Impish, Bold, Careful, Calm);
--   * else its attack up, the other down (Adamant, Modest).
function Difficulty.natureFor(side, spread)
  side = OTHER[side] and side or "atk"
  local down = OTHER[side]
  spread = spread or {}
  local function full(key) return (spread[key] or 0) >= Difficulty.MAX_EV end
  if full("spe") then return Difficulty.natureId("spe", down) end
  if full("hp") and not full(side) then
    local bulk = (spread.def or 0) >= (spread.spd or 0) and "def" or "spd"
    if full(bulk) then return Difficulty.natureId(bulk, down) end
  end
  return Difficulty.natureId(side, down)
end

local TWO32 = 4294967296

-- A personality with the nature `nature` that keeps `personality`'s low
-- byte (gender, ability slot).  Adding 256 moves the nature by 6 (mod 25),
-- so one of the next 25 steps has it; `avoid(p)` (a shiny check) skips a
-- step.  `slot` (0 or 1, optional) first sets the low bit, the ability
-- slot, moving the low byte by one at most.
function Difficulty.personalityFor(personality, nature, avoid, slot)
  personality = math.floor(tonumber(personality) or 0) % TWO32
  if (slot == 0 or slot == 1) and personality % 2 ~= slot then
    personality = personality + ((personality % 2 == 0) and 1 or -1)
  end
  for k = 0, 24 + 25 * 4 do
    local p = (personality + 256 * k) % TWO32
    if p % 25 == nature and not (avoid and avoid(p)) then return p end
  end
  return personality
end

-- ------------------------------------------------------------ the team

-- Trains a boss's team (party rows with names, as Gen3Compat.partyNames
-- gives them, in place) for the difficulty.  Each Pokemon gets:
--   * EVs: its row's written spread or the full one, at the share;
--   * IVs: raised by the share (31 on Ultra);
--   * a nature: its row's, else one that fits the spread.
--   env.difficulty, env.badges
--   env.base(species)          its base stats (hp, atk, def, spe, spa, spd)
--   env.moves(mon)             its move list as the battle will have it
--   env.categoryOf(move)       "physical", "special", "status" or nil
--   env.shiny(mon, p)          optional: would personality p be shiny?
--   env.random32()             optional: a personality for a row with none
--   env.abilitySlot(mon)       optional: 0 or 1, the written ability's slot
-- A row Teams.lua wrote carries `adv_row` (its `evs`, `nature`, `ability`).
-- Returns how many Pokemon were trained.
function Difficulty.trainTeam(party, env)
  if type(party) ~= "table" or #party == 0 then return 0 end
  local share = Difficulty.share(env.difficulty, env.badges)
  if share <= 0 then return 0 end
  local n = 0
  for _, mon in ipairs(party) do
    if type(mon) == "table" and not mon.isEgg then
      local base = env.base(mon.species) or {}
      local side = Difficulty.side(env.moves(mon), base, env.categoryOf)
      local row = type(mon.adv_row) == "table" and mon.adv_row or {}
      local full, first
      if type(row.evs) == "table" then
        full, first = Difficulty.ownSpread(row.evs)
      else
        full, first = Difficulty.fullSpread(base, side)
      end
      mon.evs = Difficulty.atShare(full, share, first)
      mon.ivs = Difficulty.raiseIvs(mon.ivs, mon.iv, share)
      mon.iv = nil
      local nature = Difficulty.natureOf(row.nature) or Difficulty.natureFor(side, full)
      -- Emerald's single battles leave it to the battle (a random one):
      -- rolled here instead, so the nature can be set.
      if mon.personality == nil and env.random32 then mon.personality = env.random32() end
      mon.personality = Difficulty.personalityFor(mon.personality, nature,
        env.shiny and function(p) return env.shiny(mon, p) end,
        env.abilitySlot and env.abilitySlot(mon))
      mon.nature = nil
      mon.adv_difficulty = Difficulty.normalize(env.difficulty)
      n = n + 1
    end
  end
  return n
end

return Difficulty
