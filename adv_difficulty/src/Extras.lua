-- One more Pokemon for some ordinary trainers on HARD and ULTRA
-- (docs/dev/challenge-plan.md, "Difficulty"): not for everyone, only on the
-- maps where the trainers have very little.
--
--   * a map wants a least average of Pokemon a trainer: 1.5 on HARD, 2 on
--     ULTRA.  Where the ROM reaches it nothing is added; else as many
--     trainers as it takes get one more, the ones with fewer first;
--   * the new one is what a trainer like that would bring: a species the
--     game's trainers of the class use at that level or before, the most
--     used ones more often, and first the ones of the trainer's own type (a
--     Hiker brings a Geodude, a grunt a Zubat).  In a gym, one of the gym's
--     type that any of the game's trainers uses, first the ones whose first
--     type it is.  If there is nothing else
--     (a Channeler's Gastly), a second one of its own.
--
-- Pure Lua: no engine module.
local Extras = {}

Extras.TARGET = { hard = 1.5, ultra = 2 }
-- Never brought: they cannot fight on their own.
Extras.NEVER = { UNOWN = true, DITTO = true, SMEARGLE = true, WOBBUFFET = true, WYNAUT = true, FEEBAS = true }

-- Which of a map's trainers ({ { id, size }, ... }) get one more, as a set
-- of ids.  `seed(id)` breaks the ties.
function Extras.chosen(trainers, target, seed)
  local mons, order = 0, {}
  for i, t in ipairs(trainers) do mons, order[i] = mons + t.size, t end
  table.sort(order, function(a, b)
    if a.size ~= b.size then return a.size < b.size end
    local x, y = seed(a.id), seed(b.id)
    if x ~= y then return x < y end
    return a.id < b.id
  end)
  local out = {}
  for i = 1, math.min(#order, math.ceil(target * #order) - mons) do
    if order[i].size < 6 then out[order[i].id] = true end
  end
  return out
end

-- Of some types, the one the map's trainers use the most: in a Flying gym a
-- Swellow stands for Flying.
function Extras.mainType(types, count)
  local best
  for _, t in ipairs(types or {}) do
    if not best or (count[t] or 0) > (count[best] or 0) then best = t end
  end
  return best
end

-- The types in a count, in order.
function Extras.typesOf(count)
  local out = {}
  for kind in pairs(count) do out[#out + 1] = kind end
  table.sort(out)
  return out
end

-- One species of `pool` ({ [species] = { count, level } }: how many of the
-- game's trainers have it and from what level) as it would be at the
-- trainer's level, the most used ones more often; not of a line the team
-- has, and passing `filter`.
local function choose(pool, env, filter)
  local names, total = {}, 0
  for species, use in pairs(pool or {}) do
    if use.level <= env.level and not Extras.NEVER[species] and not env.lines[env.baseOf(species)] then
      local grown = env.grow(species)
      if grown and (not filter or filter(grown)) then
        names[#names + 1] = { species = species, grown = grown, count = use.count }
        total = total + use.count
      end
    end
  end
  if total == 0 then return nil end
  table.sort(names, function(a, b) return a.species < b.species end)
  local at = env.seed % total
  for _, row in ipairs(names) do
    if at < row.count then return row.grown end
    at = at - row.count
  end
end

-- The species of the new Pokemon.
--   env.level, env.seed
--   env.own                    the trainer's first Pokemon's species
--   env.lines                  the first stages of the team's species, a set
--   env.type                   the type it should share
--   env.gym                    does the trainer stand in a gym?
--   env.pool                   what the game's trainers of the class use, or
--                              all of them in a gym (see `choose`)
--   env.baseOf(species)        its line's first stage
--   env.grow(species)          what it is at the trainer's level, nil when it
--                              has no attack by then or is not in the dex yet
--   env.types(species)
function Extras.pick(env)
  local function shares(species)
    for _, t in ipairs(env.types(species) or {}) do
      if t == env.type then return true end
    end
    return false
  end
  local function first(species) return (env.types(species) or {})[1] == env.type end
  if env.gym then return choose(env.pool, env, first) or choose(env.pool, env, shares) or env.own end
  return choose(env.pool, env, shares) or choose(env.pool, env) or env.own
end

return Extras
