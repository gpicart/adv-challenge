-- Driver: the foe chooses before the player's item works (tools/driver.sh):
--
--   VERSION=emerald|ruby|sapphire|firered|leafgreen tools/driver.sh adv_difficulty/tests/drivers/turn_choice.lua
--
-- Real trainer battles, the items used from the bag with the pad.  The foe
-- has Sleep Powder and Tackle; the player's Pokemon sleeps with little HP
-- and takes a Full Restore, turn after turn: the AI must see it asleep and
-- hurt, choose once, and never use Sleep Powder that turn.  Then an X
-- Attack, the bag closed without using anything, and a double battle.
local Kit = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_battle/tests/drivers/kit.lua")
local M = Kit.M
local FULL_RESTORE, X_ATTACK = 19, 75
local SLEEP_POWDER, TACKLE, SPLASH = 79, 33, 150
local SWAMPERT = 260
local TURNS = 6

-- What the AI saw each time it was asked, and what the foes played.
local seen, played = {}, {}

local function stage(b)
  local s = b.stages or b.statStages or {}
  return tonumber(s.attack) or 0
end

local function listen()
  local Ai = require("src.core.game3.battle.ai")
  local Commands = require("src.core.game3.battle.commands")
  local choose, enemyAction = Ai.chooseAction, Commands.enemyAction
  Ai.chooseAction = function(st, id, ...)
    local p = st.player
    seen[#seen + 1] = { id = id, hp = p.mon.hp, status = p.status or p.mon.status, stage = stage(p) }
    return choose(st, id, ...)
  end
  Commands.enemyAction = function(st, id, ...)
    local act = enemyAction(st, id, ...)
    played[#played + 1] = act
    return act
  end
end

local function setMoves(mon, moves)
  for i = 1, 4 do
    mon.moves[i] = moves[i]
    mon.pp[i] = moves[i] and 20 or nil
  end
end

-- The turn's start: the foes whole, the player's Pokemon asleep and hurt.
local function setUp()
  local st = M.Battle.getState()
  for id = 1, st.double and 3 or 1, 2 do
    local b = st.double and st.battlers[id] or st.enemy
    setMoves(b.mon, { SLEEP_POWDER, TACKLE })
    b.mon.hp = b.mon.maxHp or b.mon.hp
  end
  local p = st.player
  p.mon.hp, p.status, p.mon.status, p.mon.sleep = 20, "SLP", "SLP", 4
  seen, played = {}, {}
  return st
end

local function items(id)
  local bag = Kit.session().bag
  for _, item in ipairs({ FULL_RESTORE, X_ATTACK }) do M.Bag.set(bag, item, 0) end
  M.Bag.add(bag, id, 50)
end

local function bagOpen() return require("src.ui.game3.bag_menu").isOpen() end
local function openBag()
  M.BattleUi._menuIndex = 1
  Kit.tap("right")
  Kit.tap("a", 60)
  return Kit.check(bagOpen(), "the bag is open")
end

-- Through the bag, the item's USE and, for a medicine, the party's first.
local function useItem()
  if not openBag() then return false end
  return Kit.press("a", function() return not bagOpen() end, 60)
end

local function menuBack()
  return Kit.press("b", function() return Kit.mode() == "menu" or not M.Battle.isActive() end, 900)
end

local function restoreTurn(level, n)
  setUp()
  if not useItem() then return Kit.check(false, level .. ": the item was used") end
  Kit.waitFor(function() return #played > 0 end, 900)
  local what = ("%s, turn %d: "):format(level, n)
  local s, act = seen[1] or {}, played[1] or {}
  Kit.equal(#seen, 1, what .. "times the AI chose")
  Kit.check(s.hp == 20 and s.status == "SLP",
    ("%sit saw HP %s, status %s"):format(what, tostring(s.hp), tostring(s.status)))
  Kit.check(tonumber(act.move) ~= SLEEP_POWDER, what .. "no Sleep Powder: move " .. tostring(act.move))
  menuBack()
end

local function single(level)
  return function()
    Kit.pack.setOption("trainerAi", level)
    Kit.team({ { SWAMPERT, 60, { SPLASH } } })
    items(FULL_RESTORE)
    if not Kit.trainer(false) then return end
    for n = 1, TURNS do restoreTurn(level, n) end
    if level == "sharp" then Kit.others() end
    Kit.stop()
  end
end

-- An X Attack, and the bag closed with nothing used.
function Kit.others()
  items(X_ATTACK)
  setUp()
  useItem()
  Kit.waitFor(function() return #played > 0 end, 900)
  Kit.check(#seen == 1 and seen[1].stage == 0, "X Attack: chosen once, at stage " .. tostring((seen[1] or {}).stage))
  menuBack()
  setUp()
  openBag()
  Kit.press("b", function() return Kit.mode() == "menu" end, 60)
  Kit.equal(#seen, 0, "the bag closed: nothing chosen yet")
  M.BattleUi._pendingCommand = require("src.core.game3.battle.commands").playerAction(M.Battle.getState(), 1, 1)
  M.BattleUi._mode = "none"
  Kit.waitFor(function() return #played > 0 end, 900)
  Kit.equal(#seen, 1, "then a move: times the AI chose")
  menuBack()
end

local function double()
  Kit.team({ { SWAMPERT, 60, { SPLASH } }, { SWAMPERT, 60, { SPLASH } } })
  items(FULL_RESTORE)
  if not Kit.trainer(true) then return end
  for n = 1, 3 do
    setUp()
    useItem()
    Kit.waitFor(function() return Kit.mode() == "menu" and M.BattleUi._active == 2 end, 600)
    M.BattleUi._pendingCommand = require("src.core.game3.battle.commands")
      .playerAction(M.Battle.getState(), 1, 1, 2)
    M.BattleUi._mode = "none"
    Kit.waitFor(function() return #played > 1 end, 900)
    Kit.equal(#seen, 2, "double, turn " .. n .. ": times the AI chose")
    for _, s in ipairs(seen) do
      Kit.check(s.hp == 20 and s.status == "SLP", ("double: foe %s saw HP %s, status %s")
        :format(tostring(s.id), tostring(s.hp), tostring(s.status)))
    end
    menuBack()
  end
  Kit.stop()
end

return Kit.run({
  function()
    Kit.pack = dofile(os.getenv("ADV_MODS_ROOT") .. "/shared/tests/pack.lua")(Kit.game)
    listen()
  end,
  single("game"), single("improved"), single("sharp"), double,
})
