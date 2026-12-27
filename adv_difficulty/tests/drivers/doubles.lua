-- Driver: whole double battles with the improved AI (tools/driver.sh):
--
--   VERSION=emerald tools/driver.sh adv_difficulty/tests/drivers/doubles.lua
--
-- On HARD, played on screen to the end: a common pair and, on Emerald, TATE
-- and LIZA, then MAXIE and TABITHA with STEVEN beside the player.  Every
-- choice must be one its Pokemon can make, aimed at somebody who stands, no
-- rule may fail, and STEVEN must play by the same rules, against the foes.
-- SHOT_DIR gets a picture of each battle.
local Kit = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_battle/tests/drivers/kit.lua")
local Loop = require("tests.drivers.em_battle_loop")
local M, U = Kit.M, Kit.U or require("tests.drivers.util")
local EMERALD = os.getenv("ADV_DRIVER_VERSION") == "emerald"
local EVERYBODY, BOTH, SELF = 32, 8, 16

local chosen, wrong = {}, {}

local function stands(st, id)
  local b = st.battlers[id]
  return b and not (st.absent and st.absent[id]) and b.mon.hp > 0
end

-- Why an action is no good, or nil.
local function fault(st, id, act)
  local user = st.battlers[id]
  if act.kind ~= "move" or not act.slot or act.locked or act.target == nil then return nil end
  if user.mon.moves[act.slot] ~= act.move then return "slot and move differ" end
  local byte = tonumber(require("src.core.game3.battle.moves").get(act.move).target) or 0
  if byte == SELF or byte == EVERYBODY then return nil end
  if not stands(st, act.target) then return "aimed at nobody" end
  if byte == BOTH and act.target % 2 == id % 2 then return "a move at both aimed at its own side" end
end

local function listen()
  local Ai = require("src.core.game3.battle.ai")
  local choose = Ai.chooseAction
  Ai.chooseAction = function(st, id, ...)
    local act = choose(st, id, ...)
    chosen[id] = (chosen[id] or 0) + 1
    local why = st.double and act and fault(st, id, act)
    if why then wrong[#wrong + 1] = ("turn %s, %d: %s"):format(tostring(st.turn), id, why) end
    return act
  end
end

local function play(name)
  chosen, wrong = {}, {}
  Kit.pack.resetAiStats()
  if not Kit.toMenu(name) then return end
  U.wait(20)
  Kit.shot(name:gsub("%W+", "-"):lower())
  local done, why = Loop.run(Kit.game, { turnCap = 60 })
  Kit.check(done, name .. ": played to the end " .. tostring(why or ""))
  Kit.equal(#wrong, 0, name .. ": choices that can't be made " .. tostring(wrong[1] or ""))
  Kit.check((chosen[1] or 0) > 0, name .. ": the foes chose")
  Kit.check(Kit.pack.doubleStats().chosen > 0, name .. ": by the new rules, " .. Kit.pack.doubleStats().chosen)
  for rule, err in pairs(Kit.pack.aiErrors()) do Kit.check(false, rule .. " failed: " .. tostring(err)) end
end

-- SWAMPERT, BLAZIKEN and SCEPTILE, by the game's own numbers.
local function team()
  local species = require("src.core.game3.constants").of(os.getenv("ADV_DRIVER_VERSION")).species.byName
  Kit.team({ { species.SPECIES_SWAMPERT, 44, { 57, 89, 58, 157 } },
    { species.SPECIES_BLAZIKEN, 44, { 299, 327, 157, 14 } },
    { species.SPECIES_SCEPTILE, 44, { 348, 337, 242, 14 } } })
end

local function trainer(name, id, opts)
  opts = opts or {}
  opts.wild, opts.trainerId, opts.double = false, id, true
  team()
  if opts.partner then
    opts.playerHalf = #Kit.session().party
    for _, mon in ipairs(require("src.core.game3.scripting.natives_frontier_story").stevenParty(Kit.session())) do
      table.insert(Kit.session().party, mon)
    end
  end
  M.Bridge.start(M.Runtime._mod, Kit.game, require("src.core.game3.scripting.trainers").foeFromId(id), opts)
  play(name)
  Kit.stop()
end

local function common()
  team()
  if Kit.trainer(true) then play("Common pair") end
  Kit.stop()
end

local function numbers() return require("src.core.game3.constants").of("emerald").trainers.byName end

local function twins()
  if EMERALD then trainer("Tate and Liza", numbers().TRAINER_TATE_AND_LIZA_1) end
end

local function steven()
  if not EMERALD then return end
  local id = numbers()
  trainer("Beside Steven", id.TRAINER_MAXIE_MOSSDEEP, { twoOpponents = true, partner = true,
    trainerIdB = id.TRAINER_TABITHA_MOSSDEEP, partnerTrainerId = id.TRAINER_STEVEN, partnerBackPic = "steven" })
  Kit.check((chosen[2] or 0) > 0, "STEVEN chose " .. tostring(chosen[2]) .. " times")
end

return Kit.run({
  function()
    Kit.pack = dofile(os.getenv("ADV_MODS_ROOT") .. "/shared/tests/pack.lua")(Kit.game)
    Kit.pack.setOption("difficulty", "hard")
    listen()
  end,
  common, twins, steven,
})
