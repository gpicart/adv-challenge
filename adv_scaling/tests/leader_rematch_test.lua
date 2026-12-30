-- The gym leaders' rematches (src/LeaderRematch.lua, src/teams/leaders.lua):
-- run from the repository's root with
-- luajit adv_scaling/tests/leader_rematch_test.lua.
package.path = "./?.lua;" .. package.path
local Leaders = require("adv_scaling.src.LeaderRematch")
local Written = require("adv_scaling.src.teams.leaders")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- The tables: every leader, six Pokemon of four different moves.
local WHO = { rs = { 265, 266, 267, 268, 269, 270, 271, 272 }, frlg = { 414, 415, 416, 417, 418, 419, 420 } }
for name, ids in pairs(WHO) do
  local data = Written[name]
  check(#data.levels == 6, name .. ": six levels")
  for _, id in ipairs(ids) do
    check(data[id] and #data[id] == 6, name .. " " .. id .. ": six Pokemon")
    for _, row in ipairs(data[id] or {}) do
      local seen, count = {}, 0
      for _, move in ipairs(row.moves) do
        if not seen[move] then seen[move], count = true, count + 1 end
      end
      check(count == 4 and #row.moves == 4, ("%s %d: %s's four moves"):format(name, id, row.species))
    end
  end
end

-- Which team.
local function team(game, id, teams, won)
  local set = {}
  for _, w in ipairs(won) do set[w] = true end
  return Leaders.team(game, id, teams, function(t) return set[t] == true end)
end
local ROXANNE = { 265, 770, 771, 772, 773 }
check(team("ruby", 265, nil, {}) == 265, "Ruby: the written team, under the leader's own number")
check(team("emerald", 265, ROXANNE, { 265 }) == 770, "Emerald: the first rematch team")
check(team("emerald", 265, ROXANNE, { 265, 770, 771 }) == 772, "Emerald: one further each win")
check(team("emerald", 265, ROXANNE, ROXANNE) == 773, "Emerald: then the last again")
check(team("firered", 350, nil, { 350 }) == nil, "Giovanni: none")
check(team("emerald", 265, { 265, 0 }, { 265 }) == nil, "0 is no team")

-- The day.
local bucket = {}
local store = {
  get = function(_, key, default) local v = bucket[key]; if v == nil then return default end; return v end,
  set = function(_, key, value) bucket[key] = value end,
}
-- Whose date it is: the computer's, or that of the day and night mod.
check(Leaders.today() == os.date("%Y-%m-%d"), "the computer's date")
local day
Leaders.follow(function() return day end)
check(Leaders.today() == os.date("%Y-%m-%d"), "without the day and night mod too")
day = { exports = { now = function() return os.time({ year = 2026, month = 5, day = 6, hour = 12 }) end } }
check(Leaders.today() == "2026-05-06", "with it, the nights slept count")

Leaders.today = function() return "2026-12-25" end
check(not Leaders.done(store, 265), "not fought yet")
Leaders.won(store, 265)
check(Leaders.done(store, 265), "beaten: done for the day")
check(not Leaders.done(store, 266), "only that leader")
Leaders.today = function() return "2026-12-26" end
check(not Leaders.done(store, 265), "the next day again")

-- On TODAY, of A Tale Across the Sea.
local LeaderToday = require("adv_scaling.src.LeaderToday")
local NUMBERS = 1000 -- what that mod adds to a region's trainers
local league, isOn, added = false, true, {}
local sea = {
  today = { add = function(event) added[#added + 1] = event end },
  regions = function()
    return {
      { id = "kanto", family = "frlg", trainer = function(id) return id + NUMBERS end,
        league = function() return league end },
      { id = "hoenn", family = "rse", trainer = function(id) return id end, league = function() return false end },
    }
  end,
}
LeaderToday.addTo(nil, store)
LeaderToday.addTo({ regions = sea.regions }, store)
check(#added == 0, "TODAY: without that mod, or with one from before it")
bucket = {}
LeaderToday.addTo(sea, store, function() return isOn end)
local kanto, hoenn = added[1], added[2]
check(#added == 2 and kanto.region == "kanto" and hoenn.region == "hoenn", "TODAY: a row for each region")
check(not kanto.known(), "TODAY: not before the champion")
league = true
check(kanto.known() == true and not hoenn.known(), "TODAY: after that region's")
isOn = false
check(not kanto.known(), "TODAY: only with REMATCH on ALL")
check(kanto.state().status == "7 to fight" and hoenn.state().status == "8 to fight", "TODAY: how many are left")
Leaders.won(store, 414 + NUMBERS)
check(kanto.state().status == "6 to fight", "TODAY: one was beaten")
for _, id in ipairs(WHO.frlg) do Leaders.won(store, id + NUMBERS) end
check(kanto.state().done == true and not hoenn.state().done, "TODAY: all of them were")

-- The team, written over the game's.
local data = {
  random32 = function() return 1000 end,
  shiny = function() return false end,
  abilitySlot = function(_, name) return name == "GUTS" and 1 or 0 end,
  build = function(row, species, level, template)
    return { species = species, level = level, moves = row.moves, iv = template.iv }
  end,
}
local party = { { species = "MACHOP", level = 17, iv = 10 }, { species = "MAKUHITA", level = 18, iv = 24 } }
check(Leaders.write(party, "ruby", 266, data), "Brawly's team is written")
check(#party == 6 and party[6].species == "HARIYAMA" and party[6].level == 58, "six, the ace last at 58")
check(party[1].iv == 24, "with the IVs of the game's ace")
check(party[1].personality % 2 == 1, "Machamp's ability is the row's")
check(party[1].personality % 25 == 1000 % 25, "the nature it rolled stays")
check(not Leaders.write(party, "ruby", 9, data), "nobody else's")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
