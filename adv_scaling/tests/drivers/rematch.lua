-- Driver: REMATCH on the real game (tools/driver.sh):
--
--   VERSION=emerald|ruby|sapphire|firered|leafgreen tools/driver.sh adv_scaling/tests/drivers/rematch.lua
--
-- Marks trainers as beaten and talks to them with A, as a player: a single
-- trainer (OFF: only their line; NO: no battle; YES: a battle at the
-- reference - 5 with their last beaten team, paid, and the question again
-- after it), the game's own rematch when it is ready (Hoenn), one not beaten
-- yet, and a pair (with one Pokemon and with three).  The leaders have their
-- own: rematch_leaders.lua.  Prints PASS/FAIL lines and quits with the count.
local ORDINARY = { [0] = true, [1] = true, [2] = true }
local PAIR = { [4] = true, [6] = true, [8] = true }

-- A battle fought to its end and the talk after it.
local function finish(D)
  D.untilTrue(D.step, 1500)
  D.untilTrue(function() return not D.g3("scripting.space").getVm():isRunning() end, 900)
  D.U.wait(60)
end

-- YES: the battle, what it brings and what it leaves.
local function again(D, single)
  local check, session = D.check, D.session
  local money = session.money
  if not check(D.asked(), "asked again") then return end
  local seen = D.fight()
  if not check(seen, "YES: a battle") then return end
  check(seen.over, "the battle ends")
  check(seen.top == 55, "its top level is the reference - 5 (" .. seen.top .. ")")
  if D.PREFIX ~= "FR_" then
    check(seen.id ~= single.id, ("their last beaten team, not the first (%d, %d)"):format(seen.id, single.id))
  end
  check(session.money > money, ("money %d -> %d"):format(money, session.money))
  check(D.exports.RematchTalk.fighting(seen.id) == false, "nothing left over")
  check(not D.g3("field").isLocked(), "the player walks after it")
  check(D.asked(), "and again, with no limit")
  D.no()
end

local function options(D)
  D.check(D.asked() == false, "OFF: only their line")
  D.exports.setOption("rematch", "trainers")
  if not D.check(D.asked(), "TRAINERS: \"Battle again?\"") then return end
  D.U.wait(20)
  D.shot("rematch")
  D.no()
  D.check(not D.g3("battle").isActive() and not D.g3("field").isLocked(), "NO: the talk ends and the player walks")
end

-- The game's own rematch, when it is ready, goes first (Hoenn).
local function native(D, single)
  local check, Battle = D.check, D.g3("battle")
  D.party(3)
  local Native = D.g3(D.VERSION == "emerald" and "rse.rematch" or "rs.rematch")
  Native.set(D.session, Native.firstBattleTableId(single.id), 1)
  check(D.asked() == nil, "the game's own rematch: no question")
  if check(D.untilTrue(function() return Battle.isActive() end), "the game's own rematch: its battle") then
    check(D.exports.RematchTalk.fighting(Battle.getState().trainerId) == false, "not taken for the mod's")
    finish(D)
  end
  check(not D.Choice.isOpen() and not D.g3("field").isLocked(), "no question after it")
end

-- Not beaten: the first battle, no question.
local function first(D, single)
  local check = D.check
  D.party(3)
  D.beat(single.id, false)
  check(D.asked() == nil and not D.exports.RematchTalk.fighting(single.id), "not beaten: no question")
  if check(D.untilTrue(function() return D.g3("battle").isActive() end), "not beaten: the first battle") then
    finish(D)
    check(not D.Choice.isOpen(), "no question straight after a first win")
    check(D.asked(), "beaten: the next talk asks")
    D.no()
  end
end

local function thePair(D)
  local check, Trainers = D.check, D.g3("scripting.trainers")
  local pair = D.find(function(row, id) return PAIR[tonumber(row.type)] and Trainers.get(id).doubleBattle end)
  D.beat(pair.id)
  if not check(D.goTo(pair), "next to a pair in " .. pair.map) then return end
  D.party(1)
  check(D.asked() == false, "a pair, one Pokemon: no question")
  D.party(3)
  if check(D.asked(), "a pair, three Pokemon: the question") then
    local seen = D.fight()
    check(seen and seen.over and seen.double, "the pair fights a double battle and ends")
  end
end

return function(game)
  local D = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_scaling/tests/drivers/rematch_lib.lua")(game)
  D.main(function()
    if not D.start() then return end
    for i = 1, 900 do D.beat(i) end
    D.party(3)
    local hoenn = D.PREFIX ~= "FR_"
    local single = D.find(function(row) return ORDINARY[tonumber(row.type)] end,
      D.PREFIX .. (hoenn and "ROUTE102" or "ROUTE_3"))
    if not D.check(single and D.goTo(single), "next to a single trainer") then return end
    options(D)
    again(D, single)
    if hoenn then native(D, single) end
    first(D, single)
    thePair(D)
  end)
end
