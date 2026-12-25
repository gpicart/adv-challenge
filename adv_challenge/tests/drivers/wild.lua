-- Driver: WILD SCALING on the real game's encounter tables
-- (tools/driver.sh):
--
--   VERSION=emerald|ruby|sapphire|firered|leafgreen tools/driver.sh adv_challenge/tests/drivers/wild.lua
--
-- Starts a new game, gives the player three Pokemon at level 40 (reference
-- 40, so an area tops at 30), then raises rolls taken from the ROM's
-- tables (grass, water, Old Rod) the way a battle start does
-- (exports.WildLevels.apply), with each option: OFF, ON, a rare and a
-- common slot, a scripted battle, a legendary, a roamer, the Battle
-- Pyramid, SCALE FROM PARTY+BOX with a level 70 in a box.  Then it starts
-- a real wild battle through BattleBridge.startWild and checks the
-- battle's own Pokemon, with a screenshot.  Prints PASS/FAIL lines and
-- quits with the count.
local VERSION = os.getenv("ADV_DRIVER_VERSION") or "?"
local SHOTS = os.getenv("POKEPORT_SHOT_DIR") or "/tmp"

-- Per game: rolls { map, area, slot, level, want (level), evolves }.  The
-- area's highest level and the slot's species come from the ROM's table.
local CASES = {
  emerald = {
    { map = "MAP_ROUTE101", area = "land", slot = 11, level = 3, want = 30, evolves = true,
      why = "rare grass slot" },
    { map = "MAP_ROUTE101", area = "land", slot = 1, level = 2, want = 29, evolves = true,
      why = "common Wurmple counts 19, past 7" },
    { map = "MAP_ROUTE104", area = "fishing", slot = 1, level = 7, want = 27, evolves = false,
      why = "Old Rod Magikarp counts 17, short of 20" },
    { map = "MAP_ROUTE104", area = "water", slot = 4, level = 27, want = 27, evolves = false,
      why = "water area already tops at 30" },
  },
  firered = {
    { map = "MAP_ROUTE1", area = "land", slot = 11, level = 5, want = 30, evolves = true,
      why = "rare grass slot" },
    { map = "MAP_ROUTE1", area = "land", slot = 5, level = 2, want = 27, evolves = false,
      why = "common Pidgey counts 17, short of 18" },
    { map = "MAP_ROUTE4", area = "fishing", slot = 1, level = 5, want = 30, evolves = true,
      why = "Old Rod Magikarp counts 20" },
    { map = "MAP_ROUTE4", area = "water", slot = 5, level = 37, want = 37, evolves = false,
      why = "water area already tops at 40" },
  },
}
CASES.leafgreen = CASES.firered
-- Ruby and Sapphire hold the same levels in these four places.
CASES.ruby, CASES.sapphire = CASES.emerald, CASES.emerald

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
  local function wait(n) U.wait(n or 1) end
  local function untilTrue(fn, limit)
    for _ = 1, limit or 1500 do
      if fn() then return true end
      wait(1)
    end
    return false
  end

  local ok, err = xpcall(function()
    local Runtime = require("src.core.game3.runtime")
    if not check(untilTrue(function() return game.phase == "boot" and game.boot end), "boot reached") then return end
    local exports = dofile(os.getenv("ADV_MODS_ROOT") .. "/shared/tests/pack.lua")(game)
    if not check(exports ~= nil and exports.WildLevels ~= nil, "adv_challenge loaded") then return end
    game:_handleBootAction({ action = "new_game", name = "MAY", gender = 1 })
    if not check(untilTrue(function() return Runtime.getSession() and game.phase == "field" end),
      "field reached") then return end
    wait(60)

    local session = Runtime.getSession()
    local Party = require("src.core.game3.party")
    local Pokemon = require("src.core.game3.pokemon")
    local Encounters = require("src.core.game3.encounters")
    local cases = CASES[VERSION]
    local homeMap = session.map

    session.party = {}
    for _ = 1, 3 do Party.giveMon(session, Pokemon.speciesFromName("RATTATA") or 19, 40) end
    check(#session.party == 3 and session.party[1].level == 40, "party of three at level 40")

    local function slotOf(case)
      local t = Encounters.tableFor(case.map)
      local area = t and t[case.area]
      local slots = area and (area.slots or area.mons or area)
      return slots and slots[case.slot]
    end
    -- A roll raised as a battle start raises it, on `map`.
    local function raise(enc, battleOpts, map)
      session.map = map or homeMap
      exports.WildLevels.apply(enc, battleOpts or {}, exports.wildOptions())
      session.map = homeMap
      return enc
    end
    local function name(sp) return tostring(Pokemon.keyName(sp)) end

    -- OFF: as rolled.
    exports.setOption("wildScaling", "off")
    local first = cases[1]
    local s1 = slotOf(first)
    if not check(s1 ~= nil, "table slot " .. first.map .. " " .. first.area .. " " .. first.slot) then return end
    local enc = raise({ species = s1.species, level = first.level }, {}, first.map)
    check(enc.level == first.level and enc.species == s1.species, "OFF: as rolled (" .. enc.level .. ")")

    -- ON: each case.
    exports.setOption("wildScaling", "on")
    for _, case in ipairs(cases) do
      local slot = slotOf(case)
      if check(slot ~= nil, "table slot " .. case.map .. " " .. case.area .. " " .. case.slot) then
        enc = raise({ species = slot.species, level = case.level, moves = { 33 } }, {}, case.map)
        check(enc.level == case.want, ("ON: %s %s %d -> %d, want %d (%s)"):format(case.map,
          name(slot.species), case.level, enc.level, case.want, case.why))
        check((enc.species ~= slot.species) == case.evolves, ("ON: %s -> %s, %s"):format(name(slot.species),
          name(enc.species), case.evolves and "evolved" or "not evolved"))
        check(case.want == case.level or enc.moves == nil, "ON: moves left to the battle")
      end
    end

    -- Scripted battles: to 30 (never down), the same species.
    local sudo = Pokemon.speciesFromName("SUDOWOODO") or 185
    enc = raise({ species = sudo, level = 20 }, { wildScripted = true })
    check(enc.level == 30 and enc.species == sudo, "scripted Sudowoodo 20 -> " .. enc.level .. ", same species")
    local legend = Pokemon.speciesFromName(VERSION == "emerald" and "KYOGRE" or "MEWTWO") or 150
    enc = raise({ species = legend, level = 70 }, { legendary = true })
    check(enc.level == 70, "legendary at 70 left at " .. enc.level)
    enc = raise({ species = legend, level = 25, legendary = true }, {})
    check(enc.level == 30, "legendary at 25 (flag on the encounter) -> " .. enc.level)
    -- Left alone.
    enc = raise({ species = s1.species, level = first.level, roamer = true }, {}, first.map)
    check(enc.level == first.level, "roamer left alone")
    enc = raise({ species = s1.species, level = first.level }, { pyramid = true, frontier = true }, first.map)
    check(enc.level == first.level, "Battle Pyramid left alone")
    enc = raise({ species = s1.species, level = first.level }, { tutorialKind = "wally" }, first.map)
    check(enc.level == first.level, "catching tutorial left alone")

    -- SCALE FROM PARTY+BOX: a level 70 in a box -> reference 50, area tops at 40.
    local Storage = require("src.core.game3.storage")
    Storage.ensure(session)
    Party.giveMon(session, Pokemon.speciesFromName("RATTATA") or 19, 70)
    session.storage.boxes[1].mons[1] = table.remove(session.party)
    exports.setOption("scaleFrom", "boxes")
    enc = raise({ species = s1.species, level = first.level }, {}, first.map)
    check(enc.level == first.want + 10, "SCALE FROM PARTY+BOX: " .. enc.level .. ", want " .. (first.want + 10))
    exports.setOption("scaleFrom", "party")

    -- A real wild battle through the engine's own start.
    local BattleBridge = require("src.core.game3.battle_bridge")
    local Battle = require("src.core.game3.battle")
    session.map = first.map
    local started = BattleBridge.startWild(Runtime._mod, game, { species = s1.species, level = first.level }, {})
    check(started == true, "wild battle started")
    check(untilTrue(function() return Battle.isActive() end, 600), "battle active")
    wait(240)
    local st = Battle.getState()
    local wild = st and st.enemy and st.enemy.mon
    check(wild and wild.level == first.want and wild.species ~= s1.species,
      ("battle: %s Lv%s (rolled %s Lv%d)"):format(name(wild and wild.species), tostring(wild and wild.level),
        name(s1.species), first.level))
    check(wild and wild.hp and wild.maxHp and wild.hp == wild.maxHp and wild.maxHp > 40,
      "battle: stats at its level (" .. tostring(wild and wild.maxHp) .. " HP)")
    for _ = 1, 8 do U.tap(game, "a"); wait(60) end
    U.shot(game, SHOTS .. "/" .. VERSION .. "-wild-battle.png")
    wait(5)
  end, debug.traceback)
  if not ok then check(false, "driver error: " .. tostring(err)) end
  finish()
end
