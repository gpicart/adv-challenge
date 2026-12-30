-- The bosses' own teams on Hard and Ultra (docs/dev/challenge-plan.md,
-- "Difficulty"): hand-written rows that replace a boss's Pokemon, its
-- moves, its held item and its ability.  One data file a table
-- (src/teams/<table>.lua, PRs 8, 9 and 10), keyed by the game's trainer
-- id, rows in slot order:
--
--   { species = "SWAMPERT", moves = { "SURF", ... }, item = "LEFTOVERS",
--     ability = "TORRENT", nature = "RELAXED", evs = { hp = 252, ... } }
--
-- `later = "SHEER_FORCE"` in the row of a boss's signature Pokemon: the ability
-- of the later games it has with Advance Items (src/BossAbilities.lua); `later =
-- false`: none, though its species gains by one elsewhere.
--
-- Only `species` is needed.  Without `moves` the Pokemon has the ROM's
-- level moves; without `item` none; without `ability` the slot its
-- personality picks; without `nature` and `evs` src/Difficulty.lua's
-- rule.  A row marked `hard = true` in a boss's `extras` joins on HARD
-- too; the other extras only on ULTRA, up to six.
--
-- `oneOf = { row, ... }` in a team's row: the one of the species that the game
-- has in that slot, or of what it evolves from; the row itself for any other.
--
-- `better = { SEISMIC_TOSS = "SURF" }` in a row: the second move in place of
-- the first where the Pokemon can learn it (Advance Moves teaches more).
--
-- The level is the ROM's: a written row takes its slot's level, an extra
-- the team's lowest.  LEVEL SCALING has raised (and evolved) the ROM's team by
-- then: a Pokemon that already evolved from the row's species keeps its own,
-- and a row that is nobody's evolves here for the raised level (`env.grow`).
--
-- Pure Lua: no engine module.  Everything the game knows comes in `env`.
local GameTable = require((...):gsub("Teams$", "shared.GameTable"))

local Teams = {}

Teams.SIX = 6

-- { [table] = { teams = { [trainer id] = rows }, extras = { [trainer id] = rows },
--             swaps = { [trainer id] = { { species, row }, ... } },
--             signatures = { [trainer id] = species } } }
Teams.TABLES = {}

local function tableFor(name)
  local t = Teams.TABLES[name]
  if not t then
    t = { teams = {}, extras = {}, swaps = {}, signatures = {} }
    Teams.TABLES[name] = t
  end
  return t
end

-- Adds a data file's rows: `data.teams`, `data.extras`, `data.swaps` and
-- `data.signatures`, keyed by trainer id.  A later file wins for a trainer both name.
function Teams.register(tableName, data)
  local t = tableFor(tableName)
  for part, into in pairs(t) do
    for id, rows in pairs(type(data) == "table" and data[part] or {}) do into[id] = rows end
  end
end

Teams.tableOf = GameTable.of

local function rowsOf(part, gameId, trainerId)
  local t = Teams.TABLES[GameTable.of(gameId) or ""]
  return t and t[part][tonumber(trainerId) or trainerId] or nil
end

function Teams.of(gameId, trainerId) return rowsOf("teams", gameId, trainerId) end

function Teams.extrasOf(gameId, trainerId) return rowsOf("extras", gameId, trainerId) end
function Teams.swapsOf(gameId, trainerId) return rowsOf("swaps", gameId, trainerId) end
function Teams.signatureOf(gameId, trainerId) return rowsOf("signatures", gameId, trainerId) end

-- What a trainer who goes by name is called in a table: with the level of the
-- best of `party`, the game's own, when the table has them that way, as who
-- is fought more than once ("SILVER 20"); if not, the name.
function Teams.keyOf(gameId, name, party)
  local best = 0
  for _, mon in ipairs(party or {}) do best = math.max(best, tonumber(mon.level) or 0) end
  local key = tostring(name) .. " " .. best
  return (Teams.of(gameId, key) or Teams.extrasOf(gameId, key)) and key or name
end

-- What one of A Tale Across the Sea's own trainers is called in the "rocket"
-- table: the name, the POKeMON of `party`, the game's own, and the level of the
-- best.  They are met in many places, and more than once at the same level.
-- `speciesName(number)`: a species' name.
function Teams.ownKey(name, party, speciesName)
  local words, best = { tostring(name) }, 0
  for i, mon in ipairs(party or {}) do
    words[i + 1], best = tostring(speciesName(mon.species)), math.max(best, tonumber(mon.level) or 0)
  end
  return table.concat(words, " ") .. " " .. best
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

-- What a row's species is at a level LEVEL SCALING raised it to; the species as
-- written when it raised nothing (no `env.grow`).
local function raised(env, row, level)
  return env.grow and env.grow(row.species, level, row) or row.species
end

-- The row for a slot: of a `oneOf`, that of the species which is there.
local function rowFor(row, mon, env)
  for _, one in ipairs(mon and row.oneOf or {}) do
    if evolvedFrom(env.evolutions, one.species, mon.species) then return one end
  end
  return row
end

-- Replaces the team (in place) with its written rows.
--   env.game                the game's id ("emerald", "firered"...)
--   env.evolutions(name)    species names a species evolves into
--   env.build(...)          as above
--   env.grow(species, level, row)   only for a team LEVEL SCALING has raised:
--                           what a written species is at that level
-- Returns how many Pokemon were written.
function Teams.apply(trainerId, party, env)
  local rows = Teams.of(env.game, trainerId)
  if not rows or type(party) ~= "table" or #party == 0 then return 0 end
  local template = party[1]
  local lastLevel = tonumber(template.level) or 5
  for i, written in ipairs(rows) do
    local mon = party[i]
    local row = rowFor(written, mon, env)
    local level = mon and tonumber(mon.level) or lastLevel
    lastLevel = level
    local kept = mon and evolvedFrom(env.evolutions, row.species, mon.species)
    local species = kept and mon.species or raised(env, row, level)
    local built = build(env, row, species, level, mon or template)
    if built then party[i] = built end
  end
  for i = #party, #rows + 1, -1 do party[i] = nil end
  return #rows
end

-- Fills the team (in place) with its extra rows, before its last Pokemon,
-- at its lowest level: on ULTRA up to six, on HARD (`hardOnly`) only the
-- rows marked `hard`.  Same `env` as Teams.apply, and `env.most`: no more
-- than those, when it is there.  Returns how many were added.
function Teams.fill(trainerId, party, env, hardOnly)
  local extras = Teams.extrasOf(env.game, trainerId)
  if not extras or type(party) ~= "table" or #party == 0 or #party >= Teams.SIX then return 0 end
  local lowest
  for _, mon in ipairs(party) do
    local level = tonumber(mon.level)
    if level and (not lowest or level < lowest) then lowest = level end
  end
  lowest = lowest or 5
  local last = table.remove(party)
  local added = 0
  for _, row in ipairs(extras) do
    if #party + 1 >= Teams.SIX or env.most and added >= env.most then break end
    if not hardOnly or row.hard then
      local built = build(env, row, raised(env, row, lowest), lowest, last)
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

-- The slot of the first Pokemon of `species`, or of an evolution of it when
-- LEVEL SCALING has raised them.
local function slotFor(party, species, env)
  for slot, mon in ipairs(party) do
    if mon.species == species then return slot end
  end
  for slot, mon in ipairs(party) do
    if evolvedFrom(env.evolutions, species, mon.species) then return slot end
  end
end

-- What a species has become by `level`, by its evolutions' levels.
local function grown(species, level, env)
  for _, into in ipairs(env.evolutions(species) or {}) do
    local at = env.evolvesAt(species, into)
    if at and at > 0 and at <= level then return grown(into, level, env) end
  end
  return species
end

-- Puts the team's swaps in (in place), each at the level and in the slot of
-- the Pokemon that goes.  `env.evolvesAt(from, into)`: the level a species
-- evolves at.  Same `env` as Teams.apply.  Returns how many went in.
function Teams.swap(trainerId, party, env)
  local count = 0
  for _, entry in ipairs(Teams.swapsOf(env.game, trainerId) or {}) do
    local from, row = entry[1], entry[2]
    local slot = slotFor(party, from, env)
    local was = slot and party[slot]
    if was then
      local kept = evolvedFrom(env.evolutions, row.species, was.species)
      local species = kept and was.species or env.grow and raised(env, row, was.level)
        or grown(row.species, was.level, env)
      party[slot] = build(env, row, species, was.level, was) or was
      count = count + 1
    end
  end
  return count
end

-- Puts each row's `better` moves in (in place).
--   env.canKnow(species, level, move)
function Teams.better(party, env)
  for _, mon in ipairs(party) do
    local better, moves = mon.adv_row and mon.adv_row.better, {}
    for i, move in ipairs(better and mon.moves or {}) do
      local wanted = better[move]
      moves[i] = wanted and env.canKnow(mon.species, mon.level, wanted) and wanted or move
    end
    if #moves > 0 then mon.moves, mon.moveIds = moves, nil end
  end
end

return Teams
