-- The side a Pokemon attacks with, "atk" or "spa": where its EVs go, which
-- attack its nature lowers (src/Difficulty.lua) and what it holds
-- (src/BossItems.lua).
--
--   1. Its hardest move, when it is clearly its hardest (CLEAR): Torkoal's
--      Overheat, not its Body Slam and Rock Tomb.
--   2. Else its damaging moves vote by category, one each.
--   3. A tie, or no damaging move, goes to the higher base stat.
--
-- How hard a move hits is its power, half as much again when it is of the
-- Pokemon's own type, times the base stat it uses.  A move that raises one
-- attack settles it for the side it raises, if the Pokemon attacks with it.
--
-- Pure Lua.
local Side = {}

-- How many times harder the best move of a side hits than the other's best.
Side.CLEAR = 1.25
Side.OWN_TYPE = 1.5

local function set(...)
  local out = {}
  for _, name in ipairs({ ... }) do out[name] = true end
  return out
end

-- Used once, on the way out: no reason to train for them.
Side.LAST_WORD = set("SELFDESTRUCT", "EXPLOSION")

Side.RAISES = {
  atk = set("SWORDS_DANCE", "DRAGON_DANCE", "BULK_UP", "CURSE", "BELLY_DRUM", "HOWL", "MEDITATE", "SHARPEN",
    "HONE_CLAWS"),
  spa = set("CALM_MIND", "TAIL_GLOW", "NASTY_PLOT", "GROWTH"),
}

local OF_CATEGORY = { physical = "atk", special = "spa" }

local function ownTypes(mon, env)
  local own = {}
  for _, name in ipairs(env.types and env.types(mon.species) or {}) do own[name] = true end
  return own
end

-- The votes and the hardest hit of each side.
local function measure(mon, moves, base, env)
  local votes, best, own = { atk = 0, spa = 0 }, { atk = 0, spa = 0 }, ownTypes(mon, env)
  for _, move in ipairs(moves) do
    local side = OF_CATEGORY[env.categoryOf and env.categoryOf(move)]
    if side then
      votes[side] = votes[side] + 1
      local kind, power = nil, 0
      if env.moveType and not Side.LAST_WORD[move] then kind, power = env.moveType(move) end
      local hit = (power or 0) * (own[kind] and Side.OWN_TYPE or 1) * (base[side] or 0)
      best[side] = math.max(best[side], hit)
    end
  end
  return votes, best
end

-- The side its set-up move raises; nil without one, or with one of each.
local function raised(moves, votes)
  local found = {}
  for _, move in ipairs(moves) do
    for side, names in pairs(Side.RAISES) do
      if names[move] and votes[side] > 0 then found[side] = true end
    end
  end
  if found.atk and found.spa then return nil end
  return found.atk and "atk" or found.spa and "spa" or nil
end

local function higher(values, factor)
  if values.atk > values.spa * factor then return "atk" end
  if values.spa > values.atk * factor then return "spa" end
end

-- `mon`: a party row.
--   env.moves(mon), env.base(species)
--   env.categoryOf(move)   "physical", "special", "status" or nil
--   env.moveType(move)     its type and its power
--   env.types(species)     the species' types
-- Without the last two the moves only vote.
function Side.of(mon, env)
  local moves, base = env.moves(mon) or {}, env.base(mon.species) or {}
  local votes, best = measure(mon, moves, base, env)
  return raised(moves, votes) or higher(best, Side.CLEAR) or higher(votes, 1)
    or ((base.spa or 0) > (base.atk or 0) and "spa" or "atk")
end

return Side
