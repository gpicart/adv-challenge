-- Driver: the gym leaders' rematches (REMATCH on ALL) on the real game
-- (tools/driver.sh):
--
--   VERSION=emerald|ruby|sapphire|firered|leafgreen \
--     tools/driver.sh adv_scaling/tests/drivers/rematch_leaders.lua
--
-- Talks to the leaders in their gyms with A, as a player.  The first one:
-- no question before the champion, nor on TRAINERS; NO; a lost battle, which
-- does not use the day up; a won one, which does; another day.  Then every
-- leader fights once with the team they should bring, on NORMAL, HARD and
-- ULTRA in turn, the last one with TRAINER DEX on NATIONAL (all on NORMAL
-- without that option's mod).  Prints PASS/FAIL lines and quits with the count.
local HOENN = { "RUSTBORO_CITY_GYM", "DEWFORD_TOWN_GYM", "MAUVILLE_CITY_GYM", "LAVARIDGE_TOWN_GYM_1F",
  "PETALBURG_CITY_GYM", "FORTREE_CITY_GYM", "MOSSDEEP_CITY_GYM", "SOOTOPOLIS_CITY_GYM_1F" }
local KANTO = { "PEWTER_CITY_GYM", "CERULEAN_CITY_GYM", "VERMILION_CITY_GYM", "CELADON_CITY_GYM",
  "FUCHSIA_CITY_GYM", "SAFFRON_CITY_GYM", "CINNABAR_ISLAND_GYM" }
-- No leader's Pokemon is safe from it.
local AERIAL_ACE = 332
local DIFFICULTIES = { "normal", "hard", "ultra" }

local VAR_PETALBURG_GYM_STATE = 0x4085

-- The champion beaten or not, and the eight badges.
local function champion(D, on)
  local Flags, store = D.g3("scripting.flags"), D.g3("scripting.space").getStore()
  local flag = D.g3("constants").active(D.session):require("flags", "FLAG_SYS_GAME_CLEAR")
  Flags.setFlag(store, nil, flag, on)
  for i = 1, 8 do Flags.setBadge(store, i, true) end
  -- Norman's gym, once he and the story in it are over.
  if D.PREFIX ~= "FR_" then Flags.setVar(store, nil, VAR_PETALBURG_GYM_STATE, 7) end
end

-- The leader of a gym, wherever in their script the battle is.
local function leaderOf(D, map)
  map = D.PREFIX .. map
  local function isLeader(id)
    return D.exports.bosses():isLeader(D.g3("scripting.trainers").get(id).class)
  end
  for _, person in ipairs((D.bundle.events[map] or { objects = {} }).objects) do
    local id = D.exports.Rematch.leaderBattle(D.bundle.scripts, person.scriptKey, isLeader)
    if id then return { map = map, person = person, id = id } end
  end
end

-- Next to them, out of what hides them until the story gets there (Wallace).
local function visit(D, leader)
  local flag = leader and tonumber(leader.person.flag or leader.person.flagId) or 0
  if flag ~= 0 then D.g3("scripting.flags").setFlag(D.g3("scripting.space").getStore(), nil, flag, false) end
  D.party(3, AERIAL_ACE)
  return leader and D.goTo(leader)
end

-- The first thing a leader does once beaten may be to give their TM.
local function settle(D)
  D.exports.setOption("rematch", "off")
  for _ = 1, 3 do D.asked() end
  D.exports.setOption("rematch", "all")
end

-- Everyone on the player's side faints.
local function lose(D)
  local Battle = D.g3("battle")
  local st = Battle.getState()
  for _, mon in ipairs(st and st.playerParty or {}) do mon.hp = math.min(mon.hp, 1) end
  for _, mon in ipairs(st and st.foeParty or {}) do
    mon.hp = mon.maxHp or mon.hp
    for i in ipairs(mon.moves or {}) do mon.moves[i], mon.pp[i] = 129, 20 end -- Swift
  end
  D.U.tap(D.game, "a")
  D.U.wait(4)
  return not Battle.isActive()
end

local function days(D, leader)
  local check, exports = D.check, D.exports
  exports.setOption("rematch", "all")
  champion(D, false)
  check(D.asked() == false, "ALL before the champion: no question")
  champion(D, true)
  exports.setOption("rematch", "trainers")
  check(D.asked() == false, "TRAINERS: a leader does not ask")
  exports.setOption("rematch", "all")
  if check(D.asked(), "ALL after the champion: the question") then
    D.U.wait(20)
    D.shot("rematch-leader")
    D.no()
  end
  D.party(D.VERSION == "emerald" and 2 or 1) -- Emerald's leaders fight two at a time
  if check(D.asked(), "asked again after NO") then
    local seen = D.fight(function() return lose(D) end)
    check(seen and seen.over, "a battle lost")
  end
  check(visit(D, leader) and D.asked(), "losing does not use the day up")
  local seen = D.fight()
  check(seen and seen.over, "a battle won")
  check(D.asked() == false, "won: no question again today")
  local Leaders = exports.LeaderRematch
  local today = Leaders.today
  Leaders.today = function() return "2099-01-01" end
  if check(D.asked(), "and again another day") then D.no() end
  Leaders.today = today
end

local function total(evs)
  local sum = 0
  for _, n in pairs(evs or {}) do sum = sum + n end
  return sum
end

-- NATIONAL: six trained Pokemon at the written levels, not the written ones.
local function checkNational(D, name, leader, seen)
  local G3 = require("src.mods.Gen3Compat")
  local rows, levels = D.exports.LeaderRematch.written(D.VERSION, leader.id)
  local other, ok = false, #seen.team == 6
  for i, mon in ipairs(rows and seen.team or {}) do
    ok = ok and mon.level == levels[i] and total(mon.evs) > 500
    other = other or G3.speciesName(mon.species) ~= rows[i].species
  end
  D.check(ok and (other or not rows), name .. ": six of NATIONAL's")
end

-- The species, levels and moves the leader should bring.
local function checkTeam(D, name, leader, seen, difficulty)
  local G3 = require("src.mods.Gen3Compat")
  local rows, levels = D.exports.LeaderRematch.written(D.VERSION, leader.id)
  if not rows then
    D.check(seen.id ~= leader.id, ("%s: a rematch team of the ROM's (%d)"):format(name, seen.id))
    return
  end
  D.check(#seen.team == #rows, name .. ": six Pokemon")
  for i, row in ipairs(rows) do
    local mon = seen.team[i] or { moves = {} }
    local evs = total(mon.evs)
    local ok = G3.speciesName(mon.species) == row.species and mon.level == levels[i]
    if difficulty == "normal" then ok = ok and evs == 0 and (mon.item or 0) == 0 end
    if difficulty ~= "normal" then ok = ok and evs > 500 and (mon.item or 0) ~= 0 end
    for slot, move in ipairs(row.moves) do ok = ok and mon.moves[slot] == G3.moveId(move) end
    D.check(ok, ("%s: %s Lv %s on %s"):format(name, row.species, tostring(mon.level), difficulty))
  end
end

local function setDifficulty(D, difficulty, national)
  if not D.exports.has("difficulty") then return end
  D.exports.setOption("difficulty", national and "ultra" or difficulty)
  D.exports.setOption("trainerDex", national and "national" or "regional")
end

local function everyLeader(D, gyms)
  local hard = D.exports.has("difficulty")
  for i, gym in ipairs(gyms) do
    local leader = leaderOf(D, gym)
    local national = hard and i == #gyms
    local difficulty = hard and DIFFICULTIES[(i - 1) % 3 + 1] or "normal"
    if D.check(visit(D, leader), "next to the leader of " .. gym) then
      settle(D)
      setDifficulty(D, difficulty, national)
      if D.check(D.asked(), gym .. ": the question") then
        local seen = D.fight()
        D.check(seen and seen.over, gym .. ": the battle ends")
        if seen and national then
          checkNational(D, gym, leader, seen)
        elseif seen then
          checkTeam(D, gym, leader, seen, difficulty)
        end
      end
    end
  end
end

return function(game)
  local D = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_scaling/tests/drivers/rematch_lib.lua")(game)
  D.main(function()
    if not D.start() then return end
    for id = 1, 900 do D.beat(id) end
    for id = 770, 801 do D.beat(id, false) end -- Emerald's rematch teams
    local gyms = D.PREFIX == "FR_" and KANTO or HOENN
    local first = leaderOf(D, gyms[1])
    champion(D, true)
    if not D.check(visit(D, first), "next to the first leader") then return end
    settle(D)
    days(D, first)
    table.remove(gyms, 1)
    everyLeader(D, gyms)
  end)
end
