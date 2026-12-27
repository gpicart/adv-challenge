-- What the player knows of a foe (adv_battle/src/KnownFoes.lua): run from the
-- repository's root with luajit adv_battle/tests/known_foes_test.lua.
package.path = "./?.lua;" .. package.path
local KnownFoes = require("adv_battle.src.KnownFoes")
local Kit = require("shared.tests.kit")
local t = Kit.new()

local store, caught = Kit.bucket(), { [181] = true }
local known = KnownFoes.new(store, function(species) return caught[species] end)
local function battler(species, side) return { side = side, species = species, mon = { species = species } } end

t.check(known:isKnown(battler(181)), "a species caught")
t.check(not known:isKnown(battler(227)), "one never caught nor beaten")
known:fainted(battler(227, "player"))
t.check(not known:isKnown(battler(227)), "the player's own fainting tells nothing")
known:fainted(battler(227, "enemy"))
t.check(known:isKnown(battler(227)), "once one has fainted")
t.check(KnownFoes.new(store, function() end):isKnown(battler(227)), "and it is in the save")
local ditto = battler(132)
ditto.expTransform = { type1 = 10, type2 = 10 }
t.check(known:isKnown(ditto), "one transformed into the player's")

-- The battle's text.
local said = {}
local Adapter = { new = function()
  return { abilityOf = function(_, b) return b.ability end,
    sayText = function(_, id, fill) said[#said + 1] = id return fill and "text" end,
    emitFaint = function(_, b) if b then b.fainted = true end end }
end }
known:listen(Adapter)
local adapter, foe = Adapter.new(), battler(109)
foe.ability = "LEVITATE"
t.check(known:abilityOf(foe, "LEVITATE") == nil, "an ability not named yet")
adapter:sayText("STRINGID_ITDOESNTAFFECT", { def = foe })
adapter:sayText("STRINGID_BUTITFAILED")
t.check(known:abilityOf(foe, "LEVITATE") == nil, "a text that names none")
t.check(adapter:sayText("STRINGID_PKMNMAKESGROUNDMISS", { def = foe, defAbility = 26 }) == "text" and #said == 3,
  "the text goes on")
t.check(known:abilityOf(foe, "LEVITATE") == "LEVITATE", "named")
t.check(known:abilityOf(foe, "INTIMIDATE") == nil, "it has another one now")
t.check(known:abilityOf(battler(109), "LEVITATE") == nil, "another of its species is not told of")
local down = battler(41, "enemy")
adapter:emitFaint(down)
adapter:emitFaint(nil)
t.check(down.fainted and known:isKnown(battler(41)), "one that faints in the battle")
t.finish()
