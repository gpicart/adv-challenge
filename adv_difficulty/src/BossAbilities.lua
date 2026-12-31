-- Bosses' Pokemon with the hidden or second ability that the later games gave
-- them, when Advance Items is installed (docs/dev/boss-abilities-plan.md).
-- They come little by little:
--
--                              HARD             ULTRA
--   up to 2 badges             none             none
--   3 to 5 badges              none             the signature Pokemon
--   6 badges to the League     the signature    all that gain by it
--   after the first League     all              all
--
-- The signature is the row of the boss's table with a `later` ability, or the
-- species its table names (Rows' `signature`); without one in the team, the
-- last Pokemon of src/abilities/Worth.lua's list, where some have moves and an
-- item for their ability too.  `row.ability` stays the Gen 3 one, for when
-- Advance Items is not there.
--
-- Pure Lua: what the game knows comes in `env`.
local BossAbilities = {}

BossAbilities.SIGNATURE, BossAbilities.ALL = "signature", "all"
BossAbilities.WORTH = require((...):gsub("BossAbilities$", "abilities.Worth"))
-- What a table of bosses has instead of that list, by species; `false` is none.
BossAbilities.WORTH_IN = { johto = require((...):gsub("BossAbilities$", "abilities.WorthJohto")) }
-- The tables of bosses (src/Teams.lua) whose signatures gpicart has approved:
-- a table that is not here has none.
BossAbilities.TABLES = { frlg = true, emerald = true, rs = true, johto = true }

-- From how many badges, by difficulty.
local FROM = { hard = { signature = 6 }, ultra = { signature = 3, all = 6 } }

-- How many of a boss's Pokemon have theirs: nil, SIGNATURE or ALL.
--   league   has the player won a League?
function BossAbilities.reach(difficulty, badges, league)
  local from = FROM[difficulty]
  if not from then return nil end
  if league or from.all and badges >= from.all then return BossAbilities.ALL end
  return badges >= from.signature and BossAbilities.SIGNATURE or nil
end

-- What the list has for a species in a table of bosses, or nil.
function BossAbilities.entryFor(species, tableName)
  local own = (BossAbilities.WORTH_IN[tableName or ""] or {})[species]
  if own == nil then own = BossAbilities.WORTH[species] end
  return own or nil
end

-- A species' ability in the list, and its row when it has more than that.
local function listed(species, env)
  local entry = BossAbilities.entryFor(species, env.table)
  if type(entry) == "table" then return entry[1], entry end
  return entry, nil
end

-- The one written for a Pokemon, or its species' in the list.  LEVEL SCALING
-- may have evolved it into one that does not have what is written.  `later =
-- false` in its row: none, though its species is in the list.
local function wanted(mon, env)
  local can = env.laterAbilities(mon.species)
  local written, name = mon.adv_row and mon.adv_row.later, listed(mon.species, env)
  if written == false then return nil, false end
  if written and can[written] then return written, true end
  return name and can[name] and name or nil, false
end

-- Its four moves: of each slot the first it may have, then those it had.
local function movesFor(mon, slots, env)
  local known, out, has = env.known(mon), {}, {}
  local function add(move)
    if #out < 4 and not has[move] then out[#out + 1], has[move] = move, true end
  end
  for slot in slots:gmatch("%S+") do
    for move in slot:gmatch("[^/]+") do
      if known[move] and not has[move] then add(move) break end
    end
  end
  for _, move in ipairs(env.moves(mon)) do add(move) end
  return out
end

-- The moves and the item the list has for the ability.
local function equip(mon, name, env)
  local ability, row = listed(mon.species, env)
  if not row or ability ~= name or row.only and row.only ~= env.table then return end
  if row.moves then mon.moves, mon.moveIds = movesFor(mon, row.moves, env), nil end
  if row.item and env.itemExists(row.item) then mon.heldItem, mon.heldItemId = row.item, nil end
end

local function give(mon, name, env)
  if not name or not env.giveAbility(mon, name) then return end
  mon.adv_later = name
  equip(mon, name, env)
end

-- The last of the species the boss's table names, or of what it evolves into.
local function named(party, env)
  local found
  for _, mon in ipairs(party) do
    if env.signature and env.isOrWas(env.signature, mon.species) and wanted(mon, env) then found = mon end
  end
  return found
end

-- The Pokemon the boss is known by, and its ability.
local function signature(party, env)
  local last, name = named(party, env), nil
  if last then return last, (wanted(last, env)) end
  for _, mon in ipairs(party) do
    local ability, written = wanted(mon, env)
    if written then return mon, ability end
    if ability then last, name = mon, ability end
  end
  return last, name
end

-- Gives them to a boss's team (rows with names, in place); each has its name
-- in `adv_later`.
--   env.laterAbilities(species)   { [name] = true } of those it can have
--   env.giveAbility(mon, name)    puts it on the row; false when it cannot
--   env.reach                     BossAbilities.reach's answer
--   env.table                     the name of the table of teams it is in
--   env.signature                 the species its table names, if it does
--   env.isOrWas(species, now)     is `now` that species or an evolution of it?
--   env.known(mon)                { [move] = true } of those it may have here
--   env.moves(mon), env.itemExists(item)
function BossAbilities.apply(party, env)
  if env.reach == BossAbilities.ALL then
    for _, mon in ipairs(party) do give(mon, (wanted(mon, env)), env) end
  elseif env.reach == BossAbilities.SIGNATURE then
    local mon, name = signature(party, env)
    if mon then give(mon, name, env) end
  end
end

return BossAbilities
