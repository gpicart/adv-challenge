-- The foe's team as the balls over its box show it (adv_battle/src/FoeTeam.lua),
-- with a small engine made here: run from the repository's root with
-- luajit adv_battle/tests/foe_team_test.lua.
package.path = "./?.lua;" .. package.path
local FoeTeam = require("adv_battle.src.FoeTeam")
local t = require("shared.tests.kit").new()

local shown = { [1] = { hp = 20, ailment = 0 }, [3] = { hp = 20, ailment = 0 } }
local team = FoeTeam.new({
  Anim = { present = function(id) return shown[id] end,
    displayHpRatio = function(id) return 0, shown[id].hp, 40 end },
  Healthbox = { shownAilment = function(present) return present.ailment end },
})
local function looks(state)
  local all = team:of(state)
  return all and table.concat(all, " ")
end

local party = { { hp = 0 }, { hp = 30 }, { hp = 30, status = "PSN" }, { hp = 0, status = "BRN" },
  { hp = 9, status = 0 } }
local state = { foeParty = party, enemy = { partyIndex = 1 } }
t.check(looks(state) == "ok ok status faint ok", "the one in battle by its bar: " .. looks(state))
shown[1].hp, shown[1].ailment = 0.5, 2
t.check(looks(state) == "status ok status faint ok", "a status as its box shows it")
shown[1].hp = 0
t.check(looks(state) == "faint ok status faint ok", "grey once the bar is empty")

local double = { double = true, foeParty = party, enemy = { partyIndex = 1 }, battlers = { [3] = { partyIndex = 2 } } }
shown[3].ailment = 1
t.check(looks(double) == "faint status status faint ok", "both foes of a double battle")
double.absent = { [1] = true, [3] = true }
t.check(looks(double) == "faint ok status faint ok", "one that left counts as the team has it")
t.check(team:of(double).half == nil, "one trainer: together")
double.foeHalf, double.trainerB = 2, {}
t.check(team:of(double).half == 2, "two trainers: the first one's two apart")

t.check(team:of({ wild = true, foeParty = party }) == nil, "none against a wild Pokemon")
t.check(team:of({}) == nil, "none without a team")
t.finish()
