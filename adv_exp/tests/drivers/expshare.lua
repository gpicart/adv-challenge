-- Driver: EXP SHARE and EXP RATE on the real game (tools/driver.sh):
--
--   VERSION=emerald|ruby|sapphire|firered|leafgreen tools/driver.sh adv_exp/tests/drivers/expshare.lua
--
-- Starts a new game and pays awards through the engine's own awardFoe
-- (one and two fighters, wild and trainer, singles and doubles, a held
-- Exp. Share, a Lucky Egg, a fainted Pokemon, an Egg, LEVEL CAP) for every
-- value, then wins two real wild battles and reads their messages: the
-- rest's line once, before the rest's level-up.  Prints PASS/FAIL lines
-- and quits with the count.
local VERSION = os.getenv("ADV_DRIVER_VERSION") or "?"
local SHOTS = os.getenv("POKEPORT_SHOT_DIR") or "/tmp"
local LINE = "The rest of your team"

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

  local function awards(exports, session)
    local Party = require("src.core.game3.party")
    local Pokemon = require("src.core.game3.pokemon")
    local Experience = require("src.core.game3.battle.experience")
    local HeldItems = require("src.core.game3.battle.held_items")
    local RATTATA, GEODUDE = 19, 74
    local whole = math.floor(Experience.expYield(GEODUDE) * 20 / 7)
    -- The item that has a hold effect.
    local function holding(effect)
      for id = 1, 376 do if HeldItems.effectOf(id) == effect then return id end end
    end
    local SHARE, EGG = holding(HeldItems.HOLD.EXP_SHARE), holding(HeldItems.HOLD.LUCKY_EGG)
    -- Six Rattata at level 30; `edit` changes them.  Answers what each slot
    -- gained and the awards.
    local function pay(opts, edit)
      session.party = {}
      for _ = 1, 6 do Party.giveMon(session, RATTATA, 30) end
      local party = session.party
      for _, mon in ipairs(party) do Experience.syncExpToLevel(mon) end
      if edit then edit(party) end
      local before = {}
      for i, mon in ipairs(party) do before[i] = mon.exp end
      local slots = {}
      for _, slot in ipairs(opts.fought or { 1 }) do slots[slot] = true end
      local st = { wild = not opts.trainer, session = session, playerParty = party, double = opts.double,
        playerHalf = opts.playerHalf, player = { partyIndex = 1, mon = party[1] }, absent = {} }
      if opts.double then st.battlers = { [0] = st.player, [2] = { partyIndex = 2, mon = party[2] } } end
      local out = Experience.awardFoe(st, { species = GEODUDE, participants = slots,
        mon = { species = GEODUDE, level = 20 } }, { trainer = opts.trainer or false })
      local got = {}
      for i, mon in ipairs(party) do got[i] = mon.exp - before[i] end
      return table.concat(got, ","), out, party
    end
    local function set(share, rate)
      exports.setOption("expShare", share)
      exports.setOption("expRate", rate or "100")
    end
    local function expect(got, want, msg) check(got == want, msg .. ": " .. got .. " (want " .. want .. ")") end
    local function row(a, b, c, d, e, f) return table.concat({ a, b, c, d, e, f }, ",") end
    local half, quarter = math.floor(whole / 2), math.floor(whole / 4)
    local boosted = math.floor(whole * 150 / 100)
    local function hold(slot, item) return function(party) party[slot].item, party[slot].heldItem = item, item end end

    set("game")
    expect(pay({}), row(whole, 0, 0, 0, 0, 0), "GAME, one fighter")
    expect(pay({ fought = { 1, 2 } }), row(half, half, 0, 0, 0, 0), "GAME, two fighters split")
    expect(pay({}, hold(3, SHARE)), row(half, 0, half, 0, 0, 0), "GAME, held Exp. Share")
    set("game", "50")
    expect(pay({}), row(half, 0, 0, 0, 0, 0), "GAME at 50%")

    set("gen6")
    local got, out, party = pay({ fought = { 3 } })
    expect(got, row(half, half, whole, half, half, half), "GEN 6, slot 3 fought")
    check(#out == 6 and out[1].partyIndex == 3 and out[1].announce ~= false and out[2].announce == false,
      "the fighter is paid first and named, the rest are not")
    local ev = party[1].evs or {}
    local sum = 0
    for _, v in pairs(ev) do sum = sum + (tonumber(v) or 0) end
    check(sum == 1, "the rest get the EVs whole: " .. sum)
    expect(pay({ fought = { 1, 2 } }), row(whole, whole, half, half, half, half), "GEN 6, two fighters, no split")
    expect(pay({ fought = { 1, 2 }, double = true }), row(whole, whole, half, half, half, half), "GEN 6, double")
    expect(pay({ fought = { 1 }, playerHalf = 3 }), row(whole, half, half, 0, 0, 0), "GEN 6, the partner's bench")
    expect(pay({}, hold(3, SHARE)), row(whole, half, half, half, half, half), "GEN 6, held Exp. Share does nothing")
    expect(pay({ trainer = true }), row(boosted, math.floor(boosted / 2), math.floor(boosted / 2),
      math.floor(boosted / 2), math.floor(boosted / 2), math.floor(boosted / 2)), "GEN 6, trainer battle")
    expect(pay({}, hold(2, EGG)), row(whole, math.floor(boosted / 2), half, half, half, half), "GEN 6, Lucky Egg")
    expect(pay({}, function(p) p[2].hp = 0; p[3].isEgg = true end), row(whole, 0, 0, half, half, half),
      "GEN 6, fainted and Egg")

    set("reduced")
    expect(pay({}), row(whole, quarter, quarter, quarter, quarter, quarter), "GEN 6 REDUCED")
    set("reduced", "50")
    local slow = math.floor(quarter / 2)
    expect(pay({}), row(half, slow, slow, slow, slow, slow), "GEN 6 REDUCED at 50%")
    exports.setOption("levelCap", "on")
    expect(pay({}), row(0, 0, 0, 0, 0, 0), "past LEVEL CAP: nobody")
    exports.setOption("levelCap", "off")
    set("game")
    expect(pay({}, hold(3, SHARE)), row(half, 0, half, 0, 0, 0), "back to GAME: the held Exp. Share works again")
    check(Pokemon.isEgg(session.party[3]) == false, "party left whole")
  end

  -- A real wild battle won by slot 1; answers its EXP messages in order.
  local function fight(tag)
    local Runtime = require("src.core.game3.runtime")
    local BattleBridge = require("src.core.game3.battle_bridge")
    local Battle = require("src.core.game3.battle")
    local Ui = require("src.core.game3.battle.ui")
    local said, push, shotDone = {}, Ui.push, false
    Ui.push = function(text, ...)
      said[#said + 1] = tostring(text)
      return push(text, ...)
    end
    BattleBridge.startWild(Runtime._mod, game, { species = 129, level = 12 }, {})
    check(untilTrue(function() return Battle.isActive() end, 600), tag .. ": battle active")
    local done = untilTrue(function()
      if not Battle.isActive() then return true end
      if not shotDone and said[#said] and said[#said]:find(LINE, 1, true) then
        wait(150)
        U.shot(game, SHOTS .. "/" .. VERSION .. "-expshare-" .. tag .. ".png")
        shotDone = true
      end
      U.tap(game, "a")
      wait(8)
      return false
    end, 1500)
    Ui.push = push
    check(done, tag .. ": battle over")
    wait(60)
    local at, lines, level = nil, 0, nil
    for i, text in ipairs(said) do
      if text:find(LINE, 1, true) then at, lines = i, lines + 1 end
      if text:find("grew to", 1, true) then level = i end
      if text:find("EXP", 1, true) or text:find("grew", 1, true) then print("  " .. text:gsub("%s+", " ")) end
    end
    return at, lines, level
  end

  local function battles(exports, session)
    local Party = require("src.core.game3.party")
    local Experience = require("src.core.game3.battle.experience")
    session.party = {}
    for _, level in ipairs({ 40, 10, 10 }) do Party.giveMon(session, 19, level) end
    local mon = session.party[2]
    mon.exp = Experience.expForLevel(Experience.growthRate(mon), 11) - 1
    exports.setOption("expShare", "gen6")
    local at, lines, level = fight("gen6")
    check(lines == 1, "GEN 6: the rest's line once: " .. lines)
    check(at and level and at < level, "and before the rest's level-up")
    check(mon.level == 11, "the bench levels up: Lv" .. tostring(mon.level))
    exports.setOption("expShare", "game")
    local exp = mon.exp
    session.party[1].hp = session.party[1].maxHp
    at = fight("game")
    check(at == nil and mon.exp == exp, "GAME: no line, the bench earns nothing")
  end

  local ok, err = xpcall(function()
    local Runtime = require("src.core.game3.runtime")
    if not check(untilTrue(function() return game.phase == "boot" and game.boot end), "boot reached") then return end
    local exports = dofile(os.getenv("ADV_MODS_ROOT") .. "/shared/tests/pack.lua")(game)
    if not check(exports ~= nil, "adv_exp loaded") then return end
    game:_handleBootAction({ action = "new_game", name = "MAY", gender = 1 })
    if not check(untilTrue(function() return Runtime.getSession() and game.phase == "field" end),
      "field reached") then return end
    wait(60)
    awards(exports, Runtime.getSession())
    battles(exports, Runtime.getSession())
  end, debug.traceback)
  if not ok then check(false, "driver error: " .. tostring(err)) end
  finish()
end
