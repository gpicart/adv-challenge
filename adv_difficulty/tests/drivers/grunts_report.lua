-- The GRUNTS' written teams on HARD and ULTRA (src/teams/grunts_*.lua).  Run by
-- tools/driver.sh, once for each game: Hoenn's in Emerald, Ruby and Sapphire;
-- Kanto's in FireRed and LeafGreen; Kanto's and Johto's in any with A Tale
-- Across the Sea after the driver.  Advance Moves' folders after it, to see them
-- with its learnsets:
--   tools/driver.sh adv_difficulty/tests/drivers/grunts_report.lua <adv_across_the_sea>
-- Each written team is somebody's; NORMAL leaves them alone; HARD and ULTRA have
-- the rows, at the levels of the game; each move is legal there and no stronger
-- than the badges of that place allow, but for what a level gives; everybody
-- holds something; two who battle together bring three each; raised by LEVEL SCALING they have four moves and are the
-- same or have evolved.  The teams go to SHOT_DIR/grunts-<game>.tsv.
local VERSION = os.getenv("ADV_DRIVER_VERSION") or "?"

-- The badges of the region at each place: Johto's by how the ids begin, Kanto's
-- by the last number of the place.
local JOHTO = { { "^rocket", 1 }, { "^guard", 6 }, { "^trapper", 6 }, { "^sentry", 6 }, { "^recruit", 6 },
  { "^patrol", 6 }, { "^keeper", 6 }, { "^radio", 7 }, { "^switch", 7 }, { "^store", 7 } }
local KANTO = { { 356, 1 }, { 372, 4 }, { 391, 5 }, { 600, 8 } }
-- Hoenn's by the badges of their place, six but for these.
local HOENN = {
  emerald = {
    { 1, 16 }, { 2, 20, 21 }, { 3, 146, 579 }, { 4, 570 }, { 5, 17, 18, 19, 26, 596 },
    { 7, 6, 7, 8, 14, 22, 116, 567, 586, 587, 588, 589, 590 },
  },
  rs = {
    { 1, 16, 581 }, { 2, 20, 21, 585, 586 }, { 3, 14, 579 }, { 5, 17, 18, 19, 26, 582, 583, 584, 591 },
    { 7, 6, 7, 8, 571, 572, 573 },
  },
}
local COUNT = { johto = 28, frlg = 52, emerald = 51, rs = 40 }

local fails, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then fails = fails + 1; print("FAIL " .. VERSION .. ": " .. msg) end
  return cond
end

local function start(game)
  local U, Runtime = require("tests.drivers.util"), require("src.core.game3.runtime")
  local function untilTrue(fn)
    for _ = 1, 1500 do
      if fn() then return true end
      U.wait(1)
    end
  end
  if not check(untilTrue(function() return game.phase == "boot" and game.boot end), "boot reached") then return end
  game:_handleBootAction({ action = "new_game", name = "MAY", gender = 1 })
  if not check(untilTrue(function() return Runtime.getSession() and game.phase == "field" end), "field") then return end
  U.wait(60)
  local ex = dofile(os.getenv("ADV_MODS_ROOT") .. "/shared/tests/pack.lua")(game)
  return check(ex and ex.gameData, "adv_difficulty exports") and ex or nil
end

local function setBadges(n)
  local store = require("src.core.game3.scripting.space").getStore()
  for i = 1, 8 do require("src.core.game3.scripting.flags").setBadge(store, i, i <= n) end
end

-- table -> id of the battle in it -> the trainer's number.
local function everybody(ex)
  local out, regions, Teams = {}, ex.bosses().regions, ex.Teams
  local function put(game, id, number)
    local name = Teams.tableOf(game)
    out[name] = out[name] or {}
    out[name][id] = number
  end
  for number in pairs(require("src.core.game3.scripting.trainers").pack().trainers) do
    local drawn = regions and regions:drawnTrainer(number)
    local region, own
    if regions then region, own = regions:trainer(number) end
    if drawn and drawn.key then
      put(drawn.region, drawn.key, number)
    elseif not drawn then
      put(region and region.game or ex.gameData().game(), own or number, number)
    end
  end
  return out
end

local function team(number)
  local foe = require("src.core.game3.scripting.trainers").foeFromId(number)
  return require("src.mods.Gen3Compat").partyNames(foe.party)
end

local function listOf(party, data)
  local out = {}
  for i, mon in ipairs(party) do
    out[i] = ("%s %d @%s (%s)"):format(mon.species, mon.level, tostring(mon.heldItem or "-"),
      table.concat(data.moves(mon), "/"))
  end
  return table.concat(out, ", ")
end

local function checkMoves(ex, where, mon, badges)
  local data = ex.gameData()
  check(#data.moves(mon) == 4 and mon.heldItem, where .. ": " .. mon.species .. " has four moves and an item")
  for _, move in ipairs(data.moves(mon)) do
    local how = ex.Legal.how(mon.species, mon.level, move, data)
    check(how, ("%s: %s %d cannot have %s"):format(where, mon.species, mon.level, move))
    check(how == "level" or ((data.move(move) or {}).power or 0) <= ex.Sets.cap(badges),
      ("%s: %s is too strong for %d badges"):format(where, move, badges))
  end
end

local function checkTeam(ex, out, name, id, number, badges)
  local rows, more = ex.grunts[name].teams[id], ex.grunts[name].extras[id] or {}
  setBadges(badges)
  for _, difficulty in ipairs({ "normal", "hard", "ultra" }) do
    ex.setOption("difficulty", difficulty)
    local party, where = team(number), id .. " on " .. difficulty
    local own = require("src.core.game3.scripting.trainers").get(number).party
    local wanted = difficulty == "normal" and #own or #rows + (difficulty == "ultra" and #more or 0)
    check(#party == wanted, ("%s: %d, %d wanted"):format(where, #party, wanted))
    if difficulty ~= "normal" then
      check(party[1].species == rows[1].species and party[#party].species == rows[#rows].species, where .. ": the rows")
      for _, mon in ipairs(party) do checkMoves(ex, where, mon, badges) end
    end
    out:write(table.concat({ id, badges, difficulty, listOf(party, ex.gameData()) }, "\t"), "\n")
  end
end

local function checkRaised(ex, id, number)
  local data = ex.gameData()
  for _, mon in ipairs(team(number)) do
    local where = id .. ", raised: " .. mon.species
    check(mon.level >= 40, where .. " is at level " .. mon.level)
    check(#data.moves(mon) == 4, where .. " has four moves")
    for _, move in ipairs(data.moves(mon)) do
      check(ex.Legal.how(mon.species, mon.level, move, data), where .. " cannot have " .. move)
    end
  end
end

-- Two against the player bring as many, also one from a place where they have
-- two and one from where they have three.
local PAIRS = { { "radio2", "radio4" }, { "keeper1", "mitch" }, { "radio7", "marc" }, { "radio9", "rich" },
  { "switch1", "switch2" }, { "rocket1", "guard1" } }

local function checkPairs(ex, numbers)
  local Trainers, Bridge = require("src.core.game3.scripting.trainers"), require("src.core.game3.battle_bridge")
  setBadges(7)
  for _, difficulty in ipairs({ "hard", "ultra" }) do
    ex.setOption("difficulty", difficulty)
    for _, pair in ipairs(PAIRS) do
      local both, half = Bridge.twoOpponentFoe(Trainers.foeFromId(numbers[pair[1]]), numbers[pair[2]])
      local names = {}
      for i, mon in ipairs(both.party) do names[i] = require("src.mods.Gen3Compat").speciesName(mon.species) end
      local said = table.concat(pair, " and ") .. " on " .. difficulty .. ": " .. table.concat(names, " ")
      print("[pair] " .. said)
      check(#both.party == 6 and half == 3, said)
    end
  end
end

local function badgesOf(id, name)
  if HOENN[name] then
    for _, row in ipairs(HOENN[name]) do
      for i = 2, #row do if row[i] == id then return row[1] end end
    end
    return 6
  end
  if tonumber(id) then
    for _, row in ipairs(KANTO) do
      if id <= row[1] then return row[2] end
    end
  end
  for _, row in ipairs(JOHTO) do
    if tostring(id):find(row[1]) then return row[2] end
  end
end

local function raiseAll(ex)
  local session = require("src.core.game3.runtime").getSession()
  session.party = {}
  require("src.core.game3.party").giveMon(session, require("src.mods.Gen3Compat").speciesId("SWAMPERT"), 60, "PLAYER")
  ex.setOption("levelScaling", "all")
  ex.setOption("difficulty", "ultra")
end

-- The GRUNTS of a table that is in this game.
local function checkTable(ex, out, name, numbers)
  local grunts = {}
  for id in pairs(ex.grunts[name].teams) do
    if check(numbers[id] and badgesOf(id, name), name .. " " .. id .. " is somebody") then grunts[#grunts + 1] = id end
  end
  table.sort(grunts)
  check(#grunts == COUNT[name], #grunts .. " GRUNTS of " .. name)
  ex.setOption("levelScaling", "off")
  for _, id in ipairs(grunts) do checkTeam(ex, out, name, id, numbers[id], badgesOf(id, name)) end
  if name == "johto" then checkPairs(ex, numbers) end
  raiseAll(ex)
  for _, id in ipairs(grunts) do checkRaised(ex, id, numbers[id]) end
end

local function run(game)
  local ex = start(game)
  if not ex then return end
  local out = assert(io.open((os.getenv("POKEPORT_SHOT_DIR") or "/tmp") .. "/grunts-" .. VERSION .. ".tsv", "w"))
  local all = everybody(ex)
  for name in pairs(ex.grunts) do
    if all[name] then checkTable(ex, out, name, all[name]) else print("[info] nobody of " .. name .. " here") end
  end
  out:close()
end

return function(game)
  local ok, err = xpcall(function() run(game) end, debug.traceback)
  if not ok then check(false, tostring(err)) end
  print(("%s: %d/%d checks passed"):format(VERSION, checks - fails, checks))
  love.event.quit(fails == 0 and 0 or 1)
end
