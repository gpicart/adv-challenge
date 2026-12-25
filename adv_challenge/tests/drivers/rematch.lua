-- Driver: REMATCH on the real game (tools/driver.sh):
--
--   VERSION=emerald|ruby|sapphire|firered|leafgreen tools/driver.sh adv_challenge/tests/drivers/rematch.lua
--
-- Marks trainers as beaten and talks to them with A, as a player: a single
-- trainer (OFF: only their line; NO: no battle; YES: a battle at the
-- reference - 5 with their last beaten team, paid, and the question again
-- after it), the game's own rematch when it is ready (Hoenn), one not beaten
-- yet, a pair (with one Pokemon and with three), and a leader, who never
-- asks.  Prints PASS/FAIL lines and quits with the count.
local VERSION = os.getenv("ADV_DRIVER_VERSION") or "?"
local SHOTS = os.getenv("POKEPORT_SHOT_DIR") or "/tmp"

local HOENN = { route = "ROUTE102", leader = "RUSTBORO_CITY_GYM" }
local KANTO = { route = "FR_ROUTE_3", leader = "FR_PEWTER_CITY_GYM" }
local CASE = ({ firered = KANTO, leafgreen = KANTO })[VERSION] or HOENN
local ORDINARY = { [0] = true, [1] = true, [2] = true }
-- "Will you change Pokemon?": B, or the party screen opens.
local SHIFT = { shift_prompt = true, switching = true }
local PAIR = { [4] = true, [6] = true, [8] = true }

return function(game)
  local fails, checks = 0, 0
  local U = require("tests.drivers.util")
  local function g3(name) return require("src.core.game3." .. name) end
  local function check(cond, msg)
    checks = checks + 1
    if not cond then fails = fails + 1 end
    print((cond and "PASS " or "FAIL ") .. VERSION .. ": " .. msg)
    return cond
  end
  local function untilTrue(fn, limit)
    for _ = 1, limit or 1500 do
      if fn() then return true end
      U.wait(1)
    end
    return false
  end

  local function run()
    local Runtime, Party, Flags = g3("runtime"), g3("party"), g3("scripting.flags")
    local Space, Map, Warp = g3("scripting.space"), g3("map"), g3("warp")
    local Player, Battle, Trainers = g3("player"), g3("battle"), g3("scripting.trainers")
    local Choice = require("src.ui.game3.choice")
    if not check(untilTrue(function() return game.phase == "boot" and game.boot end), "boot reached") then return end
    local exports = game.mods.exports.adv_challenge
    game:_handleBootAction({ action = "new_game", name = "MAY", gender = 1 })
    if not check(untilTrue(function() return Runtime.getSession() and game.phase == "field" end),
      "field reached") then return end
    U.wait(60)
    local session = Runtime.getSession()
    local bundle = Space.ensureBundle()

    local function party(n)
      session.party = {}
      for i = 1, n do
        -- Snorlax, hard to knock out, with Surf, which hits everyone.
        Party.giveMon(session, 143, 60)
        session.party[i].moves[1] = 57
      end
    end
    local function beat(id, on) Flags.setTrainerDefeated(Space.getStore(), nil, id, on ~= false) end
    local function battleRow(person)
      for _, row in ipairs(bundle.scripts[person.scriptKey] or {}) do
        if row.op == "trainerbattle" then return row end
      end
    end
    -- The first person with a battle `wanted(row, id)` says yes to, and the
    -- free cell next to them.
    local DELTA = { up = { 0, -1 }, down = { 0, 1 }, left = { -1, 0 }, right = { 1, 0 } }
    local SIDES = { { 0, 1, "up" }, { 0, -1, "down" }, { 1, 0, "left" }, { -1, 0, "right" } }
    local function find(wanted, only)
      local maps = {}
      for map in pairs(bundle.events) do if not only or map == only then maps[#maps + 1] = map end end
      table.sort(maps)
      for _, map in ipairs(maps) do
        for _, person in ipairs(bundle.events[map].objects or {}) do
          local row = battleRow(person)
          local id = row and tonumber(row.trainer or row[1])
          if id and wanted(row, id) then return { map = map, person = person, id = id } end
        end
      end
    end
    local function stand(target, side)
      Warp.request(Runtime._mod, game, target.map, target.person.x + side[1], target.person.y + side[2], side[3])
      untilTrue(function() return Map.current == target.map and not Warp.isBusy() end)
      U.wait(60)
      Player.facing = side[3]
    end
    local near, goto_ -- who the player stands next to
    -- Some trainers walk about: back to their side when they left.
    local function follow()
      local d = DELTA[Player.facing]
      local eo = g3("objects").at(Player.cellX + d[1], Player.cellY + d[2])
      if near and not (eo and eo.def.scriptKey == near.person.scriptKey) then goto_(near) end
    end
    local function talking() return Space.getVm():isRunning() end
    -- A until the person speaks, then through their lines: does the question
    -- come?  Answers true, false (only lines) or nil (nobody spoke, or a
    -- battle).
    local function asked()
      local spoke = false
      for _ = 1, 10 do
        follow()
        U.tap(game, "a")
        spoke = untilTrue(talking, 30)
        if spoke then break end
      end
      if not spoke then return nil end
      for _ = 1, 250 do
        U.wait(12)
        if Choice.isOpen() then return true end
        if Battle.isActive() then return nil end
        if not talking() then
          -- The question comes on the next frame.
          U.wait(10)
          if not talking() then return false end
        end
        U.tap(game, "a")
      end
      return nil
    end
    -- The person as they stand on the map now: some walk about.
    local function living(target)
      local Objects = g3("objects")
      for _, lid in ipairs(Objects._order) do
        local eo = Objects._byId[lid]
        if eo and eo.def and eo.def.scriptKey == target.person.scriptKey then return eo end
      end
    end
    function goto_(target)
      near = target
      for _, side in ipairs(SIDES) do
        stand(target, side)
        local eo = living(target)
        if eo and not eo.moving and Player.cellX == eo.cellX + side[1] and Player.cellY == eo.cellY + side[2] then
          return true
        end
      end
      return false
    end
    local function foeTop()
      local top = 0
      for _, mon in ipairs(Battle.getState().foeParty) do top = math.max(top, mon.level) end
      return top
    end
    -- One step of a battle: any hit knocks the foe out, which only
    -- splashes, and the player's Pokemon stay healthy and with PP, so it ends
    -- soon.
    local function step()
      local st = Battle.getState()
      for _, mon in ipairs(st and st.foeParty or {}) do
        if (tonumber(mon.hp) or 0) > 1 then mon.hp = 1 end
        for i in ipairs(mon.moves or {}) do mon.moves[i] = 150 end -- Splash
      end
      for _, mon in ipairs(st and st.playerParty or {}) do
        mon.hp = mon.maxHp or mon.hp
        if mon.pp then mon.pp[1] = 15 end
      end
      U.tap(game, (Choice.isOpen() or SHIFT[Battle._phase]) and "b" or "a")
      U.wait(4)
      return not Battle.isActive()
    end
    local function fight()
      U.tap(game, "a")
      if not untilTrue(function() return Battle.isActive() and Battle.getState() end, 3000) then return nil end
      U.wait(120)
      local seen = { id = Battle.getState().trainerId, top = foeTop(), double = Battle.getState().double }
      seen.over = untilTrue(step, 1500)
      if not seen.over then print("stuck", Battle._phase); U.shot(game, SHOTS .. "/stuck-" .. VERSION .. ".png") end
      untilTrue(function() return not Space.getVm():isRunning() and not g3("field").isLocked() end, 900)
      U.wait(60)
      return seen
    end

    for i = 1, 900 do beat(i) end
    party(3)
    local prefix = ({ emerald = "EM_", ruby = "RU_", sapphire = "SA_" })[VERSION] or ""
    local single = find(function(row) return ORDINARY[tonumber(row.type)] end, prefix .. CASE.route)
    if not check(single and goto_(single), "next to a single trainer") then return end
    check(asked() == false, "OFF: only their line")
    exports.setOption("rematch", "trainers")
    if check(asked(), "TRAINERS: \"Battle again?\"") then
      U.wait(20)
      U.shot(game, SHOTS .. "/rematch-" .. VERSION .. ".png")
      U.tap(game, "b")
      U.wait(60)
      check(not Battle.isActive() and not g3("field").isLocked(), "NO: the talk ends and the player walks")
    end
    local money = session.money
    if check(asked(), "asked again") then
      local seen = fight()
      check(seen ~= nil, "YES: a battle")
      if seen then
        check(seen.over, "the battle ends")
        check(seen.top == 55, "its top level is the reference - 5 (" .. seen.top .. ")")
        if CASE == HOENN then
          check(seen.id ~= single.id, ("their last beaten team, not the first (%d, %d)"):format(seen.id, single.id))
        end
        check(session.money > money, ("money %d -> %d"):format(money, session.money))
        check(exports.RematchTalk.fighting(seen.id) == false, "nothing left over")
        check(not g3("field").isLocked(), "the player walks after it")
        check(asked(), "and again, with no limit")
        U.tap(game, "b")
        U.wait(60)
      end
    end

    -- The game's own rematch, when it is ready, goes first (Hoenn).
    if CASE == HOENN then
      party(3)
      local Native = g3(VERSION == "emerald" and "rse.rematch" or "rs.rematch")
      Native.set(session, Native.firstBattleTableId(single.id), 1)
      check(asked() == nil, "the game's own rematch: no question")
      check(untilTrue(function() return Battle.isActive() end), "the game's own rematch: its battle")
      check(exports.RematchTalk.fighting(Battle.getState().trainerId) == false, "not taken for the mod's")
      untilTrue(step, 1500)
      untilTrue(function() return not Space.getVm():isRunning() end, 900)
      U.wait(60)
      check(not Choice.isOpen() and not g3("field").isLocked(), "no question after it")
    end

    -- Not beaten: the first battle, no question.
    party(3)
    beat(single.id, false)
    check(asked() == nil and not exports.RematchTalk.fighting(single.id), "not beaten: no question")
    if check(untilTrue(function() return Battle.isActive() end), "not beaten: the first battle") then
      untilTrue(step, 1500)
      untilTrue(function() return not Space.getVm():isRunning() end, 900)
      U.wait(60)
      check(not Choice.isOpen(), "no question straight after a first win")
    end

    local pair = find(function(row, id)
      return PAIR[tonumber(row.type)] and Trainers.get(id).doubleBattle
    end)
    beat(pair.id)
    if check(goto_(pair), "next to a pair in " .. pair.map) then
      party(1)
      check(asked() == false, "a pair, one Pokemon: no question")
      party(3)
      if check(asked(), "a pair, three Pokemon: the question") then
        local seen = fight()
        check(seen and seen.over and seen.double, "the pair fights a double battle and ends")
      end
    end

    local leader = find(function(_, id)
      return exports.bosses():isBoss(id, Trainers.get(id).class)
    end, prefix .. CASE.leader)
    if check(leader and goto_(leader), "next to a leader") then
      local answer = asked()
      check(answer == false, "a leader does not ask (" .. tostring(answer) .. ")")
    end
  end

  local ok, err = xpcall(run, debug.traceback)
  if not ok then check(false, "driver error: " .. tostring(err)) end
  print(("%s: %d/%d checks passed"):format(VERSION, checks - fails, checks))
  love.event.quit(fails == 0 and 0 or 1)
end
