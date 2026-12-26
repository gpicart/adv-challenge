-- What the drivers of Advance Battle share: a new game with a team and
-- balls, battles by hand, and checks.  A driver loads it with
--   local Kit = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_battle/tests/drivers/kit.lua")
local U = require("tests.drivers.util")

local Kit = { U = U, M = {}, failures = 0, version = os.getenv("ADV_DRIVER_VERSION") or "?" }
local M = Kit.M

local ENGINE = {
  Anim = "core.game3.battle.anim", Bag = "core.game3.bag", Battle = "core.game3.battle.init",
  BattleUi = "core.game3.battle.ui", Bridge = "core.game3.battle_bridge", Message = "ui.game3.message",
  Moves = "core.game3.battle.moves", Party = "core.game3.party", Runtime = "core.game3.runtime",
}

function Kit.check(ok, what)
  if not ok then Kit.failures = Kit.failures + 1 end
  print((ok and "PASS " or "FAIL ") .. Kit.version .. ": " .. what)
  return ok
end

function Kit.equal(got, want, what)
  return Kit.check(got == want, ("%s: %s%s"):format(what, tostring(got),
    got == want and "" or ", expected " .. tostring(want)))
end

function Kit.waitFor(test, frames)
  for _ = 1, frames or 900 do
    if test() then return true end
    U.wait(1)
  end
  return false
end

function Kit.tap(button, frames)
  U.tap(Kit.game, button)
  U.wait(frames or 10)
end

function Kit.press(button, test, times)
  for _ = 1, times or 260 do
    if test() then return true end
    Kit.tap(button)
  end
  return test()
end

function Kit.session() return M.Runtime.getSession() end
function Kit.mode() return M.BattleUi._mode end

function Kit.shot(name)
  U.wait(3)
  U.shot(Kit.game, (os.getenv("SHOT_DIR") or "/tmp/adv-mods-shots") .. "/" .. Kit.version .. "-" .. name .. ".png")
end

-- The party: { { species, level, { moves } }, ... }.
function Kit.team(rows)
  local session = Kit.session()
  session.party = {}
  for _, row in ipairs(rows) do
    local _, _, mon = M.Party.giveMon(session, row[1], row[2], "")
    for i, id in ipairs(row[3] or {}) do
      local pp = M.Moves.get(id).pp
      mon.moves[i], mon.pp[i], mon.maxPp[i] = id, pp, pp
    end
  end
end

-- Only these balls in the bag: { [item] = how many }.
function Kit.balls(counts)
  local bag = Kit.session().bag
  for id = 1, 12 do M.Bag.set(bag, id, 0) end
  for id = 1, 12 do if counts[id] then M.Bag.add(bag, id, counts[id]) end end
end

-- From a battle's start to its menu.
function Kit.toMenu(what)
  Kit.waitFor(function() return M.Battle.isActive() end, 600)
  return Kit.check(Kit.press("a", function() return Kit.mode() == "menu" end), what .. ": its menu is open")
end

function Kit.wild(species, level, opts)
  M.Bridge.startWild(M.Runtime._mod, Kit.game, { species = species, level = level }, opts or {})
  return Kit.toMenu(opts and opts.safari and "Safari battle" or "wild battle")
end

-- The first trainer of the game that fights so, with two Pokemon or more.
function Kit.trainer(double)
  local Trainers = require("src.core.game3.scripting.trainers")
  local id
  for key, row in pairs(Trainers.pack().trainers) do
    local n = tonumber(key)
    if n and n > 100 and (row.doubleBattle and true or false) == double and (not id or n < id) then
      local foe = Trainers.foeFromId(n)
      if foe and foe.party and #foe.party >= 2 then id = n end
    end
  end
  M.Bridge.start(M.Runtime._mod, Kit.game, Trainers.foeFromId(id), { wild = false, trainerId = id, double = double })
  return Kit.toMenu(double and "double battle" or "trainer battle")
end

-- Ends the battle without playing it.
function Kit.stop()
  M.Bridge.finishPending("win")
  M.Bridge.reset()
  if M.Battle.reset then M.Battle.reset() end
  M.BattleUi._mode = "none"
  U.wait(60)
end

-- Until the battle, caught or not, is on its menu again or over.
function Kit.throwEnds()
  Kit.waitFor(function() return Kit.mode() ~= "menu" end, 120)
  return Kit.press("b", function() return Kit.mode() == "menu" or not M.Battle.isActive() end)
end

-- A driver: a new game, then each part.
function Kit.run(parts)
  return function(game)
    Kit.game = game
    local function guard(part)
      local ok, why = xpcall(part, debug.traceback)
      if not ok then Kit.check(false, "driver error: " .. tostring(why)) end
    end
    guard(function()
      for key, path in pairs(ENGINE) do M[key] = require("src." .. path) end
      Kit.waitFor(function() return game.phase == "boot" and game.boot end, 2500)
      Kit.mod = game.mods and game.mods.exports and game.mods.exports.adv_battle
      Kit.check(Kit.mod ~= nil, "adv_battle loaded")
      game:_handleBootAction({ action = "new_game", name = "MAY", gender = 1 })
      Kit.check(Kit.waitFor(function() return Kit.session() and game.phase == "field" end, 2500), "field reached")
      U.wait(60)
    end)
    for _, part in ipairs(parts) do guard(part) end
    print(Kit.failures == 0 and "driver passed" or Kit.failures .. " checks FAILED")
    love.event.quit(Kit.failures == 0 and 0 or 1)
  end
end

return Kit
