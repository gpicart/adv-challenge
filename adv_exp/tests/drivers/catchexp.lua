-- Driver: CATCH EXP on the real game (tools/driver.sh), with adv_battle
-- installed too (its kit.lua plays the battles):
--
--   VERSION=emerald|ruby|sapphire|firered|leafgreen tools/driver.sh adv_exp/tests/drivers/catchexp.lua
--
-- Catches with a Master Ball and looks at the party after the battle: the
-- fighter's EXP, its evolution and the caught one's place; nothing with the
-- option OFF, past LEVEL CAP and in the Safari Zone; EXP SHARE's rest with a
-- full party, whose bench evolves.
local Kit = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_battle/tests/drivers/kit.lua")
local M = Kit.M
local MASTER, FOE_LEVEL = 1, 24
local THROW = { kind = "bag", user = "player", itemId = MASTER }
local SAFARI_THROW = { kind = "safari", action = "ball", user = "player" }
local exports, said, scene

local function species(name) return require("src.core.game3.pokemon").speciesFromName(name) end
local function Experience() return require("src.core.game3.battle.experience") end

local function start()
  exports = Kit.game.mods.exports.adv_exp
  Kit.equal(exports.option("catchExp"), "on", "CATCH EXP of a new game")
  scene = require("src.ui.game3.evolution_scene")
  -- "Gotcha!" waits for its song: it goes in by the second one.
  for _, name in ipairs({ "push", "pushGated" }) do
    local push = M.BattleUi[name]
    M.BattleUi[name] = function(text, ...)
      said[#said + 1] = tostring(text)
      return push(text, ...)
    end
  end
end

-- One point of EXP before its next level.
local function almost(slot)
  local mon = Kit.session().party[slot]
  mon.exp = Experience().expForLevel(Experience().growthRate(mon), mon.level + 1) - 1
end

local function yield()
  return math.floor(Experience().expYield(species("RALTS")) * FOE_LEVEL / 7)
end

-- Where in what was said `text` is, nil for nowhere.
local function saidAt(text)
  for i, line in ipairs(said) do if line:find(text, 1, true) then return i end end
end

-- Throws, and goes on to the end: B through the text and the name, A through
-- the evolutions, which B would stop.  Answers how many there were.
local function catch(command, picture)
  M.BattleUi._pendingCommand, M.BattleUi._mode = command, "none"
  local evolutions, was, shot = 0, false, false
  for _ = 1, 900 do
    if not M.Battle.isActive() then break end
    local open = scene.isOpen()
    if open and not was then evolutions = evolutions + 1 end
    was = open
    if picture and not shot and saidAt("EXP") then
      shot = true
      Kit.U.wait(110)
      Kit.shot(picture)
    end
    Kit.tap(open and "a" or "b")
  end
  Kit.check(not M.Battle.isActive(), "the battle is over")
  Kit.U.wait(60)
  return evolutions
end

local function battle(opts)
  said = {}
  Kit.balls({ [MASTER] = 5 })
  return Kit.wild(species("RALTS"), FOE_LEVEL, opts)
end

local function alone()
  Kit.team({ { species("PIDGEY"), 17 }, { species("RATTATA"), 10 } })
  almost(1)
  local party = Kit.session().party
  local before, bench = party[1].exp, party[2].exp
  if not battle() then return end
  local evolutions = catch(THROW, "catch-exp")
  Kit.equal(party[1].exp - before, yield(), "the fighter gains what a faint pays")
  Kit.equal(party[2].exp, bench, "the bench nothing")
  Kit.equal(party[1].level, 18, "it grows")
  Kit.equal(evolutions, 1, "evolutions")
  Kit.equal(party[1].species, species("PIDGEOTTO"), "it evolved")
  Kit.equal(#party, 3, "the caught one is in the party")
  Kit.equal(party[3] and party[3].level, FOE_LEVEL, "at its own level")
  local gotcha, exp = saidAt("Gotcha"), saidAt("EXP")
  Kit.check(gotcha and exp and gotcha < exp, "the EXP comes after Gotcha!")
end

local function nothing(what, opts, command)
  Kit.team({ { species("PIDGEY"), 17 } })
  almost(1)
  local mon = Kit.session().party[1]
  local before = mon.exp
  if not battle(opts) then return end
  if opts then
    -- The Safari Ball always catches here.
    require("src.core.game3.battle.catching").tryCatch = function() return true, 4 end
  end
  catch(command)
  Kit.equal(mon.exp, before, what .. ": no EXP")
  Kit.check(not saidAt("EXP"), what .. ": no line")
  Kit.equal(#Kit.session().party, 2, what .. ": caught")
end

local function off()
  exports.setOption("catchExp", "off")
  nothing("OFF", nil, THROW)
  exports.setOption("catchExp", "on")
end

local function capped()
  exports.setOption("levelCap", "on")
  nothing("past LEVEL CAP", nil, THROW)
  exports.setOption("levelCap", "off")
end

local function shared()
  exports.setOption("expShare", "gen6")
  local rows = { { species("SWAMPERT"), 42 }, { species("PIDGEY"), 17 } }
  for i = 3, 6 do rows[i] = { species("RATTATA"), 10 } end
  Kit.team(rows)
  almost(2)
  local party = Kit.session().party
  local lead, rest = party[1].exp, party[4].exp
  if not battle() then return end
  local evolutions = catch(THROW, "catch-exp-share")
  Kit.equal(party[1].exp - lead, yield(), "GEN 6: the fighter's whole")
  Kit.equal(party[4].exp - rest, math.floor(yield() / 2), "GEN 6: half for the rest")
  Kit.equal(evolutions, 1, "GEN 6: evolutions")
  Kit.equal(party[2].species, species("PIDGEOTTO"), "GEN 6: the bench evolved")
  Kit.check(#party == 6 and saidAt("The rest of your team"), "GEN 6: six in the party, and the rest's line")
  exports.setOption("expShare", "game")
end

-- Last: it changes the engine's throw.
local function safari()
  nothing("Safari Zone", { safari = true }, SAFARI_THROW)
end

return Kit.run({ start, alone, off, capped, shared, safari })
