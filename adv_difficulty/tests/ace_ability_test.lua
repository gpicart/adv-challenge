-- Which Pokemon of an ACE TRAINER gets an ability of the later games
-- (src/AceAbility.lua): run from the repository's root with
-- luajit adv_difficulty/tests/ace_ability_test.lua.
package.path = "./?.lua;" .. package.path
local AceAbility = require("adv_difficulty.src.AceAbility")
local t = require("shared.tests.kit").new()

local HAS = { NINETALES = { DROUGHT = true }, PERSIAN = { TECHNICIAN = true }, MUK = {} }
local CLASSES = { "COOLTRAINER", "COOL COUPLE", "YOUNGSTER" }

local function ctx(difficulty, badges, league, installed)
  local data = { itemBadges = function() return badges end, league = function() return league end }
  if installed ~= false then
    data.laterAbilities = function(species) return HAS[species] or {} end
    data.giveAbility = function(mon, name) mon.marked = name return true end
  end
  return { difficulty = difficulty, data = data, zones = { className = function(id) return CLASSES[id] end } }
end

local function given(class, context, ...)
  local party, out = {}, {}
  for i, species in ipairs({ ... }) do party[i] = { species = species } end
  AceAbility.give(class, party, context)
  for i, mon in ipairs(party) do
    t.check(mon.marked == mon.adv_later, "its name with its mark")
    out[i] = mon.adv_later or "-"
  end
  return table.concat(out, " ")
end

local late = ctx("ultra", 6, false)
t.check(given(1, late, "NINETALES", "PERSIAN", "RATTATA") == "- TECHNICIAN -", "one, the last of the list")
t.check(given(2, late, "NINETALES", "RATTATA") == "DROUGHT -", "two of them together too")
t.check(given(3, late, "NINETALES") == "-" and given(9, late, "NINETALES") == "-", "no other trainer")
t.check(given(1, late, "NINETALES", "MUK") == "DROUGHT -", "not one that Advance Items does not give it")
t.check(given(1, late, "RATTATA") == "-", "nobody to have it")
t.check(given(1, ctx("ultra", 5, false), "PERSIAN") == "-", "ULTRA, not before 6 badges")
t.check(given(1, ctx("hard", 8, false), "PERSIAN") == "-", "HARD, not before the League")
t.check(given(1, ctx("hard", 8, true), "PERSIAN") == "TECHNICIAN", "HARD after it")
t.check(given(1, ctx("normal", 8, true), "PERSIAN") == "-", "NORMAL never")
t.check(given(1, ctx("ultra", 8, true, false), "PERSIAN") == "-", "nor without Advance Items")
t.finish()
