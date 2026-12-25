-- Driver: TRAINER AI in real battles (tools/driver.sh).
--
--   VERSION=emerald|ruby|sapphire|firered|leafgreen tools/driver.sh adv_difficulty/tests/drivers/ai.lua
--
-- Starts a new game, then the same ordinary trainer (one the ROM gives only
-- CHECK_BAD_MOVE) at GAME, IMPROVED, SHARP and on HARD, and checks the flags
-- the battle runs with and the turn count the AI scripts read on the first
-- turn (0, as pret's).  Prints PASS/FAIL lines and quits with the count.
local VERSION = os.getenv("ADV_DRIVER_VERSION") or "?"

return function(game)
  local fails, checks = 0, 0
  local function check(cond, msg)
    checks = checks + 1
    if not cond then fails = fails + 1 end
    print((cond and "PASS " or "FAIL ") .. VERSION .. ": " .. msg)
    return cond
  end
  local U = require("tests.drivers.util")
  local function untilTrue(fn, limit)
    for _ = 1, limit or 3000 do
      if fn() then return true end
      U.wait(1)
    end
    return false
  end

  local ok, err = xpcall(function()
    local Runtime = require("src.core.game3.runtime")
    if not check(untilTrue(function() return game.phase == "boot" and game.boot end), "boot reached") then return end
    local exports = dofile(os.getenv("ADV_MODS_ROOT") .. "/shared/tests/pack.lua")(game)
    if not check(exports ~= nil and exports.setOption ~= nil, "adv_difficulty loaded") then return end
    game:_handleBootAction({ action = "new_game", name = "MAY", gender = 1 })
    if not check(untilTrue(function() return Runtime.getSession() and game.phase == "field" end),
      "field reached") then return end
    local session = Runtime.getSession()

    local Battle = require("src.core.game3.battle.init")
    local Commands = require("src.core.game3.battle.commands")
    local Ui = require("src.core.game3.battle.ui")
    local Trainers = require("src.core.game3.scripting.trainers")
    local AiCmds = require("src.core.game3.battle.ai_cmds")
    local Pokemon = require("src.core.game3.pokemon")
    local Party = require("src.core.game3.party")
    local PartyView = require("src.core.game3.battle.party_view")

    -- The first single-battle trainer whose ROM flags are CHECK_BAD_MOVE alone.
    local trainerId, foe
    for id = 1, 400 do
      local info = Trainers.info(id)
      local f = info and Trainers.foeFromId(id)
      if f and not f.doubleBattle and tonumber(info.aiFlags) == 1 then trainerId, foe = id, f break end
    end
    if not check(trainerId ~= nil, "an ordinary trainer found: " .. tostring(trainerId)) then return end

    -- The turn count the scripts read, caught on the first AI call.
    local seenTurn
    local getTurn = AiCmds.CMD.get_turn_count
    AiCmds.CMD.get_turn_count = function(vm, op)
      getTurn(vm, op)
      if seenTurn == nil then seenTurn = vm.funcResult end
    end

    local function battle(level, difficulty)
      exports.setOption("trainerAi", level)
      exports.setOption("difficulty", difficulty or "normal")
      session.party = {}
      Party.giveMon(session, Pokemon.speciesFromName("SWAMPERT"), 50)
      seenTurn = nil
      local started = Battle.start({ headless = true, autoFight = false,
        playerParty = (PartyView.fromSession(session.party, nil)), foe = foe, trainerId = trainerId,
        aiFlags = foe.aiFlags, session = session, trainerName = foe.trainerName,
        trainerClass = foe.trainerClass })
      local flags = Battle.getState() and Battle.getState().aiFlags
      for _ = 1, 400 do
        if not Battle.isActive() or seenTurn ~= nil then break end
        Battle.update(0, nil)
        local st = Battle.getState()
        if Battle._phase == "command" and st and not Ui._pendingCommand then
          Ui._pendingCommand = Commands.playerAction(st, 1, 1)
        end
      end
      if Battle.isActive() then Battle.abort() end
      return started, flags, seenTurn
    end

    local started, flags, turn = battle("game")
    check(started and flags == 1, "GAME: ROM flags 1, got " .. tostring(flags))
    check(turn == nil or turn == 0, "GAME: first turn reads 0, got " .. tostring(turn))
    started, flags = battle("improved")
    check(started and flags == 7, "IMPROVED: 7, got " .. tostring(flags))
    started, flags, turn = battle("sharp")
    check(started and flags == 15, "SHARP: 15, got " .. tostring(flags))
    check(turn == 0, "SHARP: the set-up script reads turn 0, got " .. tostring(turn))
    started, flags = battle("game", "hard")
    check(started and flags == 15, "HARD with GAME: 15, got " .. tostring(flags))
    local last = exports.lastAiFlags()
    check(last and last.trainerId == trainerId and last.rom == 1, "lastAiFlags names the battle")
  end, debug.traceback)
  if not ok then check(false, "error: " .. tostring(err)) end
  print(("%s: %d/%d checks passed"):format(VERSION, checks - fails, checks))
  love.event.quit(fails == 0 and 0 or 1)
end
