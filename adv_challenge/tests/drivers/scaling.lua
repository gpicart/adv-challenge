-- Driver: LEVEL SCALING and SCALE FROM on the real game's trainers
-- (tools/driver.sh):
--
--   VERSION=emerald|ruby|sapphire|firered|leafgreen tools/driver.sh adv_challenge/tests/drivers/scaling.lua
--
-- Starts a new game, gives the player three Pokemon at level 40, then
-- builds ROM trainers' teams the engine's way (Trainers.foeFromId, then the
-- `trainer.party` hook chain) with each option
-- (OFF, BOSSES, ALL, SCALE FROM PARTY+BOX with a level 70 in a box) and
-- checks the levels, the evolutions, the moves and the untouched first
-- rival battle.  Then it starts a real battle with a raised boss and checks
-- the battle's own Pokemon, with a screenshot.  Prints PASS/FAIL lines and
-- quits with the count.
local VERSION = os.getenv("ADV_DRIVER_VERSION") or "?"
local SHOTS = os.getenv("POKEPORT_SHOT_DIR") or "/tmp"

-- Per game: a leader with its own moves, a leader or boss without, an
-- ordinary trainer, the first rival battle, and two trainers for a
-- two-opponent battle.
local CASES = {
  emerald = {
    leaderMoves = "TRAINER_WALLY_VR_1",
    boss = "TRAINER_ROXANNE_1",
    ordinary = "TRAINER_CALVIN_1",
    firstRival = "TRAINER_MAY_ROUTE_103_MUDKIP",
    pairA = "TRAINER_ROXANNE_1", pairB = "TRAINER_CALVIN_1",
  },
  firered = {
    leaderMoves = "TRAINER_LEADER_BROCK",
    boss = "TRAINER_BOSS_GIOVANNI",
    ordinary = "TRAINER_YOUNGSTER_BEN",
    firstRival = "TRAINER_RIVAL_OAKS_LAB_SQUIRTLE",
    pairA = "TRAINER_LEADER_BROCK", pairB = "TRAINER_YOUNGSTER_BEN",
  },
}
CASES.leafgreen = CASES.firered
CASES.ruby = {
  leaderMoves = "TRAINER_WALLY_1",
  boss = "TRAINER_ROXANNE",
  ordinary = "TRAINER_CALVIN_1",
  firstRival = "TRAINER_MAY_1",
  pairA = "TRAINER_ROXANNE", pairB = "TRAINER_CALVIN_1",
}
CASES.sapphire = CASES.ruby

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
    if not check(exports ~= nil and exports.setOption ~= nil, "adv_challenge loaded") then return end
    game:_handleBootAction({ action = "new_game", name = "MAY", gender = 1 })
    if not check(untilTrue(function() return Runtime.getSession() and game.phase == "field" end),
      "field reached") then return end
    wait(60)

    local session = Runtime.getSession()
    local Party = require("src.core.game3.party")
    local Pokemon = require("src.core.game3.pokemon")
    local Trainers = require("src.core.game3.scripting.trainers")
    local Constants = require("src.core.game3.constants")
    local G3 = require("src.mods.Gen3Compat")
    local ModRuntime = require("src.mods.Runtime")
    local C = Constants.of(Constants.versionOf(session))
    local case = CASES[VERSION]
    local function tid(name) return C:require("trainers", name) end

    -- The player: three Pokemon at 40, nothing else.
    session.party = {}
    for _ = 1, 3 do Party.giveMon(session, Pokemon.speciesFromName("RATTATA") or 19, 40) end
    check(#session.party == 3 and session.party[1].level == 40, "party of three at level 40")

    -- A team as the battle gets it: Trainers.foeFromId, then the hook chain
    -- as battle_bridge.lua's hooked_trainer_party runs it.  Answers the
    -- team and the ROM's record.
    local function chain(name)
      local foe = Trainers.foeFromId(tid(name))
      local out = ModRuntime.call("trainer.party", function(_, _, party) return party end,
        foe.trainerClass, foe.trainerId, G3.partyNames(foe.party))
      return out, Trainers.get(tid(name))
    end
    local function top(party)
      local t = 0
      for _, m in ipairs(party) do t = math.max(t, tonumber(m.level) or 0) end
      return t
    end
    local function romTop(foe) return top(foe.party) end
    local function describe(party)
      local out = {}
      for _, m in ipairs(party) do out[#out + 1] = tostring(m.species) .. " " .. tostring(m.level) end
      return table.concat(out, ", ")
    end

    -- OFF: the ROM's teams.
    exports.setOption("levelScaling", "off")
    local p, foe = chain(case.boss)
    local delta = 42 - romTop(foe)
    check(top(p) == romTop(foe), "OFF: boss at the ROM's levels (" .. describe(p) .. ")")

    -- BOSSES: reference 40 -> bosses to 42, the rest left.
    exports.setOption("levelScaling", "bosses")
    p = chain(case.boss)
    check(top(p) == 42, "BOSSES: boss tops at 42 (" .. describe(p) .. ")")
    -- Its own moves (both bosses have some): kept, plus up to two met on
    -- the way.
    for i, m in ipairs(p) do
      local rom = foe.party[i].moves or {}
      local have, new, names = {}, 0, {}
      for _, id in ipairs(m.moves or {}) do
        local n = G3.moveId(type(id) == "table" and id.id or id)
        have[n] = true
        names[#names + 1] = tostring(G3.moveName(n))
      end
      local old = {}
      for _, id in ipairs(rom) do old[id] = true end
      for id in pairs(have) do if not old[id] then new = new + 1 end end
      check(#rom == 0 or (new >= 1 and new <= 2),
        ("BOSSES: member %d learned %d on the way (%s)"):format(i, new, table.concat(names, " ")))
    end
    for i, m in ipairs(p) do
      check(m.level == foe.party[i].level + delta, "BOSSES: member " .. i .. " up by the same " .. delta)
    end
    p, foe = chain(case.ordinary)
    check(top(p) == romTop(foe), "BOSSES: ordinary trainer untouched (" .. describe(p) .. ")")
    p, foe = chain(case.firstRival)
    check(top(p) == romTop(foe), "BOSSES: first rival battle untouched (" .. describe(p) .. ")")

    -- A boss with its own moves keeps them and learns at most two.
    p, foe = chain(case.leaderMoves)
    local want = math.max(42, romTop(foe))
    check(top(p) == want, ("BOSSES: %s tops at %d (%s)"):format(case.leaderMoves, want, describe(p)))
    for i, m in ipairs(p) do
      local before = foe.party[i].moves or {}
      local kept, have = 0, {}
      for _, id in ipairs(m.moves or {}) do have[G3.moveId(type(id) == "table" and id.id or id)] = true end
      for _, id in ipairs(before) do if have[id] then kept = kept + 1 end end
      check(#before > 0 and kept >= #before - 2 and #(m.moves or {}) <= 4,
        ("own moves: member %d kept %d of %d"):format(i, kept, #before))
    end

    -- ALL: ordinary trainers to 35, evolved on the way.
    exports.setOption("levelScaling", "all")
    p, foe = chain(case.ordinary)
    check(top(p) == 35, "ALL: ordinary trainer tops at 35 (" .. describe(p) .. ")")
    local evolved = 0
    for i, m in ipairs(p) do
      if G3.speciesId(m.species) ~= tonumber(foe.party[i].species) then evolved = evolved + 1 end
    end
    check(evolved > 0, "ALL: something evolved on the way (" .. describe(p) .. ")")
    p, foe = chain(case.firstRival)
    check(top(p) == romTop(foe), "ALL: first rival battle untouched (" .. describe(p) .. ")")

    -- Two opponents: both halves raised, each by its own rule.
    local BattleBridge = require("src.core.game3.battle_bridge")
    local a = Trainers.foeFromId(tid(case.pairA))
    local both, half = BattleBridge.twoOpponentFoe(a, tid(case.pairB))
    check(half == math.min(3, #a.party), "two opponents: first half is " .. half)
    local out = ModRuntime.call("trainer.party", function(_, _, party) return party end,
      a.trainerClass, a.trainerId, G3.partyNames(both.party))
    local firstTop, secondTop = 0, 0
    for i, m in ipairs(out) do
      if i <= half then firstTop = math.max(firstTop, m.level) else secondTop = math.max(secondTop, m.level) end
    end
    check(firstTop == 42 and secondTop == 35,
      ("two opponents: boss half %d, ordinary half %d"):format(firstTop, secondTop))

    -- SCALE FROM PARTY+BOX: a level 70 in a box -> reference (70+40+40)/3 = 50.
    local Storage = require("src.core.game3.storage")
    Storage.ensure(session)
    local boxMon = Party.giveMon(session, Pokemon.speciesFromName("RATTATA") or 19, 70)
    local last = table.remove(session.party)
    session.storage.boxes[1].mons[1] = last
    check(#session.party == 3 and boxMon ~= nil, "a level 70 in box 1")
    exports.setOption("levelScaling", "bosses")
    exports.setOption("scaleFrom", "party")
    p = chain(case.boss)
    check(top(p) == 42, "SCALE FROM PARTY: box ignored, 42")
    exports.setOption("scaleFrom", "boxes")
    p = chain(case.boss)
    check(top(p) == 52, "SCALE FROM PARTY+BOX: 52 (" .. describe(p) .. ")")
    exports.setOption("scaleFrom", "party")

    -- A real battle with the raised boss.
    local Battle = require("src.core.game3.battle")
    local bossFoe = Trainers.foeFromId(tid(case.boss))
    local started = BattleBridge.start(Runtime._mod, game, bossFoe, { trainerId = tid(case.boss), fade = false })
    check(started == true, "battle started")
    check(untilTrue(function() return Battle.isActive() end, 600), "battle active")
    wait(240)
    local st = Battle.getState()
    local enemy = st and st.enemy and st.enemy.mon
    local lead = Trainers.get(tid(case.boss)).party[1].level + delta
    check(enemy and enemy.level == lead, ("battle lead at %s (want %d)"):format(tostring(enemy and enemy.level), lead))
    -- On to the first menu, with both Pokemon out (the raised lead's level
    -- in its box).
    for _ = 1, 12 do U.tap(game, "a"); wait(60) end
    U.shot(game, SHOTS .. "/" .. VERSION .. "-scaling-battle.png")
    wait(5)
  end, debug.traceback)
  if not ok then check(false, "driver error: " .. tostring(err)) end
  finish()
end
