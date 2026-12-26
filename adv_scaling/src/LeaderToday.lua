-- The gym leaders' rematches of the day on TODAY, the list of events of A Tale
-- Across the Sea's POKéPAD (its src/TodayBook.lua says what an event is): a row
-- for each region whose champion was beaten, while REMATCH is on ALL.
--
-- Pure Lua: no engine module.
local LeaderRematch = require((...):gsub("LeaderToday$", "LeaderRematch"))
local Written = require((...):gsub("LeaderToday$", "teams.leaders"))

local LeaderToday = {}

-- The leaders of a family of games ("rse" or "frlg") by their number there:
-- those with a written team, which are all who fight again (Giovanni does
-- not).  Emerald numbers its eight as Ruby and Sapphire do.
function LeaderToday.leaders(family)
  local out = {}
  for id in pairs(Written[family == "rse" and "rs" or family] or {}) do
    if type(id) == "number" then out[#out + 1] = id end
  end
  table.sort(out)
  return out
end

-- One region's event.  `row`: src/shared/Regions.lua's; `store`: mod.save;
-- `isOn()`: whether the leaders fight again.
function LeaderToday.event(row, store, isOn)
  local ids = LeaderToday.leaders(row.family)
  local function state()
    local left = 0
    for _, id in ipairs(ids) do
      if not LeaderRematch.done(store, row.trainer(id)) then left = left + 1 end
    end
    return left > 0 and { status = left .. " to fight" } or { status = "Done", done = true }
  end
  return { region = row.id, name = "GYM LEADERS", icon = "medal", hint = "Each one fights again once a day.",
    known = function() return isOn() and row.league() end, state = state }
end

-- `sea`: that mod's exports, nil without it; one from before TODAY has no list.
function LeaderToday.addTo(sea, store, isOn)
  local today = sea and sea.today
  if type(today) ~= "table" then return end
  for _, row in ipairs(sea.regions()) do today.add(LeaderToday.event(row, store, isOn)) end
end

return LeaderToday
