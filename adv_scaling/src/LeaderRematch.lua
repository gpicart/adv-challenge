-- REMATCH on ALL: the gym leaders' second battles
-- (docs/dev/challenge-plan.md, "Rematches").
--
--   * once the champion is beaten, each leader fights again once a day, by
--     the computer's date (FireRed and LeafGreen have no clock);
--   * the day each was last BEATEN is kept in the mod's save: losing does
--     not use the day up;
--   * Emerald's leaders bring the ROM's rematch teams, one further each time
--     one is beaten, then the last again;
--   * the other games' bring one written for them (src/teams/leaders.lua),
--     on every DIFFICULTY.
--
-- Pure Lua: no engine module.  `store` is mod.save or anything with its
-- `get(self, key, default)` and `set(self, key, value)`.
local GameTable = require((...):gsub("LeaderRematch$", "shared.GameTable"))
local Personality = require((...):gsub("LeaderRematch$", "shared.Personality"))
local Rematch = require((...):gsub("LeaderRematch$", "Rematch"))
local Written = require((...):gsub("LeaderRematch$", "teams.leaders"))

local LeaderRematch = {}

LeaderRematch.PREFIX = "rematch.day."
LeaderRematch.now = os.time

-- The leader's written team in the game (an id of src/shared/GameTable.lua) and
-- its levels, or nil.
function LeaderRematch.written(game, id)
  local data = Written[GameTable.of(game) or ""]
  if not data or not data[id] then return nil end
  return data[id], data.levels
end

-- The number of the team the leader `id` brings now, or nil when they have
-- none (Giovanni).  `teams`: their ROM teams' numbers, the first battle's
-- first.
function LeaderRematch.team(game, id, teams, beaten)
  if LeaderRematch.written(game, id) then return id end
  local last
  for i, team in ipairs(teams or {}) do
    if i > 1 and Rematch.isTeam(team) then
      last = team
      if not beaten(team) then return team end
    end
  end
  return last
end

-- The date a leader's "once a day" goes by: the day and night mod's
-- (gpicart/adv-day), which counts the nights slept to the next day, or the
-- computer's.  `find`: mod.find.
function LeaderRematch.follow(find)
  LeaderRematch.now = function()
    local day = find("adv_day")
    local now = day and day.exports and day.exports.now
    return now and now() or os.time()
  end
end

function LeaderRematch.today() return os.date("%Y-%m-%d", LeaderRematch.now()) end

-- Did the leader lose to the player today?
function LeaderRematch.done(store, id)
  return store:get(LeaderRematch.PREFIX .. id, nil) == LeaderRematch.today()
end

function LeaderRematch.won(store, id)
  store:set(LeaderRematch.PREFIX .. id, LeaderRematch.today())
end

-- One written Pokemon; its ability is the row's, its nature any.
local function build(data, row, level, template)
  local mon = data.build(row, row.species, level, template)
  if not mon then return nil end
  local p = data.random32()
  mon.personality = Personality.withNature(p, p % 25,
    function(q) return data.shiny(mon, q) end,
    row.ability and data.abilitySlot(row.species, row.ability))
  return mon
end

-- Puts the written team in (in place) for the game's; false when there is
-- none.  `game` and `id` as LeaderRematch.written's; `data` is
-- src/shared/GameData.lua's table (or a test's).  The IVs are those of the
-- game's ace.
function LeaderRematch.write(party, game, id, data)
  local rows, levels = LeaderRematch.written(game, id)
  if not rows then return false end
  local team, ace = {}, party[#party]
  for i, row in ipairs(rows) do team[#team + 1] = build(data, row, levels[i], ace) end
  for i = 1, math.max(#party, #team) do party[i] = team[i] end
  return true
end

return LeaderRematch
