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
-- The signature is the row of the boss's table with a `later` ability; without
-- one in the team, the last Pokemon of src/abilities/Worth.lua's list.
-- `row.ability` stays the Gen 3 one, for when Advance Items is not there.
--
-- Pure Lua: what the game knows comes in `env`.
local BossAbilities = {}

BossAbilities.SIGNATURE, BossAbilities.ALL = "signature", "all"
BossAbilities.WORTH = require((...):gsub("BossAbilities$", "abilities.Worth"))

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

-- The one written for a Pokemon, or its species' in the list.  LEVEL SCALING
-- may have evolved it into one that does not have what is written.
local function wanted(mon, env)
  local can = env.laterAbilities(mon.species)
  local written, listed = mon.adv_row and mon.adv_row.later, BossAbilities.WORTH[mon.species]
  if written and can[written] then return written, true end
  return listed and can[listed] and listed or nil, false
end

local function give(mon, name, env)
  if name and env.giveAbility(mon, name) then mon.adv_later = name end
end

-- The Pokemon the boss is known by, and its ability.
local function signature(party, env)
  local last, name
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
function BossAbilities.apply(party, env)
  if env.reach == BossAbilities.ALL then
    for _, mon in ipairs(party) do give(mon, (wanted(mon, env)), env) end
  elseif env.reach == BossAbilities.SIGNATURE then
    local mon, name = signature(party, env)
    if mon then give(mon, name, env) end
  end
end

return BossAbilities
