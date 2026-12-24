-- What an ordinary trainer's Pokemon holds on HARD and ULTRA
-- (docs/dev/challenge-plan.md, "Difficulty"), as on Crystal: its own item,
-- or the item of its best attack's type two times in three and a berry the
-- third, the same ones every time.  From the fourth badge the Leftovers for
-- a bulky one, once a team, and the items of a species (Light Ball).  No
-- items of luck.
--
-- Pure Lua: `env` as src/BossItems.lua's.
local BossItems = require((...):gsub("OrdinaryItems$", "BossItems"))

local OrdinaryItems = {}

OrdinaryItems.STRONG_BADGES, OrdinaryItems.LUM_BADGES = 4, 6

local function berry(badges, seed)
  if badges >= OrdinaryItems.LUM_BADGES and seed % 2 == 1 then return "LUM_BERRY" end
  return badges >= OrdinaryItems.STRONG_BADGES and "SITRUS_BERRY" or "ORAN_BERRY"
end

-- The item for `mon`; `seed` is its number, `taken` the team's items so far.
function OrdinaryItems.pick(mon, env, seed, taken)
  for _, move in ipairs(env.moves(mon)) do
    if move == "REST" then return "CHESTO_BERRY" end
  end
  if env.badges >= OrdinaryItems.STRONG_BADGES then
    local own = BossItems.OF_SPECIES[mon.species]
    if own then return own end
    if BossItems.bulky(mon, env) and not taken.LEFTOVERS then return "LEFTOVERS" end
  end
  local booster = seed % 3 ~= 0 and BossItems.byType(mon, env)[1]
  return booster or berry(env.badges, seed)
end

-- Gives an item to each Pokemon of the team that has none.
function OrdinaryItems.give(party, env)
  local taken = {}
  for _, mon in ipairs(party) do
    if mon.heldItem then taken[mon.heldItem] = true end
  end
  for slot, mon in ipairs(party) do
    if not mon.heldItem then
      local item = OrdinaryItems.pick(mon, env, env.seed + slot, taken)
      mon.heldItem, mon.heldItemId, taken[item] = item, nil, true
    end
  end
end

return OrdinaryItems
