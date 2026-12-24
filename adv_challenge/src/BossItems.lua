-- What a boss's Pokemon hold on HARD and ULTRA (docs/dev/challenge-plan.md,
-- "Difficulty"), after src/Teams.lua has written the team:
--
--   * how many hold one follows the EVs' share (src/Difficulty.lua): on HARD
--     a third of the team with no badge or one, two thirds with two, all of
--     it from three on; on ULTRA all of it from the first boss.  The last
--     Pokemon goes first, then the others in order;
--   * before the third badge only berries and the items that raise a type;
--     from it on the strong ones too (Leftovers, Choice Band...);
--   * an item that suits two Pokemon goes to both, not to a third; one that
--     is only good on anyone is given once a team (gpicart's pick);
--   * no item of luck (Quick Claw, King's Rock, BrightPowder, Focus Band),
--     as on Crystal: only a written one, Shedinja's BrightPowder;
--   * a written item, or the ROM's, stays, unless it is a small berry (Oran,
--     Sitrus, Cheri...) from the third badge on.
--
--   * with adv_moves on, the items Gen 3 lacks are in too (Life Orb,
--     Eviolite, Assault Vest...), one a team but for the Life Orb.
--
-- Two rounds, each Pokemon taking the first item still free: first the
-- ones its species, a move or the way it fights calls for, so that a bulky
-- Pokemon gets the Leftovers before a frail one; then, for who has none, the
-- items of its own types' attacks and what is good on anyone.
--
-- Pure Lua: no engine module.  Everything the game knows comes in `env`.
local BossItems = {}

-- Badges from which the strong items are in.
BossItems.STRONG_BADGES = 3

BossItems.OF_TYPE = {
  NORMAL = "SILK_SCARF", FIGHTING = "BLACK_BELT", FLYING = "SHARP_BEAK", POISON = "POISON_BARB",
  GROUND = "SOFT_SAND", ROCK = "HARD_STONE", BUG = "SILVERPOWDER", GHOST = "SPELL_TAG",
  STEEL = "METAL_COAT", FIRE = "CHARCOAL", WATER = "MYSTIC_WATER", GRASS = "MIRACLE_SEED",
  ELECTRIC = "MAGNET", PSYCHIC = "TWISTEDSPOON", ICE = "NEVERMELTICE", DRAGON = "DRAGON_FANG",
  DARK = "BLACKGLASSES",
}
BossItems.OF_SPECIES = { PIKACHU = "LIGHT_BALL", CUBONE = "THICK_CLUB", MAROWAK = "THICK_CLUB" }

-- How many of a team may hold an item that suits them, and the ones only
-- one may.
BossItems.SUITED = 2
BossItems.ONCE = { EVIOLITE = true, ASSAULT_VEST = true, FOCUS_SASH = true, EXPERT_BELT = true,
  WISE_GLASSES = true, MUSCLE_BAND = true, ROCKY_HELMET = true }

-- On anyone, the best first.
BossItems.EARLY = { "SITRUS_BERRY", "ORAN_BERRY", "LUM_BERRY", "PERSIM_BERRY", "CHESTO_BERRY", "PECHA_BERRY" }
BossItems.STRONG = { "SCOPE_LENS", "LEFTOVERS", "SHELL_BELL", "SITRUS_BERRY" }
-- The berry that raises the attack it uses when its HP is low.
BossItems.PINCH = { atk = "LIECHI_BERRY", spa = "PETAYA_BERRY" }

local function set(...)
  local out = {}
  for _, name in ipairs({ ... }) do out[name] = true end
  return out
end
local SMALL = set("ORAN_BERRY", "SITRUS_BERRY", "CHERI_BERRY", "CHESTO_BERRY", "PECHA_BERRY", "RAWST_BERRY",
  "ASPEAR_BERRY", "PERSIM_BERRY")
local SLEEPS = set("REST")
local DROPS_OWN_STATS = set("OVERHEAT", "SUPERPOWER", "PSYCHO_BOOST")
local SETS_UP = set("SWORDS_DANCE", "DRAGON_DANCE", "CALM_MIND", "BULK_UP", "CURSE", "TAIL_GLOW", "BELLY_DRUM")
local CRITICAL = set("SLASH", "KARATE_CHOP", "CROSS_CHOP", "CRABHAMMER", "LEAF_BLADE", "RAZOR_LEAF",
  "BLAZE_KICK", "POISON_TAIL", "AIR_CUTTER", "AEROBLAST", "SKY_ATTACK")
-- Moves a Choice Band's lock spoils.
local NOT_WITH_BAND = set("FAKE_OUT", "SELFDESTRUCT", "EXPLOSION", "COUNTER", "BIDE", "ENDEAVOR")

local BLASTS = set("SELFDESTRUCT", "EXPLOSION")

BossItems.BAND_ATTACK, BossItems.BULK, BossItems.SLOW, BossItems.FRAIL = 80, 230, 80, 220

local function anyOf(moves, names)
  for _, move in ipairs(moves) do
    if names[move] then return true end
  end
  return false
end

-- How many Pokemon of a team of `size` hold an item, at the share (thirds).
function BossItems.count(size, share)
  return math.min(size, math.ceil(size * (share or 0) / 3))
end

-- Four attacks, three of them physical, on a Pokemon with the Attack for it.
local function bandUser(mon, moves, env)
  if #moves < 4 or anyOf(moves, NOT_WITH_BAND) then return false end
  local physical = 0
  for _, move in ipairs(moves) do
    local category = env.categoryOf(move)
    if category == "status" or not category then return false end
    if category == "physical" then physical = physical + 1 end
  end
  return physical >= 3 and ((env.base(mon.species) or {}).atk or 0) >= BossItems.BAND_ATTACK
end

-- Slow, and takes hits well.
function BossItems.bulky(mon, env)
  local base = env.base(mon.species) or {}
  return (base.spe or 0) < BossItems.SLOW
    and (base.hp or 0) + (base.def or 0) + (base.spd or 0) >= BossItems.BULK
end

-- The items for its own types' attacks, by power.
function BossItems.byType(mon, env)
  local moves, own, attacks = env.moves(mon) or {}, {}, {}
  for _, t in ipairs(env.types(mon.species) or {}) do own[t] = BossItems.OF_TYPE[t] end
  for i, move in ipairs(moves) do
    local kind, power = env.moveType(move)
    if own[kind] and (power or 0) > 0 then
      attacks[#attacks + 1] = { item = own[kind], power = power, at = i }
    end
  end
  table.sort(attacks, function(a, b)
    if a.power ~= b.power then return a.power > b.power end
    return a.at < b.at
  end)
  local out = {}
  for _, attack in ipairs(attacks) do out[#out + 1] = attack.item end
  return out
end

local function isStrong(env)
  return (env.badges or 0) >= BossItems.STRONG_BADGES
end

local function countAttacks(moves, env)
  local n = 0
  for _, move in ipairs(moves) do
    if (env.categoryOf(move) or "status") ~= "status" then n = n + 1 end
  end
  return n
end

-- adv_moves' items for who lives by its damage: three attacks, or two with
-- a set-up or the Speed for them; a bulky one only with four.
local function hitterItems(mon, moves, attacks, env)
  local base, setsUp = env.base(mon.species) or {}, anyOf(moves, SETS_UP)
  local hits = attacks >= 3 or (attacks == 2 and (setsUp or (base.spe or 0) >= 90))
  if not hits or (attacks < 4 and BossItems.bulky(mon, env)) then return {} end
  local out = {}
  local bulk = (base.hp or 0) + (base.def or 0) + (base.spd or 0)
  if setsUp and bulk < BossItems.FRAIL then out[1] = "FOCUS_SASH" end
  out[#out + 1] = "LIFE_ORB"
  if attacks >= 3 then out[#out + 1] = "EXPERT_BELT" end
  out[#out + 1] = env.side(mon) == "spa" and "WISE_GLASSES" or "MUSCLE_BAND"
  return out
end

-- adv_moves' items, the best first; none without it.
function BossItems.modern(mon, env)
  local out = {}
  if not (env.itemExists and env.itemExists("LIFE_ORB")) then return out end
  local moves, base = env.moves(mon) or {}, env.base(mon.species) or {}
  local attacks, slow = countAttacks(moves, env), (base.spe or 0) <= BossItems.SLOW
  if env.evolves and env.evolves(mon.species) then out[1] = "EVIOLITE" end
  if attacks == 4 and slow and (base.hp or 0) >= 75 and not anyOf(moves, BLASTS) then
    out[#out + 1] = "ASSAULT_VEST"
  end
  for _, item in ipairs(hitterItems(mon, moves, attacks, env)) do out[#out + 1] = item end
  if slow and (base.def or 0) >= 110 then out[#out + 1] = "ROCKY_HELMET" end
  return out
end

-- The first round: what its species, its moves and the way it fights call
-- for, the best first.
function BossItems.special(mon, env)
  local out, moves = {}, env.moves(mon) or {}
  -- The item a NATIONAL row says suits it (src/national/Sets.lua).
  local want = mon.adv_row and mon.adv_row.want
  local function addIf(cond, item)
    if cond and item then out[#out + 1] = item end
  end
  local strong = isStrong(env)
  addIf(strong, BossItems.OF_SPECIES[mon.species])
  addIf(anyOf(moves, SLEEPS), "CHESTO_BERRY")
  addIf(anyOf(moves, DROPS_OWN_STATS), "WHITE_HERB")
  if strong then
    addIf((not want or want == "CHOICE_BAND") and bandUser(mon, moves, env), "CHOICE_BAND")
    for _, item in ipairs(BossItems.modern(mon, env)) do out[#out + 1] = item end
    addIf(want ~= "CHOICE_BAND", want)
    addIf(BossItems.bulky(mon, env), "LEFTOVERS")
    addIf(anyOf(moves, SETS_UP), "LUM_BERRY")
    addIf(anyOf(moves, CRITICAL), "SCOPE_LENS")
  end
  return out
end

-- By its Speed: who moves first wants more damage, who moves last to go
-- first.
local function bySpeed(mon, env)
  local pinch = BossItems.PINCH[env.side(mon)]
  if ((env.base(mon.species) or {}).spe or 0) >= BossItems.SLOW then return pinch, "SALAC_BERRY" end
  return "SALAC_BERRY", pinch
end

-- What is good on anyone.
function BossItems.general(mon, env)
  local out, rest = {}, BossItems.EARLY
  if isStrong(env) then
    rest = BossItems.STRONG
    local first, second = bySpeed(mon, env)
    for _, item in ipairs({ "LUM_BERRY", first, second }) do out[#out + 1] = item end
  end
  for _, item in ipairs(rest) do out[#out + 1] = item end
  return out
end

-- The team in the order it chooses: the last one, then from the first.
local function inOrder(party)
  local out = { party[#party] }
  for i = 1, #party - 1 do out[i + 1] = party[i] end
  return out
end

-- An item of its own stays, but for a small berry once the strong items are
-- in (a REST's Chesto Berry comes back in the first round).
local function keepOwn(mon, env, used)
  local item = mon.heldItem
  if not item then return end
  if isStrong(env) and SMALL[item] then
    mon.heldItem, mon.heldItemId = nil, nil
  else
    used[item] = (used[item] or 0) + 1
  end
end

-- The first of `items` that fewer than `most` of the team hold.
local function choose(mon, items, used, most)
  for _, item in ipairs(items) do
    if mon.heldItem then return end
    if (used[item] or 0) < (BossItems.ONCE[item] and 1 or most) then
      mon.heldItem, mon.heldItemId = item, nil
      used[item] = (used[item] or 0) + 1
    end
  end
end

-- Gives the team (party rows with names, in place) its items.
--   env.share, env.badges
--   env.moves(mon), env.categoryOf(move), env.base(species) as Difficulty's
--   env.side(mon)          the side it attacks with, "atk" or "spa"
--   env.types(species)     its types' names
--   env.moveType(move)     the move's type and power
function BossItems.give(party, env)
  local used, list, most = {}, inOrder(party), BossItems.count(#party, env.share)
  for _, mon in ipairs(list) do keepOwn(mon, env, used) end
  for i = 1, most do choose(list[i], BossItems.special(list[i], env), used, BossItems.SUITED) end
  for i = 1, most do
    choose(list[i], BossItems.byType(list[i], env), used, BossItems.SUITED)
    choose(list[i], BossItems.general(list[i], env), used, 1)
  end
end

return BossItems
