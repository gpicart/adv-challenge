-- JESSIE, JAMES, BUTCH and CASSIDY of A Tale Across the Sea on HARD and ULTRA
-- (src/teams/rocket.lua).  Run by tools/driver.sh, once for each game, with
-- that mod after the driver:
--   tools/driver.sh adv_difficulty/tests/drivers/rocket.lua <adv_across_the_sea>
-- Every one of them has a written team, and each written team is somebody's
-- (Johto's only with Johto in that mod); each POKeMON is legal at its level
-- and its taught moves are within the BADGES of that meeting; NORMAL leaves
-- them alone; no more than three each; and a real battle of two on ULTRA, raised
-- by LEVEL SCALING on BOSSES too, brings both teams.  Raised less than 20 levels,
-- those the difficulty adds evolve too, and weak attacks give way
-- to better ones.  Prints the ULTRA teams, PASS/FAIL lines and the count.
local VERSION = os.getenv("ADV_DRIVER_VERSION") or "?"

-- The BADGES of the region at a meeting, by the key of either of the two.
local BADGES = {
  ["JESSIE EKANS MEOWTH 12"] = 1, ["JAMES KOFFING 13"] = 1,
  ["JESSIE EKANS MEOWTH 23"] = 4, ["JAMES KOFFING WEEPINBELL 23"] = 4,
  ["JESSIE ARBOK MEOWTH 26"] = 4, ["JAMES WEEZING WEEPINBELL 26"] = 4,
  ["JESSIE ARBOK LICKITUNG MEOWTH 32"] = 5, ["JAMES WEEZING WEEPINBELL 32"] = 5,
  ["JESSIE SEVIPER MEOWTH 14"] = 1, ["JAMES CACNEA 14"] = 1,
  ["JESSIE SEVIPER DUSTOX MEOWTH 23"] = 3, ["JAMES CACNEA 23"] = 3,
  ["JESSIE SEVIPER DUSTOX MEOWTH 32"] = 6, ["JAMES CACNEA CHIMECHO 32"] = 6,
}
local JOHTO = {
  ["JESSIE EKANS MEOWTH 14"] = 1, ["JAMES KOFFING 14"] = 1,
  ["JESSIE ARBOK MEOWTH WOBBUFFET 34"] = 6, ["JAMES WEEZING WEEPINBELL 34"] = 6,
  ["JESSIE ARBOK MEOWTH WOBBUFFET 38"] = 7, ["JAMES WEEZING VICTREEBEL 38"] = 7,
  ["BUTCH MIGHTYENA HITMONTOP PRIMEAPE 68"] = 8, ["CASSIDY RATICATE GRANBULL HOUNDOOM 68"] = 8,
  ["JESSIE WOBBUFFET SEVIPER ARBOK 72"] = 8, ["JAMES WEEZING CACTURNE VICTREEBEL 72"] = 8,
}
local ALLY = "JESSIE ARBOK SEVIPER LICKITUNG 73" -- who battles beside the player
local MOST = 3

local fails, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then fails = fails + 1; print("FAIL " .. VERSION .. ": " .. msg) end
  return cond
end

local function start(game)
  local U = require("tests.drivers.util")
  local Runtime = require("src.core.game3.runtime")
  local function untilTrue(fn)
    for _ = 1, 1500 do
      if fn() then return true end
      U.wait(1)
    end
    return false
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

-- key -> the number of every one of them, but whoever fights for the player.
local function everyOne(ex)
  local Trainers, G3 = require("src.core.game3.scripting.trainers"), require("src.mods.Gen3Compat")
  local byKey, bosses = {}, ex.bosses()
  for id in pairs(Trainers.pack().trainers) do
    local t = bosses:isOwn(id) and Trainers.get(id)
    local key = t and ex.Teams.ownKey(t.name, t.party, G3.speciesName)
    if t and key ~= ALLY then
      byKey[key] = id
      check(bosses:isBoss(id, t.class) and not bosses:untouched(id), t.name .. " " .. id .. " is a boss")
    end
  end
  return byKey
end

-- The team as the battle has it.
local function team(id)
  local foe = require("src.core.game3.scripting.trainers").foeFromId(id)
  return require("src.mods.Runtime").call("trainer.party", function(_, _, party) return party end,
    foe.trainerClass, id, require("src.mods.Gen3Compat").partyNames(foe.party))
end

local function listOf(party, data)
  local out = {}
  for i, mon in ipairs(party) do
    out[i] = ("%s %d @%s (%s)"):format(mon.species, mon.level, tostring(mon.heldItem or "-"),
      table.concat(data.moves(mon), ", "))
  end
  return table.concat(out, "\n    ")
end

-- What is wrong with a POKeMON of theirs, or nil.
local function problemOf(ex, mon, badges)
  local data, taught = ex.gameData(), nil
  for _, move in ipairs(data.moves(mon)) do
    local how = ex.Legal.how(mon.species, mon.level, move, data)
    if not how then return mon.species .. " cannot have " .. move end
    if how ~= "level" and not ex.Known.allowed(move, { data = data, badges = badges }) then taught = move end
  end
  if taught then return mon.species .. "'s " .. taught .. " is too strong for " .. badges .. " badges" end
  return #data.moves(mon) < 4 and mon.species .. " has less than four moves" or nil
end

local function checkTeam(ex, key, id, badges)
  local rom = require("src.core.game3.scripting.trainers").get(id).party
  setBadges(badges)
  ex.setOption("difficulty", "normal")
  local normal = team(id)
  check(#normal == #rom and not (normal[1].evs and (normal[1].evs.hp or 0) > 0), key .. ": NORMAL leaves them alone")
  for _, difficulty in ipairs({ "hard", "ultra" }) do
    ex.setOption("difficulty", difficulty)
    local party = team(id)
    local wanted = #rom
    for _, row in ipairs(ex.Teams.extrasOf("rocket", key) or {}) do
      wanted = wanted + ((difficulty == "ultra" or row.hard) and 1 or 0)
    end
    check(#party == wanted and wanted <= MOST, ("%s: %d on %s, %d wanted"):format(key, #party, difficulty, wanted))
    for _, mon in ipairs(party) do
      local problem = problemOf(ex, mon, badges)
      check(not problem and mon.adv_row, ("%s on %s: %s"):format(key, difficulty, problem or "a row is missing"))
    end
    if difficulty == "ultra" then print("[team] " .. key .. "\n    " .. listOf(party, ex.gameData())) end
  end
end

-- The two of the SAFARI ZONE's gate at once, against two of level 60.
local PAIR = { "JESSIE SEVIPER DUSTOX MEOWTH 32", "JAMES CACNEA CHIMECHO 32" }
-- What they are at that level: MEOWTH, the one that talks, stays as it is.
local WRITTEN = "SEVIPER DUSTOX MEOWTH CACTURNE GYARADOS CHIMECHO"

local function battleOfTwo(game, ex, byKey)
  local U, G3 = require("tests.drivers.util"), require("src.mods.Gen3Compat")
  local Runtime, Bridge = require("src.core.game3.runtime"), require("src.core.game3.battle_bridge")
  local Battle, Party = require("src.core.game3.battle"), require("src.core.game3.party")
  local session = Runtime.getSession()
  session.party = {}
  for _ = 1, 2 do Party.giveMon(session, G3.speciesId("SWAMPERT"), 60, "PLAYER") end
  setBadges(8)
  ex.setOption("difficulty", "ultra")
  ex.setOption("levelScaling", "bosses")
  local foe = require("src.core.game3.scripting.trainers").foeFromId(byKey[PAIR[1]])
  local started, why = Bridge.start(Runtime._mod, game, foe, { wild = false, twoOpponents = true, double = true,
    trainerId = byKey[PAIR[1]], trainerIdB = byKey[PAIR[2]] })
  if not check(started, "the battle of two starts " .. tostring(why or "")) then return end
  for _ = 1, 3000 do
    if Battle.isActive() and Battle.getState() then break end
    U.wait(1)
  end
  local names, trained, lowest = {}, 0, 100
  for i, mon in ipairs(Battle.getState().foeParty) do
    names[i] = G3.speciesName(mon.species)
    lowest = math.min(lowest, mon.level)
    if (mon.evs and (mon.evs.hp or 0) + (mon.evs.spe or 0) + (mon.evs.atk or 0) + (mon.evs.spa or 0) or 0) > 0 then
      trained = trained + 1
    end
  end
  check(table.concat(names, " ") == WRITTEN, "both teams: " .. table.concat(names, " "))
  check(trained == 6, trained .. " of 6 trained")
  check(lowest > 32, "raised as bosses: level " .. lowest)
  U.wait(400)
  U.shot(game, (os.getenv("POKEPORT_SHOT_DIR") or "/tmp") .. "/rocket-" .. VERSION .. ".png")
end

-- MT. MOON's two against one of level 30: evolved, and without the attacks of a
-- start of a game.
local OUTGROWN = { VINE_WHIP = true, SMOG = true, WRAP = true, SCRATCH = true, LICK = true }
local MT_MOON = {
  ["JESSIE EKANS MEOWTH 12"] = "ARBOK LICKITUNG MEOWTH",
  ["JAMES KOFFING 13"] = "VICTREEBEL ARCANINE KOFFING",
}

local function raisedALittle(ex, byKey)
  local G3, session = require("src.mods.Gen3Compat"), require("src.core.game3.runtime").getSession()
  session.party = {}
  require("src.core.game3.party").giveMon(session, G3.speciesId("SWAMPERT"), 30, "PLAYER")
  setBadges(1)
  ex.setOption("difficulty", "ultra")
  ex.setOption("levelScaling", "bosses")
  for key, wanted in pairs(MT_MOON) do
    local party, names, data = team(byKey[key]), {}, ex.gameData()
    for i, mon in ipairs(party) do
      names[i] = mon.species
      for _, move in ipairs(data.moves(mon)) do
        check(not OUTGROWN[move], mon.species .. " still has " .. move)
        check(ex.Legal.how(mon.species, mon.level, move, data), mon.species .. " cannot have " .. move)
      end
    end
    print("[raised] " .. key .. "\n    " .. listOf(party, data))
    check(table.concat(names, " ") == wanted, key .. " raised: " .. table.concat(names, " "))
  end
  ex.setOption("levelScaling", "off")
end

return function(game)
  local ok, err = xpcall(function()
    local ex = start(game)
    if not ex then return end
    local byKey = everyOne(ex)
    local wanted, isJohto = {}, byKey["JESSIE EKANS MEOWTH 14"] ~= nil
    print("[info] Johto " .. (isJohto and "is" or "is not") .. " in A Tale Across the Sea")
    for key, badges in pairs(BADGES) do wanted[key] = badges end
    for key, badges in pairs(isJohto and JOHTO or {}) do wanted[key] = badges end
    for key in pairs(byKey) do check(wanted[key], key .. " has no written team here") end
    for key, badges in pairs(wanted) do
      if check(byKey[key], key .. " is nobody") then checkTeam(ex, key, byKey[key], badges) end
    end
    if byKey["JAMES KOFFING 13"] then raisedALittle(ex, byKey) end
    if byKey[PAIR[1]] and byKey[PAIR[2]] then battleOfTwo(game, ex, byKey) end
  end, debug.traceback)
  if not ok then check(false, tostring(err)) end
  print(("%s: %d/%d checks passed"):format(VERSION, checks - fails, checks))
  love.event.quit(fails == 0 and 0 or 1)
end
