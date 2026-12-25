-- Driver: LEVEL CAP on the real game (tools/driver.sh):
--
--   VERSION=emerald|ruby|sapphire|firered|leafgreen tools/driver.sh adv_exp/tests/drivers/levelcap.lua
--
-- Starts a new game and checks the aces read from the ROM, the cap by
-- badge count (badge flags set by hand), no cap after the champion, the
-- CHALLENGE row's "LV n", a Rare Candy at and below the cap, and two real
-- wild battles won by a Pokemon one level under the cap: the first stops
-- its EXP at the cap, the second pays nothing.  Prints PASS/FAIL lines and
-- quits with the count.
local VERSION = os.getenv("ADV_DRIVER_VERSION") or "?"
local SHOTS = os.getenv("POKEPORT_SHOT_DIR") or "/tmp"

-- The aces as read from the ROMs (2026-12-24), 8 leaders then the champion.
local ACES = {
  emerald = { 15, 19, 24, 29, 31, 33, 42, 46, 58 },
  ruby = { 15, 18, 23, 28, 31, 33, 42, 43, 58 },
  firered = { 14, 21, 24, 29, 43, 43, 47, 50, 63 },
}
ACES.leafgreen, ACES.sapphire = ACES.firered, ACES.ruby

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
    if not check(exports ~= nil and exports.LevelCap ~= nil, "adv_exp loaded") then return end
    game:_handleBootAction({ action = "new_game", name = "MAY", gender = 1 })
    if not check(untilTrue(function() return Runtime.getSession() and game.phase == "field" end),
      "field reached") then return end
    wait(60)

    local session = Runtime.getSession()
    local Party = require("src.core.game3.party")
    local Pokemon = require("src.core.game3.pokemon")
    local Experience = require("src.core.game3.battle.experience")
    local ItemUse = require("src.core.game3.item_use")
    local Flags = require("src.core.game3.scripting.flags")
    local Space = require("src.core.game3.scripting.space")
    local Constants = require("src.core.game3.constants")
    local C = Constants.of(Constants.versionOf(session))
    local want = ACES[VERSION]
    local function setFlag(name, on) Flags.setFlag(Space.getStore(), nil, C:require("flags", name), on) end

    local aces = exports.LevelCap.aces()
    check(aces and table.concat(aces, ",") == table.concat(want, ","),
      "aces from the ROM: " .. tostring(aces and table.concat(aces, ",")))

    exports.setOption("levelCap", "off")
    check(exports.levelCap() == nil, "OFF: no cap")
    exports.setOption("levelCap", "on")
    check(exports.levelCap() == want[1], "ON, no badge: " .. tostring(exports.levelCap()))
    for i = 1, 3 do setFlag(("FLAG_BADGE%02d_GET"):format(i), true) end
    check(exports.levelCap() == want[4], "3 badges: " .. tostring(exports.levelCap()))
    for i = 4, 8 do setFlag(("FLAG_BADGE%02d_GET"):format(i), true) end
    check(exports.levelCap() == want[9], "8 badges: the champion's " .. tostring(exports.levelCap()))
    setFlag("FLAG_SYS_GAME_CLEAR", true)
    check(exports.levelCap() == nil, "champion beaten: no cap")
    setFlag("FLAG_SYS_GAME_CLEAR", false)
    for i = 1, 8 do setFlag(("FLAG_BADGE%02d_GET"):format(i), false) end
    local cap = exports.levelCap()
    check(cap == want[1], "badges taken back: " .. tostring(cap))

    -- The CHALLENGE row shows the cap.
    local rows = game.mods and require("src.mods.Runtime").call("ui.options.rows",
      function(_, r) return r end, game, {}) or {}
    local capRow
    for _, row in ipairs(rows) do if row.id == "adv_challenge.levelCap" then capRow = row end end
    local shown = capRow and capRow.value({ game = game })
    check(shown == "ON LV " .. cap, "row shows " .. tostring(shown))

    -- Rare Candy: one under the cap works, at the cap it does nothing.
    session.party = {}
    Party.giveMon(session, Pokemon.speciesFromName("RATTATA") or 19, cap - 1)
    local mon = session.party[1]
    local used = ItemUse.useRareCandy(session, mon)
    check(used == true and mon.level == cap, "Rare Candy to the cap: Lv" .. tostring(mon.level))
    used = ItemUse.useRareCandy(session, mon)
    check(used == false and mon.level == cap, "Rare Candy at the cap: no effect")
    exports.setOption("levelCap", "off")
    used = ItemUse.useRareCandy(session, mon)
    check(used == true and mon.level == cap + 1, "OFF: Rare Candy past it")
    exports.setOption("levelCap", "on")

    -- Two real wild battles won by a Pokemon one level under the cap, a
    -- few points from it.
    session.party = {}
    Party.giveMon(session, Pokemon.speciesFromName("RATTATA") or 19, cap - 1)
    mon = session.party[1]
    mon.moves[1] = 33 -- Tackle: A alone wins, whatever the level-up list says
    local growth = Experience.growthRate(mon)
    local capExp = Experience.expForLevel(growth, cap)
    mon.exp = capExp - 5
    local BattleBridge = require("src.core.game3.battle_bridge")
    local Battle = require("src.core.game3.battle")
    local foeSpecies = Pokemon.speciesFromName("MAGIKARP") or 129
    local function fight(tag)
      mon.hp = mon.maxHp
      BattleBridge.startWild(Runtime._mod, game, { species = foeSpecies, level = 8 }, {})
      if not check(untilTrue(function() return Battle.isActive() end, 600), tag .. ": battle active") then return end
      local done = untilTrue(function()
        if not Battle.isActive() then return true end
        U.tap(game, "a")
        wait(20)
        return false
      end, 600)
      check(done, tag .. ": battle over")
      wait(60)
    end
    fight("first battle")
    check(mon.level == cap and mon.exp == capExp,
      ("first battle: Lv%d, exp %d (cap's first point %d)"):format(mon.level, mon.exp, capExp))
    fight("second battle")
    check(mon.level == cap and mon.exp == capExp, ("second battle: still Lv%d, exp %d"):format(mon.level, mon.exp))
    exports.setOption("levelCap", "off")
    fight("battle with LEVEL CAP OFF")
    check(mon.exp > capExp, "OFF: EXP again (" .. mon.exp .. ")")
    U.shot(game, SHOTS .. "/" .. VERSION .. "-levelcap.png")
  end, debug.traceback)
  if not ok then check(false, "driver error: " .. tostring(err)) end
  finish()
end
