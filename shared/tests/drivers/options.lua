-- Driver: the CHALLENGE page in the real OPTIONS screen, and its values
-- kept in the save (tools/driver.sh).  Two runs, a fresh process each:
--
--   VERSION=emerald|ruby|sapphire|firered|leafgreen tools/driver.sh shared/tests/drivers/options.lua
--   ADV_PHASE=2 VERSION=... tools/driver.sh shared/tests/drivers/options.lua
--
-- Phase 1 starts a new game, opens OPTIONS, finds the CHALLENGE row after
-- BATTLE OPTIONS, opens its page, checks the eleven rows and their defaults,
-- sets DIFFICULTY to HARD, SCALE FROM to PARTY+BOX, LEVEL CAP to ON
-- (shown with its level), EXP SHARE to GEN 6 REDUCED, EXP RATE to 50%, CATCH EXP to OFF and REMATCH to TRAINERS with
-- the pad, closes and saves.  Phase 2 continues that save and checks
-- those values came back and the rest kept their defaults.  Screenshots go to SHOT_DIR.  Prints
-- PASS/FAIL lines and quits with the count.
local PHASE = os.getenv("ADV_PHASE") or "1"
local VERSION = os.getenv("ADV_DRIVER_VERSION") or "?"
local SHOTS = os.getenv("POKEPORT_SHOT_DIR") or "/tmp"

return function(game)
  local fails, checks = 0, 0
  local function check(cond, msg)
    checks = checks + 1
    if not cond then fails = fails + 1 end
    print((cond and "PASS " or "FAIL ") .. VERSION .. " phase " .. PHASE .. ": " .. msg)
    return cond
  end
  local function finish()
    print(("%s phase %s: %d/%d checks passed"):format(VERSION, PHASE, checks - fails, checks))
    love.event.quit(fails == 0 and 0 or 1)
  end
  local U = require("tests.drivers.util")
  local function wait(n) U.wait(n or 1) end
  local function press(key) U.tap(game, key); U.wait(3) end
  local function shot(name)
    wait(3)
    U.shot(game, SHOTS .. "/" .. VERSION .. "-" .. name .. ".png")
    wait(2)
  end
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
    if not check(exports ~= nil and exports.option ~= nil, "the pack's mods loaded, exports reachable") then return end

    if PHASE == "2" then
      game:_handleBootAction({ action = "continue" })
    else
      game:_handleBootAction({ action = "new_game", name = "MAY", gender = 1 })
    end
    if not check(untilTrue(function() return Runtime.getSession() and game.phase == "field" end),
      "field reached") then return end
    wait(120)
    local Message = require("src.ui.game3.message")
    for _ = 1, 120 do
      if Message.isOpen and Message.isOpen() then press("b") else wait(1) end
    end

    if PHASE == "2" then
      check(exports.option("difficulty") == "hard",
        "DIFFICULTY came back HARD: " .. tostring(exports.option("difficulty")))
      check(exports.option("trainerDex") == "national", "TRAINER DEX came back NATIONAL")
      check(exports.option("scaleFrom") == "boxes", "SCALE FROM came back PARTY+BOX")
      check(exports.option("trainerAi") == "improved", "TRAINER AI kept IMPROVED")
      check(exports.option("levelScaling") == "off", "LEVEL SCALING kept OFF")
      check(exports.option("wildScaling") == "off", "WILD SCALING kept OFF")
      check(exports.option("levelCap") == "on", "LEVEL CAP came back ON")
      check(exports.option("expShare") == "reduced", "EXP SHARE came back GEN 6 REDUCED")
      check(exports.option("expRate") == "50", "EXP RATE came back 50%")
      check(exports.option("catchExp") == "off", "CATCH EXP came back OFF")
      check(exports.option("rematch") == "all", "REMATCH came back ALL")
    else
      check(exports.option("difficulty") == "normal", "a new game starts on NORMAL")
    end

    -- The OPTIONS screen of this game (Emerald's, Ruby and Sapphire's or FireRed's).
    local session = Runtime.getSession()
    local Option = require("src.ui.game3.screens").get("option", session)
    Option.show({ session = session, game = game })
    wait(60)
    local function pages()
      local rse = package.loaded["src.ui.game3.rse.option_menu"]
      if rse and rse._st and rse._st.pages then return rse._st.pages end
      local rs = package.loaded["src.ui.game3.rs.option_menu"]
      if rs then return rs._pages end
      local frlg = package.loaded["src.ui.game3.option_menu"]
      return frlg and frlg._pages
    end
    local function page() local p = pages(); return p and p[#p] end
    if not check(page() ~= nil, "OPTIONS open") then return end
    local top = page()
    local at, battleAt
    for i, row in ipairs(top.rows) do
      if row.id == "group.adv_challenge" then at = i end
      if row.id == "group.battle" then battleAt = i end
    end
    check(at ~= nil and battleAt ~= nil and at == battleAt + 1, "CHALLENGE row right after BATTLE OPTIONS")
    if not at then return end
    check(top.rows[at].label == "CHALLENGE", "row label CHALLENGE")
    check(top.rows[at].value and top.rows[at].value({ game = game }) == "11 OPTIONS", "row shows 11 OPTIONS")
    for _ = 1, 40 do
      if top.index == at then break end
      press(top.index < at and "down" or "up")
    end
    check(top.index == at, "cursor on CHALLENGE")
    shot("phase" .. PHASE .. "-1-top")
    press("a")
    wait(6)
    local p = page()
    if not check(p ~= top and #p.rows == 11, "A opens a page of eleven rows") then return end
    local labels = {}
    for _, row in ipairs(p.rows) do labels[#labels + 1] = row.label end
    check(table.concat(labels, ",") ==
      "TRAINER AI,DIFFICULTY,TRAINER DEX,LEVEL SCALING,WILD SCALING,SCALE FROM,"
      .. "LEVEL CAP,EXP SHARE,EXP RATE,CATCH EXP,REMATCH",
      "rows: " .. table.concat(labels, ","))
    local values = {}
    for _, row in ipairs(p.rows) do values[#values + 1] = row.value and row.value({ game = game }) or "?" end
    local capText = "ON LV " .. tostring(exports.levelCap())
    local want = PHASE == "2" and ("IMPROVED,HARD,NATIONAL,OFF,OFF,PARTY+BOX," .. capText
      .. ",GEN 6 REDUCED,50%,OFF,ALL")
      or "IMPROVED,NORMAL,REGIONAL,OFF,OFF,PARTY,OFF,GAME,100%,ON,OFF"
    check(table.concat(values, ",") == want, "values shown: " .. table.concat(values, ","))
    shot("phase" .. PHASE .. "-2-page")

    if PHASE ~= "2" then
      -- With the pad: down to DIFFICULTY, RIGHT; down to SCALE FROM, RIGHT.
      press("down")
      press("right")
      check(exports.option("difficulty") == "hard", "RIGHT on DIFFICULTY sets HARD")
      press("down")
      press("right")
      check(exports.option("trainerDex") == "national", "RIGHT on TRAINER DEX sets NATIONAL")
      for _ = 1, 3 do press("down") end
      press("right")
      check(exports.option("scaleFrom") == "boxes", "RIGHT on SCALE FROM sets PARTY+BOX")
      press("down")
      press("right")
      check(exports.option("levelCap") == "on", "RIGHT on LEVEL CAP sets ON")
      local capShown = p.rows[7].value({ game = game })
      check(capShown == "ON LV " .. tostring(exports.levelCap()), "LEVEL CAP shows the cap: " .. tostring(capShown))
      shot("phase1-3-changed")
      press("down")
      press("left")
      check(exports.option("expShare") == "reduced", "LEFT on EXP SHARE sets GEN 6 REDUCED")
      shot("phase1-3b-share")
      press("down")
      press("right")
      press("right")
      check(exports.option("expRate") == "50", "RIGHT twice on EXP RATE sets 50%")
      press("down")
      press("right")
      check(exports.option("catchExp") == "off", "RIGHT on CATCH EXP sets OFF")
      press("down")
      press("right")
      check(exports.option("rematch") == "trainers", "RIGHT on REMATCH sets TRAINERS")
      press("right")
      check(exports.option("rematch") == "all", "RIGHT again sets ALL")
      shot("phase1-4-exp")
      press("b")
      press("b")
      untilTrue(function() return not Option.isOpen() end, 120)
      check(not Option.isOpen(), "B closes OPTIONS")
      check(game:saveGame() ~= false, "game saved")
      wait(30)
    end
  end, debug.traceback)
  if not ok then check(false, "driver error: " .. tostring(err)) end
  finish()
end
