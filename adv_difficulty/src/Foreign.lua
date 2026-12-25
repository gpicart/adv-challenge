-- The ordinary trainers' Pokemon of other regions on NATIONAL
-- (docs/dev/challenge-plan.md, "Difficulty"):
--
--   * a class has its list (src/national/Classes.lua); only the species out
--     of the game's own dex count, in a gym only the ones of its type;
--   * the one more some trainers bring (src/Extras.lua) comes from it;
--   * one in three of the Pokemon a trainer has changes for one from it, of
--     its own type if the class has one.  Never the last of a team of two
--     or more, nor one with moves of its own in the game.
--
-- Pure Lua: no engine module.
local Extras = require((...):gsub("Foreign$", "Extras"))
local Classes = require((...):gsub("Foreign$", "national.Classes"))

local Foreign = {}

Foreign.ONE_IN = 3

local function addTo(pool, className, inRegional)
  for _, entry in ipairs(Classes[className] or {}) do
    local species, level = entry:match("^([^:]+):?(%d*)$")
    if not inRegional(species) then
      local least = tonumber(level) or 1
      local had = pool[species]
      pool[species] = { count = 1, level = had and math.min(had.level, least) or least }
    end
  end
  return pool
end

-- What a class may bring, as src/Extras.lua takes it: { [species] = {
-- count, level } }.
function Foreign.pool(className, inRegional)
  return addTo({}, className, inRegional)
end

-- And every class's together, for the gyms.
function Foreign.all(inRegional)
  local pool = {}
  for className in pairs(Classes) do addTo(pool, className, inRegional) end
  return pool
end

-- Which slots of a team change.  `seed(slot)` decides.
function Foreign.slots(party, seed)
  local out = {}
  for slot, mon in ipairs(party) do
    local last = slot == #party and #party > 1
    local own = mon.moves and #mon.moves > 0
    if not last and not own and seed(slot) % Foreign.ONE_IN == 0 then out[#out + 1] = slot end
  end
  return out
end

-- Changes the team (in place).  Returns how many changed.
--   env.seed(slot)
--   env.gymType                the gym's type, nil out of one
--   env.pool, env.baseOf, env.types   as Extras.pick's
--   env.grow(species, level)   what it is at that level, nil without an attack
--   env.build(species, mon)    the new Pokemon in the place of `mon`
function Foreign.swap(party, env)
  local lines, changed = {}, 0
  for _, mon in ipairs(party) do lines[env.baseOf(mon.species)] = true end
  for _, slot in ipairs(Foreign.slots(party, env.seed)) do
    local mon = party[slot]
    local species = Extras.pick({
      level = mon.level, seed = math.floor(env.seed(slot) / Foreign.ONE_IN), lines = lines,
      gym = env.gymType ~= nil, type = env.gymType or (env.types(mon.species) or {})[1],
      pool = env.pool, baseOf = env.baseOf, types = env.types,
      grow = function(name) return env.grow(name, mon.level) end,
    })
    local new = species and env.build(species, mon)
    if new then
      party[slot], changed = new, changed + 1
      lines[env.baseOf(species)] = true
    end
  end
  return changed
end

return Foreign
