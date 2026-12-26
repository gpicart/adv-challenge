-- What a box says (adv_battle/src/BoxFacts.lua), with a small engine made
-- here: run from the repository's root with
-- luajit adv_battle/tests/box_facts_test.lua.
package.path = "./?.lua;" .. package.path
local BoxFacts = require("adv_battle.src.BoxFacts")
local t = require("shared.tests.kit").new()

local present, asked = {}, 0
local facts = BoxFacts.new({
  Anim = { present = function() return present end,
    displayHpRatio = function(_, battler) return 0.5, battler.mon.hp + 0.7, battler.mon.maxHp end,
    displayExpRatio = function() return 0.25 end },
  Healthbox = { shownAilment = function() return 2 end, hpTextShown = function() return false end,
    shouldShowCaughtMarker = function() asked = asked + 1 return true end },
  State = { displayName = function(battler) return battler.mon.nickname end },
  Pokemon = { gender = function() return "F" end, isShiny = function(mon) return mon.isShiny end },
  LevelDisplay = { visible = function(mon) return not mon.hidden end },
  Runtime = {},
})
local function mon(more)
  local own = { species = 25, nickname = "PIKACHU", name = "PIKACHU", level = 12, hp = 10, maxHp = 30, isShiny = true }
  for k, v in pairs(more or {}) do own[k] = v end
  return { mon = own, species = own.species, stages = { attack = 0, speed = 0 } }
end

local mine = facts:of({}, 0, mon())
t.check(mine.hp == 10 and mine.max == 30, "whole HP while it is animated")
t.check(mine.level == 12 and mine.gender == "F" and mine.shiny, "level, gender and star")
t.check(mine.exp == 0.25 and mine.caught == false, "the player's: EXP, no caught mark")
present.displayLevel = 13
t.check(facts:of({}, 0, mon()).level == 13, "the level being shown, not the final one")
present.displayLevel = nil
t.check(facts:of({}, 0, mon({ hidden = true })).level == nil, "a level another mod hides")

local foe = mon()
local his = facts:of({}, 1, foe)
facts:of({}, 1, foe)
t.check(his.caught and his.exp == nil and asked == 1, "the foe's: caught mark, asked for once")
foe.mon = mon().mon
facts:of({}, 1, foe)
t.check(asked == 2, "and again for another Pokemon in its place")

local up, down = BoxFacts.stages({ stages = { attack = 2, speed = -1, defense = 0 } })
t.check(up and down, "one stat up and one down")
up, down = BoxFacts.stages({ stages = { attack = 0 } })
t.check(not up and not down, "no stat changed")

t.check(facts:of({}, 0, mon({ species = 29, nickname = "NIDORAN", name = "NIDORAN" })).gender == nil,
  "a Nidoran's name says its gender")
t.check(facts:of({}, 0, mon({ species = 29, nickname = "ANA", name = "NIDORAN" })).gender == "F", "a nickname does not")

local ghost = facts:of({ ghostBattle = true }, 1, mon())
t.check(ghost.gender == nil and not ghost.shiny, "the Pokemon Tower's ghost tells nothing")
present.ghostUnveiled = true
t.check(facts:of({ ghostBattle = true }, 1, mon()).gender == "F", "until it is unveiled")
t.finish()
