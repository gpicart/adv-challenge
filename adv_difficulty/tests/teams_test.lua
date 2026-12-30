-- The written boss teams (src/Teams.lua), the legality check (src/Legal.lua)
-- and the hook's step (src/BossStep.lua): run from the repository's root
-- with luajit adv_difficulty/tests/teams_test.lua.
package.path = "./?.lua;" .. package.path
local Teams = require("adv_difficulty.src.Teams")
local Legal = require("adv_difficulty.src.Legal")
local BossStep = require("adv_difficulty.src.BossStep")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- A written boss: one to `most` rows, each with four different moves.
local function checkRows(where, rows, most)
  check(#rows >= 1 and #rows <= most, where .. ": " .. #rows .. " rows")
  for i, row in ipairs(rows) do
    local seen, count = {}, 0
    for _, move in ipairs(row.moves or {}) do
      if not seen[move] then seen[move], count = true, count + 1 end
    end
    check(type(row.species) == "string" and count == 4 and #row.moves == 4,
      ("%s, row %d (%s): four different moves"):format(where, i, tostring(row.species)))
  end
end

-- The data files load and have the format.
for _, name in ipairs({ "emerald", "rs", "frlg", "johto", "rocket" }) do
  local data = require("adv_difficulty.src.teams." .. name)
  check(next(data.teams) and next(data.extras), name .. ".lua has teams and extras")
  for id, rows in pairs(data.teams) do
    checkRows(name .. " " .. id, rows, 6)
    for _, row in ipairs(rows) do checkRows(name .. " " .. id .. ", one of", row.oneOf or { row }, 3) end
  end
  check(next(data.swaps) or name == "johto" or name == "rocket", name .. ".lua has swaps")
  for id, swaps in pairs(data.swaps) do
    local rows = {}
    for i, entry in ipairs(swaps) do
      rows[i] = entry[2]
      check(type(entry[1]) == "string" and entry[1] ~= entry[2].species, name .. " " .. id .. ": swaps two species")
    end
    checkRows(name .. " " .. id .. " swaps", rows, 6)
  end
  for id, rows in pairs(data.extras) do
    checkRows(name .. " " .. id .. " extras", rows, 5)
    -- HARD's extras come first, so ULTRA always has them too.
    for i = 2, #rows do
      check(rows[i - 1].hard or not rows[i].hard, name .. " " .. id .. ": the hard extras go first")
    end
  end
end
check(Teams.tableOf("ruby") == "rs" and Teams.tableOf("leafgreen") == "frlg"
  and Teams.tableOf("emerald") == "emerald" and Teams.tableOf("johto") == "johto"
  and Teams.tableOf("rocket") == "rocket", "games to tables")

-- Johto's bosses have six on ULTRA; on HARD the leaders have their own and one a
-- badge, and the others four at SILVER's first, five or six after it.
do
  local johto = require("adv_difficulty.src.teams.johto")
  local HARD_SIZE = { FALKNER = 3, BUGSY = 4, WHITNEY = 4, MORTY = 6, CHUCK = 6, JASMINE = 6, PRYCE = 6, CLAIR = 6,
    ["SILVER 20"] = 4, ["SILVER 26"] = 6, ["SILVER 40"] = 6, ["SILVER 48"] = 6, ["SILVER 58"] = 6, ["SILVER 62"] = 6,
    ["PETREL 34"] = 5, ["PROTON 17"] = 3, ["PROTON 40"] = 5, ["PETREL 39"] = 6,
    WILL = 6, KOGA = 6, BRUNO = 6, KAREN = 6, LANCE = 6 }
  for name, size in pairs(HARD_SIZE) do
    local extras = johto.extras[name] or {}
    local count, all = #johto.teams[name], #johto.teams[name] + #extras
    for _, row in ipairs(extras) do count = count + (row.hard and 1 or 0) end
    check(count == size and all == 6, ("%s: %d on HARD, %d on ULTRA"):format(name, count, all))
  end
  -- Who fights beside another brings three, which is all that a battle of two takes.
  local DUOS = { ["ARIANA 35"] = true, ["GRUNT 33"] = true, ["ARIANA 39"] = true, ARCHER = true }
  for name in pairs(DUOS) do check(#johto.teams[name] == 3 and not johto.extras[name], name .. " brings three") end
  for name in pairs(johto.teams) do check(HARD_SIZE[name] or DUOS[name], name .. " is one of them") end
end

-- JESSIE, JAMES, BUTCH and CASSIDY always battle two at a time, where a trainer
-- brings three at most: three on ULTRA, two or three on HARD.
do
  local rocket, battles = require("adv_difficulty.src.teams.rocket"), 0
  for key, rows in pairs(rocket.teams) do
    local extras = rocket.extras[key] or {}
    local count = #rows
    for _, row in ipairs(extras) do count = count + (row.hard and 1 or 0) end
    check(count >= 2 and #rows + #extras == 3, ("%s: %d on HARD, %d on ULTRA"):format(key, count, #rows + #extras))
    battles = battles + 1
    -- The key says who is written, in the order they are in.
    local words = { key:match("^%u+") }
    for i, row in ipairs(rows) do words[i + 1] = row.species end
    check(key:match("^(.*) %d+$") == table.concat(words, " "), key .. ": its own POKeMON are the ones written")
  end
  for key in pairs(rocket.extras) do check(rocket.teams[key], key .. " has a team too") end
  -- JESSIE and JAMES, meeting by meeting: as many each on HARD too.
  local function onHard(key)
    local count = #rocket.teams[key]
    for _, row in ipairs(rocket.extras[key] or {}) do count = count + (row.hard and 1 or 0) end
    return count
  end
  for jessie, james in pairs({
    ["EKANS MEOWTH 12"] = "KOFFING 13", ["EKANS MEOWTH 23"] = "KOFFING WEEPINBELL 23",
    ["ARBOK MEOWTH 26"] = "WEEZING WEEPINBELL 26", ["ARBOK LICKITUNG MEOWTH 32"] = "WEEZING WEEPINBELL 32",
    ["SEVIPER MEOWTH 14"] = "CACNEA 14", ["SEVIPER DUSTOX MEOWTH 23"] = "CACNEA 23",
    ["SEVIPER DUSTOX MEOWTH 32"] = "CACNEA CHIMECHO 32", ["EKANS MEOWTH 14"] = "KOFFING 14",
    ["ARBOK MEOWTH WOBBUFFET 34"] = "WEEZING WEEPINBELL 34", ["ARBOK MEOWTH WOBBUFFET 38"] = "WEEZING VICTREEBEL 38",
    ["WOBBUFFET SEVIPER ARBOK 72"] = "WEEZING CACTURNE VICTREEBEL 72",
  }) do
    local hers, his = onHard("JESSIE " .. jessie), onHard("JAMES " .. james)
    check(hers == his, ("JESSIE %s has %d on HARD and JAMES %d"):format(jessie, hers, his))
  end
  check(battles == 24, battles .. " teams")
  local party = { { species = 1, level = 26 }, { species = 2, level = 27 } }
  local names = { "ARBOK", "MEOWTH" }
  check(Teams.ownKey("JESSIE", party, function(n) return names[n] end) == "JESSIE ARBOK MEOWTH 27", "how one is called")
end

Teams.register("johto", require("adv_difficulty.src.teams.johto"))
-- Who is fought more than once goes by the level of their best too.
check(Teams.keyOf("johto", "SILVER", { { level = 16 }, { level = 20 }, { level = 18 } }) == "SILVER 20",
  "SILVER's second")
check(Teams.keyOf("johto", "SILVER", { { level = 5 } }) == "SILVER" and Teams.of("johto", "SILVER") == nil,
  "his first has no team")
check(Teams.keyOf("johto", "LANCE", { { level = 58 } }) == "LANCE", "LANCE by his name alone")

-- A slot that is one Pokemon or another goes by the game's.
for _, case in ipairs({ { "QUILAVA", "QUILAVA", "EMBER" }, { "CROCONAW", "CROCONAW", "WATER_PULSE" },
  { "TYPHLOSION", "TYPHLOSION", "EMBER" }, { "PIDGEY", "BAYLEEF", "RAZOR_LEAF" } }) do
  local party = { { species = "GASTLY", level = 16 }, { species = "ZUBAT", level = 18 },
    { species = case[1], level = 20 } }
  Teams.apply("SILVER 20", party, {
    game = "johto", evolutions = function(s) return s == "QUILAVA" and { "TYPHLOSION" } or {} end,
    build = function(row, species, level) return { species = species, level = level, moves = row.moves } end,
  })
  check(party[3].species == case[2] and party[3].moves[1] == case[3], "SILVER with " .. case[1])
end

-- A made-up table.
Teams.register("frlg", {
  teams = { [414] = { { species = "GEODUDE", moves = { "ROCK_THROW" } }, { species = "ONIX", item = "HARD_STONE" },
    { species = "KABUTO" } } },
  extras = { [414] = { { species = "OMANYTE", hard = true }, { species = "AERODACTYL" }, { species = "RHYHORN" },
    { species = "SANDSHREW" }, { species = "DIGLETT" } } },
})
local EVOS = { GEODUDE = { "GRAVELER" }, GRAVELER = { "GOLEM" } }
local env = {
  game = "firered",
  evolutions = function(s) return EVOS[s] or {} end,
  build = function(row, species, level, template)
    return { species = species, level = level, moves = row.moves, heldItem = row.item,
      personality = template and template.personality }
  end,
}
local function rom()
  return { { species = "GEODUDE", level = 12, personality = 1 }, { species = "ONIX", level = 14, personality = 2 } }
end

local party = rom()
check(Teams.apply(414, party, env) == 3, "three written rows")
check(party[1].species == "GEODUDE" and party[1].moves[1] == "ROCK_THROW" and party[1].level == 12, "slot 1")
check(party[2].heldItem == "HARD_STONE" and party[2].level == 14, "slot 2 keeps its level")
check(party[3].species == "KABUTO" and party[3].level == 14, "a third row takes the last level")
check(party[1].adv_row ~= nil, "the row is kept for the training")
party = rom()
party[1].species = "GOLEM"
Teams.apply(414, party, env)
check(party[1].species == "GOLEM", "an evolved Pokemon keeps its species")

party = rom()
Teams.apply(414, party, env)
check(Teams.fill(414, party, env, true) == 1 and #party == 4, "HARD: only the hard extra")
check(party[3].species == "OMANYTE" and party[4].species == "KABUTO", "extras go before the last")
check(party[3].level == 12 and party[3].personality == nil, "at the lowest level, a new personality")
party = rom()
Teams.apply(414, party, env)
check(Teams.fill(414, party, env, false) == 3 and #party == 6, "ULTRA: up to six")
check(party[6].species == "KABUTO", "the last stays last")
party = rom()
check(Teams.apply(999, party, env) == 0 and #party == 2, "no table: the ROM's team")
check(Teams.apply(414, party, { game = "emerald", build = env.build }) == 0, "another game's table is not read")

-- The swaps: a Pokemon for another, in the whole team.
Teams.register("frlg", { swaps = { [500] = { { "ONIX", { species = "KABUTO" } }, { "ONIX", { species = "GEODUDE" } },
  { "ZUBAT", { species = "GOLBAT" } }, { "ABRA", { species = "ONIX" } } } } })
local AT = { GRAVELER = 25 }
env.evolvesAt = function(_, into) return AT[into] end
EVOS.ONIX, EVOS.ZUBAT, EVOS.GOLBAT = { "STEELIX" }, { "GOLBAT" }, { "CROBAT" }
local function swapped(...)
  local team, out = {}, {}
  for i, species in ipairs({ ... }) do team[i] = { species = species, level = 24 + i, personality = i } end
  local n = Teams.swap(500, team, env)
  for i, mon in ipairs(team) do out[i] = mon.species .. mon.level end
  return n .. " " .. table.concat(out, " ")
end
check(swapped("ONIX", "MACHAMP") == "1 KABUTO25 MACHAMP26", "in its slot, at its level: " .. swapped("ONIX", "MACHAMP"))
check(swapped("ONIX", "ONIX") == "2 KABUTO25 GRAVELER26", "one swap each, grown by its level")
check(swapped("STEELIX", "ONIX") == "2 GRAVELER25 KABUTO26", "the species first, then one evolved from it")
check(swapped("CROBAT") == "1 CROBAT25", "one already past the new species stays")
check(swapped("MACHAMP") == "0 MACHAMP25", "nobody to swap")

-- A team LEVEL SCALING raised: the rows that are nobody's evolve too.
env.grow = function(species, level) return species == "RHYHORN" and level >= 42 and "RHYDON" or species end
Teams.register("frlg", { teams = { [600] = { { species = "ONIX" }, { species = "RHYHORN" }, { species = "RHYHORN" } } },
  extras = { [600] = { { species = "RHYHORN" } } }, swaps = { [600] = { { "ONIX", { species = "RHYHORN" } } } } })
local function raisedTo(level)
  local team, out = { { species = "ONIX", level = level }, { species = "ABRA", level = level } }, {}
  Teams.apply(600, team, env)
  Teams.fill(600, team, env)
  Teams.swap(600, team, env)
  for i, mon in ipairs(team) do out[i] = mon.species end
  return table.concat(out, " ")
end
check(raisedTo(42) == "RHYDON RHYDON RHYDON RHYDON", "a new slot, an extra and a swap: " .. raisedTo(42))
check(raisedTo(41) == "RHYHORN RHYHORN RHYHORN RHYHORN", "not before their level: " .. raisedTo(41))
env.grow = nil
check(raisedTo(42) == "RHYHORN RHYHORN RHYHORN RHYHORN", "a team nobody raised stays as written")

-- Legality.
local data = {
  exists = function(s) return s == "GEODUDE" or s == "GRAVELER" or s == "ONIX" end,
  levelMoves = function(s)
    return ({ GEODUDE = { { 1, "TACKLE" }, { 11, "ROCK_THROW" }, { 41, "EXPLOSION" } },
      GRAVELER = { { 1, "TACKLE" }, { 34, "ROLLOUT" } } })[s] or {}
  end,
  preEvolutions = function(s) return s == "GRAVELER" and { "GEODUDE" } or {} end,
  machineMoves = function(s) return s == "GEODUDE" and { EARTHQUAKE = true } or {} end,
  tutorMoves = function(s) return s == "GRAVELER" and { SEISMIC_TOSS = true } or {} end,
  eggMoves = function(s) return s == "GEODUDE" and { "BLOCK" } or {} end,
  moveExists = function(m) return m ~= "SHADOW_RUSH" end,
  itemExists = function(i) return i == "LEFTOVERS" end,
  abilities = function(s) return s == "GRAVELER" and { "ROCK_HEAD", "STURDY" } or {} end,
}
check(Legal.how("GRAVELER", 30, "ROCK_THROW", data) == "level", "pre-evolution's level move")
check(Legal.how("GRAVELER", 30, "EXPLOSION", data) == nil, "not before its level")
check(Legal.how("GRAVELER", 30, "EARTHQUAKE", data) == "machine", "pre-evolution's TM")
check(Legal.how("GRAVELER", 30, "SEISMIC_TOSS", data) == "tutor", "tutor")
check(Legal.how("GRAVELER", 30, "BLOCK", data) == "egg", "the line's egg move")
check(#Legal.problems({ species = "GRAVELER", moves = { "ROCK_THROW", "BLOCK" }, item = "LEFTOVERS",
  ability = "STURDY", nature = "ADAMANT", evs = { atk = 252, hp = 252, def = 6 } }, 30, data) == 0, "a legal row")
local p = Legal.problems({ species = "GRAVELER", moves = { "EXPLOSION", "SHADOW_RUSH", "TACKLE", "TACKLE" },
  item = "MASTER_BALLZ", ability = "LEVITATE", nature = "SPICY", evs = { hp = 300 } }, 30, data)
check(#p == 7, "seven problems: " .. table.concat(p, "; "))
check(#Legal.problems({ species = "MISSINGNO" }, 5, data) == 1, "no such species")
check(#Legal.problems({ species = "GRAVELER", moves = { "EXPLOSION" } }, 5, data) == 1
  and #Legal.problems({ species = "GRAVELER", moves = { "EXPLOSION" }, early = "EXPLOSION" }, 5, data) == 0,
  "a row's early move may come before its level")

-- The step: only bosses, only Hard and Ultra, never an untouched battle.
local trained = 0
local stepData = {
  game = function() return "firered" end,
  evolutions = env.evolutions, build = env.build,
  badges = function() return 8 end,
  itemBadges = function() return 8 end, moveBadges = function() return 8 end,
  base = function() return { hp = 80, atk = 100, def = 100, spe = 40, spa = 40, spd = 50 } end,
  moves = function(mon) trained = trained + 1; return mon.moves or {} end,
  categoryOf = function() return "physical" end,
  types = function() return { "ROCK", "GROUND" } end,
  abilities = function() return { "ROCK_HEAD", "STURDY" } end,
  weakTo = function() return { GRASS = 4, WATER = 4 } end,
  moveType = function() return "ROCK", 50 end,
  random32 = function() return 0x12345678 end,
  evolvesAt = env.evolvesAt,
  preEvolutions = data.preEvolutions, levelMoves = function() return {} end, machineMoves = function() return {} end,
  tutorMoves = function() return {} end, eggMoves = function() return {} end, move = function() return nil end,
}
local function ctx(difficulty, boss, untouched)
  return { difficulty = difficulty, data = stepData,
    isBoss = function() return boss end, untouched = function() return untouched end }
end
party = rom()
BossStep.apply(414, 84, party, ctx("normal", true, false))
check(#party == 2 and party[1].evs == nil, "Normal: nothing")
party = rom()
BossStep.apply(414, 84, party, ctx("hard", false, false))
check(#party == 2 and party[1].evs == nil, "not a boss: nothing")
party = rom()
BossStep.apply(414, 84, party, ctx("hard", true, true))
check(#party == 2 and party[1].evs == nil, "untouched: nothing")
party = rom()
BossStep.apply(414, 84, party, ctx("hard", true, false))
check(#party == 4 and party[1].evs and party[1].evs.atk == 252, "Hard boss: written, hard extra, trained")
party = rom()
BossStep.apply(414, 84, party, ctx("ultra", true, false))
check(#party == 6 and party[6].ivs.hp == 31, "Ultra boss: six, IVs 31")
for _, mon in ipairs(party) do
  if mon.personality == nil then check(false, "every Pokemon has a personality") end
end

-- JAMES in MT. MOON raised from 13 to 31, and one who never evolves.
Teams.register("frlg", { extras = { [700] = {
  { species = "BELLSPROUT", hard = true }, { species = "MEOWTH", hard = true } } } })
local function mtMoon(raised)
  local c, team = ctx("hard", true, false), { { species = "KOFFING", level = 31, personality = 1 } }
  c.raised, c.seed = raised, function() return 1 end
  c.staysAs = function(_, species) return species == "MEOWTH" end
  c.zones = { grow = function(s) return ({ BELLSPROUT = "WEEPINBELL", MEOWTH = "PERSIAN" })[s] or s end }
  BossStep.apply(700, 84, team, c)
  return team[1].species .. " " .. team[2].species
end
check(mtMoon(true) == "WEEPINBELL MEOWTH", "raised: " .. mtMoon(true))
check(mtMoon(false) == "BELLSPROUT MEOWTH", "not raised: " .. mtMoon(false))

-- What they hold goes by the badges of every region, their EVs by those the
-- region has (A Tale Across the Sea's FRESH START).
local function evsAndItems(items)
  stepData.badges, stepData.itemBadges = function() return 0 end, function() return items end
  stepData.moveBadges = stepData.badges
  stepData.itemExists, stepData.evolutions = function() return true end, env.evolutions
  local team, held, evs = rom(), 0, 0
  BossStep.apply(414, 84, team, ctx("hard", true, false))
  for _, mon in ipairs(team) do held = held + (mon.heldItem and 1 or 0) end
  for _, value in pairs(team[1].evs) do evs = evs + value end
  return held, evs
end
local few, evsOfFew = evsAndItems(0)
local all, evsOfAll = evsAndItems(3)
check(few < 4 and all == 4, ("%d hold something with no badge, %d with three elsewhere"):format(few, all))
check(evsOfFew == evsOfAll and evsOfAll < 510, "and the EVs are the same")

-- Rows with a better move for a Pokemon that can learn it.
local function better(can)
  local mon = { species = "PIKACHU", level = 18, moves = { "SHOCK_WAVE", "SEISMIC_TOSS" },
    adv_row = { better = { SEISMIC_TOSS = "SURF" } } }
  Teams.better({ mon, { species = "RAICHU", moves = { "DIG" }, adv_row = {} } },
    { canKnow = function() return can end })
  return table.concat(mon.moves, " ")
end
check(better(true) == "SHOCK_WAVE SURF" and better(false) == "SHOCK_WAVE SEISMIC_TOSS", "the better move, if it can")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
