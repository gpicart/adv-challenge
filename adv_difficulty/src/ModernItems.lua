-- Advance Items' things for a boss's Pokemon to hold: which of them suit it,
-- the best first (src/BossItems.lua gives them, from the third badge on).
-- Only the ones the installed version has.
--
-- Pure Lua: `env` as src/BossItems.lua's, and
--   env.team             the party, to know who else brings the sun
--   env.weakTo(species)  { [type] = how many times harder it hits }
--   env.ability(mon)     its ability's name
--   env.move(move)       { type, power, accuracy }
-- Without one of these the items that ask for it are left out.
local ModernItems = {}

ModernItems.BULK, ModernItems.SLOW, ModernItems.FRAIL = 230, 80, 220
ModernItems.INACCURATE = 90   -- Wide Lens helps a move under this
ModernItems.HITS_BACK = 80    -- the attack for Weakness Policy to be worth it
ModernItems.UNDER_WEATHER = 2 -- how many others a longer weather has to be good for

local function set(...)
  local out = {}
  for _, name in ipairs({ ... }) do out[name] = true end
  return out
end
ModernItems.set = set
ModernItems.SETS_UP = set("SWORDS_DANCE", "DRAGON_DANCE", "CALM_MIND", "BULK_UP", "CURSE", "TAIL_GLOW", "BELLY_DRUM")

local BLASTS = set("SELFDESTRUCT", "EXPLOSION")
local DRAINS = set("ABSORB", "MEGA_DRAIN", "GIGA_DRAIN", "LEECH_LIFE", "DRAIN_PUNCH", "DREAM_EATER")
local SCREENS = set("REFLECT", "LIGHT_SCREEN")
-- A weather move, its rock, and who else it is good for: attacks it makes
-- stronger or surer, types it does not hurt.
local ROCKS = {
  { move = "SUNNY_DAY", item = "HEAT_ROCK", attack = "FIRE", moves = set("SOLARBEAM") },
  { move = "RAIN_DANCE", item = "DAMP_ROCK", attack = "WATER", moves = set("THUNDER", "HURRICANE") },
  { move = "SANDSTORM", item = "SMOOTH_ROCK", own = set("ROCK", "GROUND", "STEEL") },
  { move = "HAIL", item = "ICY_ROCK", own = set("ICE"), moves = set("BLIZZARD") },
}

-- A type that hits it four times harder: the Berry for it.
ModernItems.BERRY_OF = {
  FIRE = "OCCA_BERRY", WATER = "PASSHO_BERRY", ELECTRIC = "WACAN_BERRY", GRASS = "RINDO_BERRY",
  ICE = "YACHE_BERRY", FIGHTING = "CHOPLE_BERRY", POISON = "KEBIA_BERRY", GROUND = "SHUCA_BERRY",
  FLYING = "COBA_BERRY", PSYCHIC = "PAYAPA_BERRY", BUG = "TANGA_BERRY", ROCK = "CHARTI_BERRY",
  GHOST = "KASIB_BERRY", DRAGON = "HABAN_BERRY", DARK = "COLBUR_BERRY", STEEL = "BABIRI_BERRY",
  TYPE_18 = "ROSELI_BERRY",   -- Advance Fairy's
}
-- Always in the same order: a Pokemon can have two (Parasect's, FIRE and FLYING).
local TYPES = {}
for kind in pairs(ModernItems.BERRY_OF) do TYPES[#TYPES + 1] = kind end
table.sort(TYPES)

-- An ability that stops a type: no Berry nor Balloon for it.
local STOPS = { GROUND = "LEVITATE", WATER = "WATER_ABSORB", ELECTRIC = "VOLT_ABSORB", FIRE = "FLASH_FIRE" }
-- Types a player is likely to attack with, for Weakness Policy.
local COMMON = { "WATER", "ELECTRIC", "ICE", "FIGHTING", "GROUND", "FIRE", "ROCK", "GRASS", "PSYCHIC" }

-- One of each a team, but for the Life Orb.
ModernItems.ONCE = set("EVIOLITE", "ASSAULT_VEST", "FOCUS_SASH", "EXPERT_BELT", "WISE_GLASSES", "MUSCLE_BAND",
  "ROCKY_HELMET", "AIR_BALLOON", "WEAK_POLICY", "FLAME_ORB", "LIGHT_CLAY", "POWER_HERB",
  "BIG_ROOT", "WIDE_LENS", "HEAT_ROCK", "DAMP_ROCK", "SMOOTH_ROCK", "ICY_ROCK")
for _, berry in pairs(ModernItems.BERRY_OF) do ModernItems.ONCE[berry] = true end

local function count(moves, names)
  local n = 0
  for _, move in ipairs(moves) do
    if names[move] then n = n + 1 end
  end
  return n
end
function ModernItems.anyOf(moves, names) return count(moves, names) > 0 end
local anyOf = ModernItems.anyOf

-- Slow, and takes hits well.
function ModernItems.bulky(mon, env)
  local base = env.base(mon.species) or {}
  return (base.spe or 0) < ModernItems.SLOW
    and (base.hp or 0) + (base.def or 0) + (base.spd or 0) >= ModernItems.BULK
end

-- What the rules below look at, once.
local function look(mon, env)
  local it = { mon = mon, moves = env.moves(mon) or {}, base = env.base(mon.species) or {}, has = {},
    attacks = 0, physical = 0, weak = env.weakTo and env.weakTo(mon.species) or {},
    ability = env.ability and env.ability(mon) or nil }
  for _, move in ipairs(it.moves) do
    local category = env.categoryOf(move) or "status"
    it.has[move] = true
    if category ~= "status" then it.attacks = it.attacks + 1 end
    if category == "physical" then it.physical = it.physical + 1 end
  end
  it.slow = (it.base.spe or 0) <= ModernItems.SLOW
  it.setsUp = anyOf(it.moves, ModernItems.SETS_UP)
  return it
end

-- The item against the one type that hits it four times harder.
local function guard(it)
  for _, kind in ipairs(TYPES) do
    local berry = ModernItems.BERRY_OF[kind]
    if (it.weak[kind] or 1) >= 4 and not (STOPS[kind] and STOPS[kind] == it.ability) then
      return kind == "GROUND" and { "AIR_BALLOON", berry } or { berry }
    end
  end
  return {}
end

-- Guts: a burn of its own makes its attacks stronger.  Nobody takes the
-- Toxic Orb: with Marvel Scale the poison costs more than it gives (the
-- simulator: Milotic knocked out a quarter less).
local function burns(it)
  return it.ability == "GUTS" and (it.physical >= 3 or (it.physical >= 2 and it.has.FACADE))
end

-- Draining twice, or once with Leech Seed.
local function drains(it)
  local n = count(it.moves, DRAINS)
  return n >= 2 or (n == 1 and it.has.LEECH_SEED)
end

local function teamHas(env, move)
  for _, mon in ipairs(env.team or {}) do
    for _, name in ipairs(env.moves(mon) or {}) do
      if name == move then return true end
    end
  end
  return false
end

local function likes(mon, row, env)
  for _, kind in ipairs(row.own and env.types(mon.species) or {}) do
    if row.own[kind] then return true end
  end
  for _, name in ipairs(env.moves(mon) or {}) do
    local kind, power = env.moveType(name)
    if row.moves and row.moves[name] or (kind == row.attack and (power or 0) > 0) then return true end
  end
  return false
end

-- Is the weather it brings good for the others too?
local function forTheTeam(mon, row, env)
  local n = 0
  for _, other in ipairs(env.team or {}) do
    if other ~= mon and likes(other, row, env) then n = n + 1 end
  end
  return n >= ModernItems.UNDER_WEATHER
end

-- Both screens, or one on who does little else.
local function screens(it)
  local n = count(it.moves, SCREENS)
  return n == 2 or (n == 1 and it.attacks <= 2 and not it.setsUp)
end

-- For the moves it has: weather, screens, a turn to charge.
local function ofMoves(it, env)
  local out = {}
  for _, row in ipairs(ROCKS) do
    if it.has[row.move] and forTheTeam(it.mon, row, env) then out[#out + 1] = row.item end
  end
  if screens(it) then out[#out + 1] = "LIGHT_CLAY" end
  if it.has.SKY_ATTACK or (it.has.SOLARBEAM and not teamHas(env, "SUNNY_DAY")) then out[#out + 1] = "POWER_HERB" end
  return out
end

-- Two attacks or more that miss often.
local function misses(it, env)
  local n = 0
  for _, name in ipairs(it.moves) do
    local move = env.move and env.move(name)
    if move and move.power > 1 and move.accuracy > 0 and move.accuracy < ModernItems.INACCURATE then n = n + 1 end
  end
  return n >= 2
end

-- For who lives by its damage: three attacks, or two with a set-up or the
-- Speed for them; a bulky one only with four.
local function ofHitter(it, env)
  local hits = it.attacks >= 3 or (it.attacks == 2 and (it.setsUp or (it.base.spe or 0) >= 90))
  if not hits or (it.attacks < 4 and ModernItems.bulky(it.mon, env)) then return {} end
  local out = {}
  local bulk = (it.base.hp or 0) + (it.base.def or 0) + (it.base.spd or 0)
  if it.setsUp and bulk < ModernItems.FRAIL then out[1] = "FOCUS_SASH" end
  out[#out + 1] = "LIFE_ORB"
  if misses(it, env) then out[#out + 1] = "WIDE_LENS" end
  if it.attacks >= 3 then out[#out + 1] = "EXPERT_BELT" end
  out[#out + 1] = env.side(it.mon) == "spa" and "WISE_GLASSES" or "MUSCLE_BAND"
  return out
end

-- Takes a super effective hit and hits back twice as hard.
local function policy(it, env)
  local base = it.base
  local strong = math.max(base.atk or 0, base.spa or 0) >= ModernItems.HITS_BACK
  if it.attacks < 3 or not strong or not ModernItems.bulky(it.mon, env) then return nil end
  for _, kind in ipairs(COMMON) do
    if it.weak[kind] == 2 then return "WEAK_POLICY" end
  end
end

-- What it takes before the Leftovers.
local function first(it, env)
  local out, against = {}, guard(it)
  local function add(cond, item) if cond then out[#out + 1] = item end end
  add(burns(it), "FLAME_ORB")
  add(env.evolves and env.evolves(it.mon.species), "EVIOLITE")
  if it.setsUp or against[1] == "AIR_BALLOON" then add(against[1], against[1]) end
  add(drains(it) and not ModernItems.bulky(it.mon, env), "BIG_ROOT")
  add(it.attacks == 4 and it.slow and (it.base.hp or 0) >= 75 and not anyOf(it.moves, BLASTS), "ASSAULT_VEST")
  for _, item in ipairs(ofHitter(it, env)) do add(true, item) end
  add(it.slow and (it.base.def or 0) >= 110, "ROCKY_HELMET")
  return out
end

-- What it takes when the team's Leftovers are gone: against a greedy player
-- the simulator gives these a little less than them.
local function second(it, env)
  local out = ofMoves(it, env)
  if drains(it) then out[#out + 1] = "BIG_ROOT" end
  for _, item in ipairs(guard(it)) do out[#out + 1] = item end
  out[#out + 1] = policy(it, env)
  return out
end

-- The items that suit `mon`, the best first, in two lists: before and after
-- the Leftovers.  None without Advance Items.
function ModernItems.of(mon, env)
  local it = look(mon, env)
  local function there(items)
    local out = {}
    for _, item in ipairs(items) do
      if env.itemExists and env.itemExists(item) then out[#out + 1] = item end
    end
    return out
  end
  return there(first(it, env)), there(second(it, env))
end

return ModernItems
