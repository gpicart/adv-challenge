-- Driver: WILD SCALING with Vivid Worlds, whose wild Pokemon are on the map
-- before their battle (tools/driver.sh).  Its folder, unpacked from its own
-- Release, goes after the driver:
--
--   VERSION=emerald|ruby|sapphire|firered|leafgreen \
--     tools/driver.sh adv_scaling/tests/drivers/vivid_worlds.lua <wilds_of_hoenn folder>
--
-- LAND and AWAY change the two maps it uses.  With the mods of Advance Dex as
-- more folders it also looks at the guests of WILD and the DexNav's chain.
--
-- With three Pokemon at level 60, the ones that appear are raised and evolved
-- there, and touching one fights that same one; many of the map's own rolls
-- then come out as a battle would raise them.  Screenshots go to SHOT_DIR.
-- Prints PASS/FAIL lines and quits with the count.
local VERSION = os.getenv("ADV_DRIVER_VERSION") or "?"
local SHOTS = os.getenv("POKEPORT_SHOT_DIR") or "/tmp"
local KANTO = VERSION == "firered" or VERSION == "leafgreen"
local PREFIX = KANTO and "FR_" or VERSION == "emerald" and "EM_" or VERSION == "ruby" and "RU_" or "SA_"
local LAND = os.getenv("LAND") or KANTO and "FR_ROUTE_6" or PREFIX .. "ROUTE117"
local AWAY = os.getenv("AWAY") or KANTO and "FR_ROUTE_5" or PREFIX .. "ROUTE118"
local SEEN = { wildsOfHoenn = true, speciesLocked = true }

return function(game)
  local fails, checks = 0, 0
  local function check(cond, msg)
    checks = checks + 1
    if not cond then fails = fails + 1 end
    print((cond and "PASS " or "FAIL ") .. VERSION .. ": " .. msg)
    return cond
  end
  local function finish()
    print(("%s: %d/%d checks passed"):format(VERSION, checks - fails, checks))
    love.event.quit(fails == 0 and 0 or 1)
  end
  local U = require("tests.drivers.util")
  local function untilTrue(fn, limit)
    for _ = 1, limit or 1500 do
      if fn() then return true end
      U.wait(1)
    end
    return false
  end
  local Runtime = require("src.core.game3.runtime")
  local Battle = require("src.core.game3.battle")
  local Bridge = require("src.core.game3.battle_bridge")
  local Encounters = require("src.core.game3.encounters")
  local Map = require("src.core.game3.map")
  local Party = require("src.core.game3.party")
  local Player = require("src.core.game3.player")
  local Pokemon = require("src.core.game3.pokemon")
  local Warp = require("src.core.game3.warp")
  local session, vivid, scaling, grass

  local function goTo(map, cell)
    Warp.request(Runtime._mod, game, map, cell and cell.x or 8, cell and cell.y or 8, "down", {})
    untilTrue(function() return Map.current == map and not Warp.isBusy() end)
    U.wait(60)
  end

  -- The ones on the map that can be fought: not a group's other members.
  local function onMap()
    local out = {}
    for _, e in pairs(vivid.spawnManager.entities) do
      if not e.rider and not e.roamer then out[#out + 1] = e end
    end
    return out
  end

  -- A map entered anew, among its grass, with WILD SCALING at `value`.
  local function fill(value)
    scaling.setOption("wildScaling", value)
    if not grass then
      goTo(LAND)
      local cells = vivid.spawnManager.source:eligibleCells("land")
      grass = cells[math.ceil(#cells / 2)]
    end
    goTo(AWAY)
    goTo(LAND, grass)
    untilTrue(function() return #onMap() >= 4 end, 6000)
    return onMap()
  end

  -- The lowest and the highest level of `list` in the grass: a water's own
  -- levels are up to thirty apart.
  local function levels(list)
    local low, high = 100, 0
    for _, e in ipairs(list) do
      if e.terrain == "land" then low, high = math.min(low, e.level), math.max(high, e.level) end
    end
    return low, high
  end

  -- Touching `entity`: the one in the battle is the one on the map.
  local function fightSame(entity, what)
    local species, level, personality = entity.species, entity.level, entity.personality
    vivid.battleTrigger:onPlayerBumped(entity)
    if not check(untilTrue(Battle.isActive, 900), "touching it starts its battle") then return end
    local foe = Battle.getState().enemy.mon
    check(foe.species == species and foe.level == level and foe.personality == personality,
      ("%s: %s Lv%d on the map, %s Lv%d in the battle"):format(what, Pokemon.keyName(species), level,
        Pokemon.keyName(foe.species), foe.level))
    U.wait(420)
    U.still(game, ("%s/%s-scaled-battle.png"):format(SHOTS, VERSION))
    Bridge.finishPending("win")
    untilTrue(function() return not Battle.isActive() end)
    U.wait(80)
  end

  local function evolvedOne(list)
    for _, e in ipairs(list) do if scaling.rolledSpecies(e) then return e end end
  end

  local function seenRaised()
    local list = fill("on")
    local low, high = levels(list)
    check(#list >= 4 and low >= 40 and high <= 50 and high > 0,
      ("ON: %d on the map, in the grass Lv%d to Lv%d"):format(#list, low, high))
    U.wait(200)
    U.still(game, ("%s/%s-scaled-map.png"):format(SHOTS, VERSION))
    local entity = evolvedOne(onMap())
    if check(entity ~= nil, "one of them came evolved") then fightSame(entity, "ON") end
  end

  local function seenAsRolled()
    local list = fill("off")
    local _, high = levels(list)
    check(#list >= 4 and high < 40, ("OFF: %d on the map, in the grass up to Lv%d"):format(#list, high))
    scaling.setOption("wildScaling", "on")
    fightSame(onMap()[1], "seen with OFF, fought with ON")
  end

  -- `n` rolls of the map, each placed the way Vivid Worlds places one and
  -- raised the way a battle would: how many differ, how many evolved, and how
  -- many changed again in their battle.
  local function compare(n)
    local start, count = Bridge.start, { differ = 0, evolved = 0, changed = 0, low = 100 }
    local function battle(species, level, personality, opts)
      local wild = { species = species, level = level, personality = personality }
      Bridge.startWild(nil, game, wild, opts)
      return wild
    end
    Bridge.start = function() return true end
    for _ = 1, n do
      local roll = Encounters.rollSweetScent(Map.current, "land")
      local e = vivid.spawnManager:placePhenomenon("land", Player.cellX or 0, Player.cellY or 0, roll.species,
        roll.level)
      local plain = battle(roll.species, roll.level, e.personality, {})
      local seen = battle(e.species, e.level, e.personality, SEEN)
      if e.species ~= plain.species or e.level ~= plain.level then count.differ = count.differ + 1 end
      if e.species ~= roll.species then count.evolved = count.evolved + 1 end
      if seen.species ~= e.species or seen.level ~= e.level then count.changed = count.changed + 1 end
      count.low = math.min(count.low, e.level)
      vivid.spawnManager:despawn(e.id)
    end
    Bridge.start = start
    return count
  end

  local function rolls(what)
    scaling.setOption("wildScaling", "on")
    local count = compare(400)
    check(count.differ == 0 and count.changed == 0 and count.evolved > 0 and count.low >= 40,
      ("%s, 400 rolls: %d not as a battle raises them, %d changed in it, %d evolved, from Lv%d"):format(what,
        count.differ, count.changed, count.evolved, count.low))
  end

  local function guests()
    local wild = game.mods.exports.adv_wild
    if not wild then return end
    wild.setOption("wild", "national")
    wild.tests.wild.guests = true
    rolls("WILD's guests")
    wild.tests.wild.guests = nil
  end

  -- A chain of a species goes on with the ones that came evolved.
  local function chain()
    local dexNav = game.mods.exports.adv_dexnav
    if not dexNav then return end
    local entity = evolvedOne(fill("on"))
    if not check(entity ~= nil, "one that came evolved, for the chain") then return end
    local species = scaling.rolledSpecies(entity)
    dexNav.tests.setChain(species, 4)
    fightSame(entity, "a chain")
    check(dexNav.tests.chain(species) == 5, ("the chain of %s goes on: %d"):format(Pokemon.keyName(species),
      dexNav.tests.chain(species)))
  end

  local ok, err = xpcall(function()
    if not check(untilTrue(function() return game.phase == "boot" and game.boot end), "boot reached") then return end
    game:_handleBootAction({ action = "new_game", name = "MAY", gender = 1 })
    if not check(untilTrue(function() return Runtime.getSession() and game.phase == "field" end),
      "field reached") then return end
    session, vivid, scaling = Runtime.getSession(), game.mods.exports.wilds_of_hoenn, game.mods.exports.adv_scaling
    if not check(vivid and vivid.engineReady, "Vivid Worlds is on") then return end
    for _ = 1, 3 do Party.giveMon(session, 25, 60) end
    seenRaised()
    seenAsRolled()
    rolls("the map's own")
    guests()
    chain()
  end, debug.traceback)
  if not ok then check(false, "driver error: " .. tostring(err)) end
  finish()
end
