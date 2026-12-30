-- The written teams of the GRUNTS (src/GruntStep.lua, src/teams/grunts_*.lua):
-- run from the repository's root with luajit adv_difficulty/tests/grunts_test.lua.
package.path = "./?.lua;" .. package.path
local OrdinaryStep = require("adv_difficulty.src.OrdinaryStep")
local Teams = require("adv_difficulty.src.Teams")
local Rows = require("adv_difficulty.src.shared.Rows")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- ---------------------------------------------------------------- the step
local grunts = Rows.new()
grunts.team({ "guard" }, {
  Rows.mon("RATICATE", { "BITE", "TACKLE" }, { better = { TACKLE = "CRUNCH", BITE = "UNKNOWN" } }),
  Rows.mon("HOUNDOUR", { "BITE" }),
})
grunts.addTo({ "guard" }, { Rows.mon("SNEASEL", { "BITE" }) })
Teams.register("johto", grunts)

local MOVES = { BITE = { type = "DARK", power = 60, accuracy = 100, effect = 31 },
  TACKLE = { type = "NORMAL", power = 35, accuracy = 95, effect = 0 },
  CRUNCH = { type = "DARK", power = 80, accuracy = 100, effect = 0 } }
local function dataFor(badges)
  return {
    badges = function() return badges end, itemBadges = function() return badges end,
    moveBadges = function() return badges end,
    game = function() return "emerald" end,
    evolutions = function(s) return s == "HOUNDOUR" and { "HOUNDOOM" } or {} end,
    evolvesAt = function() return 24 end, preEvolutions = function() return {} end,
    build = function(row, species, level)
      return { species = species, level = level, moves = row.moves, heldItem = row.item, evs = {} }
    end,
    moves = function(mon) return mon.moves or { "BITE" } end,
    levelMoves = function() return { { 1, "CRUNCH" }, { 1, "TACKLE" } } end, machineMoves = function() return {} end,
    eggMoves = function() return {} end, tutorMoves = function() return {} end, exists = function() return true end,
    move = function(m) return MOVES[m] end, moveType = function(m) return MOVES[m].type, MOVES[m].power end,
    types = function() return { "DARK" } end, categoryOf = function() return "physical" end,
    base = function() return { hp = 40, atk = 80, def = 40, spe = 65, spa = 50, spd = 65 } end,
  }
end

local function step(difficulty, badges, more)
  local ctx = {
    difficulty = difficulty, data = dataFor(badges), game = "johto", romId = "guard",
    seed = function() return 1 end, isBoss = function() return false end, untouched = function() return false end,
    zones = {
      grow = function(s, level) return s == "HOUNDOUR" and level >= 24 and "HOUNDOOM" or s end,
      baseOf = function(s) return s end, extraFor = function() end,
    },
  }
  for key, value in pairs(more or {}) do ctx[key] = value end
  local party = { { species = "RATTATA", level = 20 }, { species = "RATTATA", level = 22 } }
  if ctx.isLent then table.insert(party, 2, { species = "RATTATA", level = 20 }) end
  return OrdinaryStep.apply(12001, 1, party, ctx)
end
local function read(party)
  local out = {}
  for i, mon in ipairs(party) do out[i] = mon.species .. mon.level end
  return table.concat(out, " ")
end

check(read(step("normal", 3)) == "RATTATA20 RATTATA22", "NORMAL keeps the game's own")
check(read(step("hard", 0)) == "RATTATA20 RATTATA22", "and so does HARD before the first badge")
local hard = step("hard", 3)
check(read(hard) == "RATICATE20 HOUNDOUR22", "HARD: the written team, at the levels of always: " .. read(hard))
check(table.concat(hard[1].moves, " ") == "BITE CRUNCH", "a better move, if the POKeMON can have it")
check(hard[1].heldItem and hard[1].evs.atk > 0 and hard[1].ivs.atk == 10, "an ordinary trainer's items, EVs and IVs")
for _, case in ipairs({ { "hard", 1 }, { "hard", 4 }, { "hard", 6 }, { "ultra", 1 } }) do
  local own, other = step(case[1], case[2])[1], step(case[1], case[2], { romId = "nobody" })[1]
  check(own.ivs.atk == other.ivs.atk and own.evs.atk == other.evs.atk,
    "trained by the badges as any ordinary trainer: " .. table.concat(case, " "))
end
check(read(step("ultra", 3)) == "RATICATE20 SNEASEL20 HOUNDOUR22", "ULTRA: one more")
check(read(step("hard", 3, { romId = "nobody" })) == "RATTATA20 RATTATA22", "the others as always")
check(read(step("hard", 3, { national = true })) == "RATICATE20 HOUNDOUR22", "the same on NATIONAL")
check(read(step("hard", 3, { isLent = true, lent = 1 })) == "RATICATE20 SNEASEL20 HOUNDOUR20",
  "one lent, for two to bring as many: ULTRA's comes")
local function raised(more)
  local own = dataFor(3)
  more.raised, more.data = true, own
  local ctx = more
  ctx.zones = { grow = function(s) return s == "HOUNDOUR" and "HOUNDOOM" or s end, baseOf = function(s) return s end }
  return step("hard", 3, ctx)
end
check(read(raised({})) == "RATICATE20 HOUNDOOM22", "raised by LEVEL SCALING: they evolve")
check(raised({ stale = true })[2].moves[1] ~= nil and #raised({ stale = true })[2].moves >= 2,
  "raised a lot: with moves of those levels")

-- --------------------------------------------------------------- the teams
local LEAST, MOST = 2, 4
local FILES = {
  emerald = { pairs = {}, count = 51 },
  frlg = { pairs = { 541, 542, 543, 544 }, crowds = { 361, 363, 371, 374, 382, 385, 390 }, count = 52 },
  rs = { pairs = {}, crowds = { 568, 3 }, count = 40 },
  johto = { pairs = { "radio2", "radio4", "radio7", "radio9", "keeper1", "switch1", "switch2" }, count = 28 },
}

local function checkRows(where, rows, seen)
  for _, row in ipairs(rows) do
    local moves, count = {}, 0
    for _, move in ipairs(row.moves) do
      if not moves[move] then moves[move], count = true, count + 1 end
    end
    check(count == 4 and #row.moves == 4, where .. ", " .. row.species .. ": four different moves")
    check(not seen[row.species], where .. ": two " .. row.species)
    seen[row.species] = true
  end
end

for name, wanted in pairs(FILES) do
  local file, isPair, isCrowd = require("adv_difficulty.src.teams.grunts_" .. name), {}, {}
  local count, before = 0, {}
  for _, id in ipairs(wanted.pairs) do isPair[id] = true end
  for _, id in ipairs(wanted.crowds or {}) do isCrowd[id] = true end
  for id, rows in pairs(file.teams) do
    local more, seen, where = file.extras[id] or {}, {}, name .. " " .. id
    count = count + 1
    checkRows(where, rows, seen)
    checkRows(where, more, seen)
    check(#rows >= LEAST and #rows + #more <= MOST, where .. ": two to four")
    check(#rows + #more >= 3, where .. ": enough for a battle of two")
    if isPair[id] then check(#rows == 3 and #more == 0, where .. ": three on both, as who battles beside them") end
    if isCrowd[id] then check(#rows == MOST, where .. ": four, of a lower level than the rest") end
    if not (isPair[id] or isCrowd[id]) then check(#more == 1, where .. ": one more on ULTRA") end
    local list = {}
    for species in pairs(seen) do list[#list + 1] = species end
    table.sort(list)
    list = table.concat(list, " ")
    check(not before[list], where .. ": the same team as " .. tostring(before[list]))
    before[list] = id
  end
  for id in pairs(file.extras) do check(file.teams[id], name .. " " .. id .. ": has a team") end
  check(count == wanted.count, name .. ": " .. count .. " teams")
end

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
