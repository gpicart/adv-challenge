-- A boss fought far above the levels the game gives them: with A Tale Across
-- the Sea the second region is reached by a team that has finished the first,
-- and LEVEL SCALING raises its first leaders some fifty levels.  Their written
-- moves are for Lv 14 (Tackle, Rock Tomb), so on HARD and ULTRA each Pokemon
-- comes as what it is by its level now, with a set for it: its NATIONAL one
-- (src/National.lua), or for a line without any an ordinary trainer's
-- (src/Sets.lua).
--
-- One raised less, but Late.STALE levels or more, keeps its written set; from
-- there on the attacks its level has left behind give way to better ones
-- (src/Upgrade.lua), in a set made here too.
--
-- Pure Lua.

local Late = {}

-- From how many levels over the game's own.
Late.GAP = 20
Late.STALE = 10

local function top(party)
  local level = 0
  for _, mon in ipairs(party or {}) do level = math.max(level, tonumber(mon.level) or 0) end
  return level
end

-- Is the team (as the battle will have it) that far over the ROM's?
function Late.is(party, rom) return rom ~= nil and top(party) - top(rom) >= Late.GAP end

-- Is it far enough for its written attacks to be weak?
function Late.stale(party, rom) return rom ~= nil and top(party) - top(rom) >= Late.STALE end

-- Did LEVEL SCALING raise the team at all?
function Late.raised(party, rom) return rom ~= nil and top(party) > top(rom) end

-- `party` (rows with names) in place.
--   grow(species, level, mon)   what a species is at a level
--   rowFor(mon)                 its written row by then (src/National.lua's), or nil
--   setFor(mon)                 four moves, or nil when it keeps its own
function Late.apply(party, grow, rowFor, setFor)
  for _, mon in ipairs(party) do
    local species = grow(mon.species, mon.level, mon)
    if species ~= mon.species then mon.species, mon.speciesId = species, nil end
    local row = rowFor(mon)
    mon.adv_row = row or mon.adv_row
    local moves = row and row.moves or setFor(mon)
    if moves then mon.moves, mon.moveIds = moves, nil end
  end
end

return Late
