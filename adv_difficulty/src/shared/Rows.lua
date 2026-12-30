-- What the boss tables are written with (src/teams/emerald.lua, rs.lua and
-- frlg.lua).  A new table holds what src/Teams.lua registers:
--   teams    [trainer id] = rows in slot order that replace the ROM's team
--   extras   [trainer id] = the Pokemon a team gets beyond its own, best
--            first: on ULTRA up to six, on HARD only the rows with `hard`
--   swaps    [trainer id] = { { species, row }, ... }: in the whole team, the
--            first Pokemon of that species gives its place to the row's
--   signatures   [trainer id] = the species a boss is known by, the one that
--            has an ability of the later games first (src/BossAbilities.lua)
local Rows = {}

-- `more` of an extra that joins on HARD too.
Rows.HARD = { hard = true }

-- A row: the species, its moves and, in `more`, whatever else src/Teams.lua
-- reads (item, ability, nature, evs, hard).
function Rows.mon(species, moves, more)
  local row = { species = species, moves = moves }
  for key, value in pairs(more or {}) do row[key] = value end
  return row
end

-- One slot of a team that is one Pokemon or another, as a rival's first: the
-- row of the species the game has there (src/Teams.lua).
function Rows.oneOf(rows)
  local first = Rows.mon(rows[1].species, rows[1].moves, rows[1])
  first.oneOf = rows
  return first
end

local function setter(into)
  return function(ids, rows)
    for _, id in ipairs(ids) do into[id] = rows end
  end
end

function Rows.new()
  local data = { teams = {}, extras = {}, swaps = {}, signatures = {},
    mon = Rows.mon, oneOf = Rows.oneOf, HARD = Rows.HARD }
  data.team = setter(data.teams)
  data.addTo = setter(data.extras)
  data.swap = setter(data.swaps)
  data.signature = setter(data.signatures)
  return data
end

return Rows
