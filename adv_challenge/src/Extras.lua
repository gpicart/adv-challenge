-- One more Pokemon for some ordinary trainers on HARD and ULTRA
-- (docs/dev/challenge-plan.md, "Difficulty"): not for everyone, only on the
-- maps where the trainers have very little.
--
--   * a map wants a least average of Pokemon a trainer: 1.5 on HARD, 2 on
--     ULTRA.  Where the ROM reaches it nothing is added; else as many
--     trainers as it takes get one more, the ones with fewer first;
--   * the new one is a species of the place: of the map's wild Pokemon,
--     first one that shares the trainer's type; a team's grunt brings what
--     its team uses; where nothing is wild (a gym) one of the trainer's type
--     that is wild somewhere at about that level.
--
-- Pure Lua: no engine module.
local Extras = {}

Extras.TARGET = { hard = 1.5, ultra = 2 }
-- How far over the trainer's level a species may first show up in the wild.
Extras.REACH = 3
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

-- Of a Pokemon's types, the one the map's trainers use the most: in a
-- Flying gym a Swellow stands for Flying.
function Extras.mainType(types, count)
  local best
  for _, t in ipairs(types or {}) do
    if not best or (count[t] or 0) > (count[best] or 0) then best = t end
  end
  return best
end

-- One of `list` (species names) as it would be at the trainer's level: not
-- of a line the team has, and passing `filter`.
local function choose(list, env, filter)
  local ok, seen = {}, {}
  for _, species in ipairs(list or {}) do
    local base = env.baseOf(species)
    if not seen[base] and not env.lines[base] and not Extras.NEVER[base] then
      seen[base] = true
      local grown = env.grow(base)
      if grown and (not filter or filter(grown)) then ok[#ok + 1] = grown end
    end
  end
  return ok[1] and ok[env.seed % #ok + 1] or nil
end

-- The species of the new Pokemon, or nil.
--   env.level, env.seed
--   env.lines                  the first stages of the team's species, a set
--   env.type                   the type it should share
--   env.team                   species its evil team uses, or nil
--   env.zone                   the map's wild species, or nil
--   env.wild                   { [species] = lowest wild level } in the game
--   env.baseOf(species)        its line's first stage
--   env.grow(base)             that line at the trainer's level, nil when it
--                              has no attack by then (Abra, Magikarp)
--   env.types(species)
function Extras.pick(env)
  local function shares(species)
    for _, t in ipairs(env.types(species) or {}) do
      if t == env.type then return true end
    end
    return false
  end
  local function atLevel()
    local out = {}
    for species, level in pairs(env.wild or {}) do
      if level <= env.level + Extras.REACH then out[#out + 1] = species end
    end
    table.sort(out)
    return out
  end
  return choose(env.team, env) or choose(env.zone, env, shares) or choose(env.zone, env)
    or choose(atLevel(), env, shares)
end

return Extras
