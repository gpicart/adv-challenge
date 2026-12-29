-- Driver: the foe's team over its box, on the real game (tools/driver.sh):
--
--   VERSION=emerald|ruby|sapphire|firered|leafgreen tools/driver.sh adv_battle/tests/drivers/team.lua
--
-- A trainer with six whose Pokemon really falls: its ball goes grey with the
-- bar and not before, and stays so with the next one in.  Then a double
-- battle, with one foe left, and one against two trainers; none in the wild.
local Kit = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_battle/tests/drivers/kit.lua")
local M = Kit.M
local TEAM = { { 157, 100, { 53, 9, 98, 129 } }, { 181, 100, { 85, 113, 7, 86 } }, { 130, 100, { 57, 63, 37, 89 } } }
local foeTeam

local function looks()
  local team = foeTeam:of(M.Battle.getState())
  return team and table.concat(team, " ") .. (team.half and " / " .. team.half or "") or "none"
end

-- The game's trainers, each with six: their own, over again.
local function withSix(part)
  local Trainers = require("src.core.game3.scripting.trainers")
  local own = Trainers.foeFromId
  Trainers.foeFromId = function(id)
    local foe = own(id)
    local party = foe and foe.party
    for i = #(party or {}) + 1, party and #party >= 2 and 6 or 0 do
      local copy = {}
      for k, v in pairs(party[i - 2] or party[1]) do copy[k] = v end
      party[i] = copy
    end
    return foe
  end
  local ok, why = xpcall(part, debug.traceback)
  Trainers.foeFromId = own
  assert(ok, why)
end

local function wild()
  Kit.team(TEAM)
  for key, module in pairs(package.loaded) do
    if tostring(key):match("adv_battle%.src%.FoeTeam$") then
      foeTeam = module.new({ Anim = M.Anim, Healthbox = require("src.core.game3.battle.healthbox") })
    end
  end
  if not Kit.wild(181, 36) then return end
  Kit.equal(looks(), "none", "a wild Pokemon has no team")
  Kit.shot("team-wild")
  Kit.stop()
end

-- Until the first foe has fallen and the menu is back.  Answers whether its
-- ball ever went grey with HP still on the bar, or stayed red without any.
local function fall(state)
  local early, late
  Kit.tap("a", 12)
  Kit.tap("a", 2)
  Kit.press("b", function()
    local first, shown = looks():match("^%a+"), M.Anim.present(1).displayHp
    if state.enemy.partyIndex == 1 and shown then
      early = early or first == "faint" and shown > 0
      late = late or first ~= "faint" and shown <= 0
      if shown <= 0 and not Kit.fallen then Kit.fallen = true Kit.shot("team-falls") end
    end
    return Kit.mode() == "menu" and state.enemy.partyIndex ~= 1
  end)
  return early, late
end

local function single()
  withSix(function()
    if not Kit.trainer(false) then return end
    Kit.equal(looks(), "ok ok ok ok ok ok", "six that can fight")
    Kit.shot("team-single")
    local early, late = fall(M.Battle.getState())
    Kit.check(not early and not late, "the ball goes grey when the bar is empty")
    Kit.check(looks():match("^faint ok"), "still grey with the next one in: " .. looks())
    Kit.shot("team-next")
    Kit.stop()
  end)
end

local function hurtSome(state)
  state.foeParty[3].hp = 0
  state.foeParty[4].status = "PAR"
end

local function double()
  withSix(function()
    if not Kit.trainer(true) then return end
    local state = M.Battle.getState()
    hurtSome(state)
    Kit.equal(looks(), "ok ok faint status ok ok", "a double battle")
    Kit.shot("team-double")
    state.absent = state.absent or {}
    state.absent[1] = true
    Kit.shot("team-double-alone")
    state.absent[1] = nil
    Kit.stop()
  end)
end

-- Only Emerald's engine has these.
local function twoTrainers()
  if Kit.version ~= "emerald" then return end
  withSix(function()
    local Trainers = require("src.core.game3.scripting.trainers")
    local foe = Trainers.foeFromId(265)
    foe.party[6], foe.party[5], foe.party[4], foe.party[3] = nil, nil, nil, nil
    M.Bridge.start(M.Runtime._mod, Kit.game, foe,
      { wild = false, trainerId = 265, trainerIdB = 266, double = true, twoOpponents = true })
    if not Kit.toMenu("two trainers") then return end
    Kit.equal(looks(), "ok ok ok ok ok / 2", "two trainers: the first one's two apart")
    M.Battle.getState().foeParty[4].hp = 0
    Kit.shot("team-two-trainers")
    Kit.stop()
  end)
end

return Kit.run({ wild, single, double, twoTrainers })
