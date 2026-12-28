-- Driver: EFFECTIVENESS on the real game (tools/driver.sh):
--
--   VERSION=emerald|ruby|sapphire|firered|leafgreen tools/driver.sh adv_battle/tests/drivers/marks.lua
--
-- Each mark against what the battle then says; KNOWN before and after a foe
-- faints; Levitate before and after it is named; two foes; OFF, ALWAYS, and
-- BATTLE HUD off.  Takes pictures of each.
local Kit = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_battle/tests/drivers/kit.lua")
local M = Kit.M
local THUNDERPUNCH, EARTHQUAKE, QUICK_ATTACK, FLAMETHROWER, SPLASH = 9, 89, 98, 53, 150
local TEAM = { { 157, 42, { THUNDERPUNCH, EARTHQUAKE, QUICK_ATTACK, FLAMETHROWER } },
  { 181, 40, { 85, EARTHQUAKE, 57, 86 } } }
local SAYS = { STRINGID_SUPEREFFECTIVE = "super", STRINGID_NOTVERYEFFECTIVE = "weak", STRINGID_ITDOESNTAFFECT = "none",
  STRINGID_PKMNMAKESGROUNDMISS = "none" }

local function marks()
  local state = M.Battle.getState()
  local user = state.double and M.BattleUi.activeBattlerObject() or state.player
  local all = {}
  for slot = 1, 4 do all[slot] = table.concat(Kit.mod.moveMarks:of(state, user.mon, slot), "+") end
  return all
end

local function are(want, what) return Kit.equal(table.concat(marks(), ","), want, what) end

-- A foe that only uses Splash, with HP to spare.
local function dummy(species, level, hp)
  if not Kit.wild(species, level) then return nil end
  local foe = M.Battle.getState().enemy
  foe.mon.moves, foe.mon.pp = { SPLASH }, { 40 }
  if hp then foe.mon.hp, foe.mon.maxHp = hp, hp end
  return foe
end

local function open(slot)
  Kit.press("a", function() return Kit.mode() == "moves" end, 30)
  M.BattleUi._moveIndex = slot or 1
end

-- Uses a move, and answers what the battle said of it.
local function use(slot)
  local said, adapter = nil, M.Battle._adapter
  local own = adapter.sayText
  adapter.sayText = function(this, id, ...) said = said or SAYS[id] return own(this, id, ...) end
  open(slot)
  Kit.tap("a")
  Kit.press("a", function() return Kit.mode() == "menu" or not M.Battle.isActive() end)
  adapter.sayText = own
  return said or ""
end

local function options()
  Kit.team(TEAM)
  if not dummy(227, 41, 900) then return end
  open()
  are(",,,", "KNOWN, a foe never caught nor beaten")
  Kit.shot("marks-unknown")
  Kit.mod.setOption("effectiveness", "always")
  are("super,none,weak,super", "ALWAYS")
  Kit.mod.setOption("effectiveness", "known")
  -- setCaught: FireRed registers none of Johto before the National Dex.
  require("src.core.game3.dex").setCaught(Kit.session().dex, 227)
  are("super,none,weak,super", "KNOWN, once caught")
  Kit.shot("marks")
  Kit.mod.setOption("hud", "off")
  Kit.shot("marks-hud-off")
  Kit.mod.setOption("hud", "on")
  Kit.mod.setOption("effectiveness", "off")
  are(",,,", "OFF")
  Kit.mod.setOption("effectiveness", "known")
  local want = marks()
  Kit.tap("b")
  for slot = 1, 4 do Kit.equal(use(slot), want[slot], "the battle says the same of move " .. slot) end
  Kit.stop()
end

local function levitate()
  Kit.team(TEAM)
  require("src.core.game3.dex").registerCapture(Kit.session().dex, 109)
  if not dummy(109, 30, 900) then return end
  open()
  are("same,super,same,same", "Earthquake at a Levitate not named yet")
  Kit.tap("b")
  Kit.equal(use(2), "none", "it does nothing")
  open()
  are("same,none,same,same", "and from then on the mark says so")
  Kit.stop()
end

local function beaten()
  Kit.team(TEAM)
  if not dummy(74, 5) then return end
  open()
  are(",,,", "a species never beaten")
  Kit.tap("b")
  use(2)
  Kit.waitFor(function() return not M.Battle.isActive() end, 600)
  Kit.stop()
  if not dummy(74, 5) then return end
  open()
  are("none,super,weak,weak", "known after one has fainted")
  Kit.stop()
  if not dummy(130, 30) then return end
  Kit.mod.setOption("effectiveness", "always")
  open()
  are("super2,none,same,weak", "x4 and x0")
  Kit.shot("marks-x4")
  Kit.mod.setOption("effectiveness", "known")
  Kit.stop()
end

local function double()
  Kit.team(TEAM)
  if not Kit.trainer(true) then return end
  Kit.mod.setOption("effectiveness", "always")
  local left = M.Battle.getState().battlers[3]
  left.type1, left.type2 = 2, 2   -- Flying
  open()
  local list = marks()
  Kit.check(list[1]:find("super+", 1, true) == 1 and list[2]:find("none+", 1, true) == 1,
    "two foes: both marks on each move: " .. list[1] .. ", " .. list[2])
  Kit.shot("marks-double")
  Kit.mod.setOption("hud", "off")
  Kit.shot("marks-double-hud-off")
  Kit.mod.setOption("hud", "on")
  Kit.mod.setOption("effectiveness", "known")
  local right = M.Battle.getState().battlers[1]
  require("src.core.game3.dex").setCaught(Kit.session().dex, right.mon.species)
  right.type1, right.type2 = 5, 5   -- Rock
  Kit.check(marks()[2]:find("unknown+", 1, true) == 1, "only the right foe known: " .. marks()[2])
  Kit.shot("marks-double-one-known")
  right.type1, right.type2 = 10, 5   -- Fire and Rock: x4 and x1/4
  Kit.shot("marks-double-x4")
  Kit.mod.setOption("effectiveness", "always")
  Kit.tap("a", 12)
  Kit.equal(Kit.mode(), "target", "a target to choose")
  local seen = {}
  for _ = 1, 3 do
    local at = M.BattleUi.targetCursor()
    seen[at] = Kit.mod.moveMarks:target(M.Battle.getState())
    Kit.shot("marks-target-" .. at)
    if at == 1 then
      Kit.mod.setOption("hud", "off")
      Kit.shot("marks-target-hud-off")
      Kit.mod.setOption("hud", "on")
    end
    Kit.tap("right")
  end
  Kit.check(seen[2] == nil, "nothing said of the partner")
  Kit.mod.setOption("effectiveness", "known")
  Kit.stop()
end

return Kit.run({ options, levitate, beaten, double })
