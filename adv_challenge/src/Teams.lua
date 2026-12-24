-- The bosses' own teams on Hard and Ultra (docs/dev/challenge-plan.md,
-- "Difficulty"): hand-written rows that replace a boss's Pokemon, its
-- moves, its held item and its ability.  One data file a table
-- (src/teams/<table>.lua, PRs 8, 9 and 10), keyed by the game's trainer
-- id, rows in slot order:
--
--   { species = "SWAMPERT", moves = { "SURF", ... }, item = "LEFTOVERS",
--     ability = "TORRENT", nature = "RELAXED", evs = { hp = 252, ... } }
--
-- Only `species` is needed.  Without `moves` the Pokemon has the ROM's
-- level moves; without `item` none; without `ability` the slot its
-- personality picks; without `nature` and `evs` src/Difficulty.lua's
-- rule.  A row marked `hard = true` in a boss's `extras` joins on HARD
-- too; the other extras only on ULTRA, up to six.
--
-- The level is the ROM's: a written row takes its slot's level, an extra
-- the team's lowest.  LEVEL SCALING raises (and evolves) the written team
-- after, like any other.  A Pokemon that already evolved from the row's
-- species keeps its own.
--
-- Pure Lua: no engine module.  Everything the game knows comes in `env`.
local Teams = {}

-- The three tables (gpicart, 2026-12-24) and the games that read each.
Teams.TABLE_OF = {
  emerald = "emerald",
  ruby = "rs", sapphire = "rs",
  firered = "frlg", leafgreen = "frlg",
}
Teams.SIX = 6

-- { [table] = { teams = { [trainer id] = rows }, extras = { [trainer id] = rows } } }
Teams.TABLES = {}

local function tableFor(name)
  local t = Teams.TABLES[name]
  if not t then
    t = { teams = {}, extras = {} }
    Teams.TABLES[name] = t
  end
  return t
end

-- Adds a data file's rows: `data.teams` and `data.extras`, keyed by
-- trainer id.  A later file wins for a trainer both name.
function Teams.register(tableName, data)
  local t = tableFor(tableName)
  for id, rows in pairs(type(data) == "table" and data.teams or {}) do t.teams[id] = rows end
  for id, rows in pairs(type(data) == "table" and data.extras or {}) do t.extras[id] = rows end
end

function Teams.tableOf(gameId)
  return Teams.TABLE_OF[gameId]
end

function Teams.of(gameId, trainerId)
  local t = Teams.TABLES[Teams.TABLE_OF[gameId] or ""]
  return t and t.teams[tonumber(trainerId) or trainerId] or nil
end

function Teams.extrasOf(gameId, trainerId)
  local t = Teams.TABLES[Teams.TABLE_OF[gameId] or ""]
  return t and t.extras[tonumber(trainerId) or trainerId] or nil
end

-- Is `species` the same as `wanted` or an evolution of it?
-- `evolutions(name)` lists the species names it evolves into.
local function evolvedFrom(evolutions, wanted, species, depth)
  if wanted == species then return true end
  if (depth or 0) > 3 or not evolutions then return false end
  for _, into in ipairs(evolutions(wanted) or {}) do
    if evolvedFrom(evolutions, into, species, (depth or 0) + 1) then return true end
  end
  return false
end
Teams.evolvedFrom = evolvedFrom

-- A party row for a written row.
--   env.build(row, species, level, template)   a new party row (name-keyed,
--                                               as Gen3Compat.partyNames gives them)
local function build(env, row, species, level, template)
  local mon = env.build(row, species, level, template)
  if mon then mon.adv_row = row end
  return mon
end

-- Replaces the team (in place) with its written rows.
--   env.game                the game's id ("emerald", "firered"...)
--   env.evolutions(name)    species names a species evolves into
--   env.build(...)          as above
-- Returns how many Pokemon were written.
function Teams.apply(trainerId, party, env)
  local rows = Teams.of(env.game, trainerId)
  if not rows or type(party) ~= "table" or #party == 0 then return 0 end
  local template = party[1]
  local lastLevel = tonumber(template.level) or 5
  for i, row in ipairs(rows) do
    local mon = party[i]
    local level = mon and tonumber(mon.level) or lastLevel
    lastLevel = level
    local species = row.species
    if mon and evolvedFrom(env.evolutions, row.species, mon.species) then species = mon.species end
    local built = build(env, row, species, level, mon or template)
    if built then party[i] = built end
  end
  for i = #party, #rows + 1, -1 do party[i] = nil end
  return #rows
end

-- Fills the team (in place) with its extra rows, before its last Pokemon,
-- at its lowest level: on ULTRA up to six, on HARD (`hardOnly`) only the
-- rows marked `hard`.  Same `env` as Teams.apply.  Returns how many were
-- added.
function Teams.fill(trainerId, party, env, hardOnly)
  local extras = Teams.extrasOf(env.game, trainerId)
  if not extras or type(party) ~= "table" or #party == 0 or #party >= Teams.SIX then return 0 end
  local lowest
  for _, mon in ipairs(party) do
    local level = tonumber(mon.level)
    if level and (not lowest or level < lowest) then lowest = level end
  end
  local last = table.remove(party)
  local added = 0
  for _, row in ipairs(extras) do
    if #party + 1 >= Teams.SIX then break end
    if not hardOnly or row.hard then
      local built = build(env, row, row.species, lowest or 5, last)
      if built then
        built.personality = nil
        party[#party + 1] = built
        added = added + 1
      end
    end
  end
  party[#party + 1] = last
  return added
end

return Teams
