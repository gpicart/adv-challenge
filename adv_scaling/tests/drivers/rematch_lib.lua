-- What the REMATCH drivers share (rematch.lua, rematch_leaders.lua): a new
-- game, going next to a person, talking to them and fighting as a player.
--   local D = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_scaling/tests/drivers/rematch_lib.lua")(game)
local U = require("tests.drivers.util")
local Choice = require("src.ui.game3.choice")
local function g3(name) return require("src.core.game3." .. name) end

local D = { U = U, g3 = g3, Choice = Choice, fails = 0, checks = 0 }
D.VERSION = os.getenv("ADV_DRIVER_VERSION") or "?"
D.SHOTS = os.getenv("POKEPORT_SHOT_DIR") or "/tmp"
D.PREFIX = ({ emerald = "EM_", ruby = "RU_", sapphire = "SA_" })[D.VERSION] or "FR_"

-- "Will you change Pokemon?": B, or the party screen opens.
local SHIFT = { shift_prompt = true, switching = true }
local DELTA = { up = { 0, -1 }, down = { 0, 1 }, left = { -1, 0 }, right = { 1, 0 } }
local SIDES = { { 0, 1, "up" }, { 0, -1, "down" }, { 1, 0, "left" }, { -1, 0, "right" } }

function D.check(cond, msg)
  D.checks = D.checks + 1
  if not cond then D.fails = D.fails + 1 end
  print((cond and "PASS " or "FAIL ") .. D.VERSION .. ": " .. msg)
  return cond
end

function D.untilTrue(fn, limit)
  for _ = 1, limit or 1500 do
    if fn() then return true end
    U.wait(1)
  end
  return false
end

function D.shot(name) U.shot(D.game, ("%s/%s-%s.png"):format(D.SHOTS, name, D.VERSION)) end

-- A new game, standing in the field; false when it did not get there.
function D.start()
  local game, Runtime = D.game, g3("runtime")
  if not D.check(D.untilTrue(function() return game.phase == "boot" and game.boot end), "boot reached") then
    return false
  end
  D.exports = dofile(os.getenv("ADV_MODS_ROOT") .. "/shared/tests/pack.lua")(game)
  game:_handleBootAction({ action = "new_game", name = "MAY", gender = 1 })
  if not D.check(D.untilTrue(function() return Runtime.getSession() and game.phase == "field" end),
    "field reached") then return false end
  U.wait(60)
  D.session = Runtime.getSession()
  D.bundle = g3("scripting.space").ensureBundle()
  return true
end

function D.party(n, move)
  D.session.party = {}
  for i = 1, n do
    -- Snorlax, hard to knock out, with `move` (Surf, which hits everyone).
    g3("party").giveMon(D.session, 143, 60)
    D.session.party[i].moves[1] = move or 57
  end
end

function D.beat(id, on)
  g3("scripting.flags").setTrainerDefeated(g3("scripting.space").getStore(), nil, id, on ~= false)
end

local function battleRow(person)
  for _, row in ipairs(D.bundle.scripts[person.scriptKey] or {}) do
    if row.op == "trainerbattle" then return row end
  end
end

-- The first person with a battle `wanted(row, id)` says yes to, in the map
-- `only` or any.
function D.find(wanted, only)
  local maps = {}
  for map in pairs(D.bundle.events) do if not only or map == only then maps[#maps + 1] = map end end
  table.sort(maps)
  for _, map in ipairs(maps) do
    for _, person in ipairs(D.bundle.events[map].objects or {}) do
      local row = battleRow(person)
      local id = row and tonumber(row.trainer or row[1])
      if id and wanted(row, id) then return { map = map, person = person, id = id } end
    end
  end
end

-- The person as they stand on the map now: some walk about.
local function living(target)
  local Objects = g3("objects")
  for _, lid in ipairs(Objects._order) do
    local eo = Objects._byId[lid]
    if eo and eo.def and eo.def.scriptKey == target.person.scriptKey then return eo end
  end
end

local function stand(target, x, y, facing)
  local Map, Warp = g3("map"), g3("warp")
  Warp.request(g3("runtime")._mod, D.game, target.map, x, y, facing)
  D.untilTrue(function() return Map.current == target.map and not Warp.isBusy() end)
  U.wait(60)
  g3("player").facing = facing
end

-- Next to the person, on the first free side.  The map's own script may have
-- moved them on entering (Norman).
function D.goTo(target)
  local Player, person = g3("player"), target.person
  local x, y = person.x, person.y
  D.near = target
  for _ = 1, 2 do
    for _, side in ipairs(SIDES) do
      stand(target, x + side[1], y + side[2], side[3])
      local eo = living(target)
      if eo and not eo.moving and Player.cellX == eo.cellX + side[1] and Player.cellY == eo.cellY + side[2] then
        return true
      end
      if eo then x, y = eo.cellX, eo.cellY end
    end
  end
  return false
end

-- Some trainers walk about: back to their side when they left.
local function follow()
  local Player = g3("player")
  local d = DELTA[Player.facing]
  local eo = g3("objects").at(Player.cellX + d[1], Player.cellY + d[2])
  if D.near and not (eo and eo.def.scriptKey == D.near.person.scriptKey) then D.goTo(D.near) end
end

local function talking() return g3("scripting.space").getVm():isRunning() end

local function speak()
  for _ = 1, 10 do
    follow()
    U.tap(D.game, "a")
    if D.untilTrue(talking, 30) then return true end
  end
  return false
end

-- A until the person speaks, then through their lines: does the question
-- come?  Answers true, false (only lines) or nil (nobody spoke, or a battle).
function D.asked()
  if not speak() then return nil end
  for _ = 1, 250 do
    U.wait(12)
    if Choice.isOpen() then return true end
    if g3("battle").isActive() then return nil end
    if not talking() then
      -- The question comes on the next frame.
      U.wait(10)
      if not talking() then return false end
    end
    U.tap(D.game, "a")
  end
  return nil
end

-- NO to the question.
function D.no()
  U.tap(D.game, "b")
  U.wait(60)
end

-- One step of a battle: any hit knocks the foe out, which only splashes,
-- and the player's Pokemon stay healthy and with PP, so it ends soon.
function D.step()
  local Battle = g3("battle")
  local st = Battle.getState()
  for _, mon in ipairs(st and st.foeParty or {}) do
    if (tonumber(mon.hp) or 0) > 1 then mon.hp = 1 end
    for i in ipairs(mon.moves or {}) do mon.moves[i] = 150 end -- Splash
  end
  for _, mon in ipairs(st and st.playerParty or {}) do
    mon.hp = mon.maxHp or mon.hp
    if mon.pp then mon.pp[1] = 15 end
  end
  U.tap(D.game, (Choice.isOpen() or SHIFT[Battle._phase]) and "b" or "a")
  U.wait(4)
  return not Battle.isActive()
end

-- What the foe brought, copied before the battle changes it.
local function lookAt(st)
  local seen = { id = st.trainerId, top = 0, double = st.double, team = {} }
  for i, mon in ipairs(st.foeParty) do
    seen.top = math.max(seen.top, mon.level)
    seen.team[i] = { species = mon.species, level = mon.level, item = mon.item, evs = mon.evs,
      moves = { unpack(mon.moves or {}) } }
  end
  return seen
end

-- A until the player can walk again: after a lost battle, the whole scene
-- at home or in the Pokemon Center.
function D.free()
  local Hud, still = require("src.ui.game3.hud"), 0
  return D.untilTrue(function()
    local busy = talking() or g3("field").isLocked() or g3("warp").isBusy() or Hud.busy()
    still = busy and 0 or still + 1
    if busy then U.tap(D.game, "a") end
    U.wait(6)
    return still > 15
  end, 900)
end

-- The battle that is coming, to its end with `step` (D.step), or nil when
-- none comes.
function D.battle(step)
  local Battle = g3("battle")
  if not D.untilTrue(function() return Battle.isActive() and Battle.getState() end, 3000) then return nil end
  U.wait(120)
  local seen = lookAt(Battle.getState())
  seen.over = D.untilTrue(step or D.step, 5000)
  if not seen.over then
    print("stuck", Battle._phase)
    D.shot("stuck")
  end
  D.free()
  return seen
end

-- YES to the question, and the battle.
function D.fight(step)
  U.tap(D.game, "a")
  return D.battle(step)
end

-- Runs the driver's body and quits with the count.
function D.main(run)
  local ok, err = xpcall(run, debug.traceback)
  if not ok then D.check(false, "driver error: " .. tostring(err)) end
  print(("%s: %d/%d checks passed"):format(D.VERSION, D.checks - D.fails, D.checks))
  love.event.quit(D.fails == 0 and 0 or 1)
end

return function(game)
  D.game = game
  return D
end
