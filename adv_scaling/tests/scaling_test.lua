-- LEVEL SCALING's rules (src/Scaling.lua) on a small made-up species
-- table: run from the repository's root with
-- luajit adv_scaling/tests/scaling_test.lua.
package.path = "./?.lua;" .. package.path
local Scaling = require("adv_scaling.src.Scaling")
local Evolution = require("adv_scaling.src.shared.Evolution")
local EVO = Evolution.EVO

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- Species by number, with pret's names and evolution rows.
local SPECIES = {
  { "ZIGZAGOON", { { EVO.LEVEL, 20, "LINOONE" } } },
  { "LINOONE" },
  { "GEODUDE", { { EVO.LEVEL, 25, "GRAVELER" } } },
  { "GRAVELER", { { EVO.TRADE, 0, "GOLEM" } } },
  { "GOLEM" },
  { "ODDISH", { { EVO.LEVEL, 21, "GLOOM" } } },
  { "GLOOM", { { EVO.ITEM, 98, "VILEPLUME" }, { EVO.ITEM, 93, "BELLOSSOM" } } },
  { "VILEPLUME" }, { "BELLOSSOM" },
  { "ZUBAT", { { EVO.LEVEL, 22, "GOLBAT" } } },
  { "GOLBAT", { { EVO.FRIENDSHIP, 0, "CROBAT" } } },
  { "CROBAT" },
  { "WURMPLE", { { EVO.LEVEL_SILCOON, 7, "SILCOON" }, { EVO.LEVEL_CASCOON, 7, "CASCOON" } } },
  { "SILCOON" }, { "CASCOON" },
  { "TYROGUE", { { EVO.LEVEL_ATK_GT_DEF, 20, "HITMONLEE" }, { EVO.LEVEL_ATK_LT_DEF, 20, "HITMONCHAN" },
    { EVO.LEVEL_ATK_EQ_DEF, 20, "HITMONTOP" } } },
  { "HITMONLEE" }, { "HITMONCHAN" }, { "HITMONTOP" },
  { "NINCADA", { { EVO.LEVEL_NINJASK, 20, "NINJASK" }, { EVO.LEVEL_SHEDINJA, 20, "SHEDINJA" } } },
  { "NINJASK" }, { "SHEDINJA" },
  { "PICHU", { { EVO.FRIENDSHIP, 0, "PIKACHU" } } },
  { "PIKACHU", { { EVO.ITEM, 96, "RAICHU" } } },
  { "RAICHU" },
  { "EEVEE", { { EVO.ITEM, 96, "JOLTEON" }, { EVO.ITEM, 97, "VAPOREON" }, { EVO.ITEM, 95, "FLAREON" },
    { EVO.FRIENDSHIP_DAY, 0, "ESPEON" }, { EVO.FRIENDSHIP_NIGHT, 0, "UMBREON" } } },
  { "JOLTEON" }, { "VAPOREON" }, { "FLAREON" }, { "ESPEON" }, { "UMBREON" },
  { "SLOWPOKE", { { EVO.LEVEL, 37, "SLOWBRO" }, { EVO.TRADE_ITEM, 187, "SLOWKING" } } },
  { "SLOWBRO" }, { "SLOWKING" },
  { "FEEBAS", { { EVO.BEAUTY, 170, "MILOTIC" } } },
  { "MILOTIC" },
}
local ids, names, evos = {}, {}, {}
for i, s in ipairs(SPECIES) do ids[s[1]] = i; names[i] = s[1] end
for i, s in ipairs(SPECIES) do
  evos[i] = {}
  for _, r in ipairs(s[2] or {}) do evos[i][#evos[i] + 1] = { method = r[1], param = r[2], into = ids[r[3]] } end
end
local all = {}
for i in ipairs(SPECIES) do all[i] = i end
local data = {
  evolutions = function(sp) return evos[sp] end,
  name = function(sp) return names[sp] end,
  id = function(name) return ids[name] end,
  species = function() return all end,
}
local function evolve(name, to, opts) return names[Evolution.evolve(data, ids[name], to, opts)] end

-- The reference: the three highest, eggs out, floor of the mean.
check(Scaling.referenceOf({ { level = 10 }, { level = 50 }, { level = 41 }, { level = 30 } }) == 40,
  "reference = floor((50+41+30)/3)")
check(Scaling.referenceOf({ { level = 9 }, { level = 99, isEgg = true } }) == 9, "eggs left out")
check(Scaling.referenceOf({}) == 0, "no Pokemon: 0")

-- SCALE FROM: the boxes only with PARTY+BOX.
local party = { { level = 20 }, { level = 20 }, { level = 20 } }
local boxes = { { mons = { [3] = { level = 80 }, [9] = { level = 70 } } }, { mons = {} } }
check(Scaling.referenceOf(Scaling.playerMons(party, boxes, Scaling.PARTY)) == 20, "PARTY ignores the boxes")
check(Scaling.referenceOf(Scaling.playerMons(party, boxes, Scaling.BOXES)) == 56, "PARTY+BOX reads them")

-- The raise.
local team = { { level = 12 }, { level = 15 } }
check(Scaling.raiseOf(Scaling.OFF, true, 40, team) == 0, "OFF never raises")
check(Scaling.raiseOf(Scaling.BOSSES, true, 40, team) == 27, "boss to reference + 2")
check(Scaling.raiseOf(Scaling.BOSSES, false, 40, team) == 0, "BOSSES leaves the others")
check(Scaling.raiseOf(Scaling.ALL, false, 40, team) == 20, "ALL: others to reference - 5")
check(Scaling.raiseOf(Scaling.ALL, true, 10, team) == 0, "never down")

-- Evolutions.
check(evolve("ZIGZAGOON", 19) == "ZIGZAGOON", "level row not reached")
check(evolve("ZIGZAGOON", 20) == "LINOONE", "level row reached")
check(evolve("GEODUDE", 36) == "GRAVELER", "trade counts from 37 (Graveler reached at 25 + 10 = 35)")
check(evolve("GEODUDE", 37) == "GOLEM", "trade at 37, the whole chain")
check(evolve("ZUBAT", 31) == "GOLBAT", "friendship: Golbat reached at 22, not a Crobat before 32")
check(evolve("ZUBAT", 32) == "CROBAT", "Crobat at 32")
check(evolve("ODDISH", 30) == "GLOOM", "stone: Gloom reached at 21, so 31 needed")
check(evolve("ODDISH", 31) == "VILEPLUME", "and at 31 the fixed target")
check(evolve("GLOOM", 31) == "VILEPLUME", "Gloom's fixed target is Vileplume")
check(evolve("PICHU", 15) == "PIKACHU", "a baby at 15")
check(evolve("PICHU", 24) == "PIKACHU", "Raichu not before Pikachu's 15 + 10, and stone 30")
check(evolve("PICHU", 30) == "RAICHU", "Raichu at 30")
check(evolve("SLOWPOKE", 37) == "SLOWBRO", "Slowpoke's level row first")
check(evolve("FEEBAS", 36) == "FEEBAS" and evolve("FEEBAS", 37) == "MILOTIC", "Feebas' beauty counts as a trade")
check(evolve("NINCADA", 25) == "NINJASK", "Nincada becomes a Ninjask, never a Shedinja")
check(evolve("ZIGZAGOON", 50, { everstone = true }) == "ZIGZAGOON", "an Everstone stops it")

-- Wurmple by its personality (upper half mod 10).
check(evolve("WURMPLE", 10, { personality = 3 * 65536 }) == "SILCOON", "Wurmple 0-4: Silcoon")
check(evolve("WURMPLE", 10, { personality = 7 * 65536 }) == "CASCOON", "Wurmple 5-9: Cascoon")

-- Tyrogue by its own stats at the new level.
local function statsOf(a, d) return function() return { attack = a, defense = d } end end
check(evolve("TYROGUE", 20, { stats = statsOf(30, 20) }) == "HITMONLEE", "Attack higher: Hitmonlee")
check(evolve("TYROGUE", 20, { stats = statsOf(20, 30) }) == "HITMONCHAN", "Defense higher: Hitmonchan")
check(evolve("TYROGUE", 20, { stats = statsOf(25, 25) }) == "HITMONTOP", "equal: Hitmontop")

-- Eevee: one of five by the trainer, the same every time.
local seen = {}
for t = 1, 40 do
  local a = evolve("EEVEE", 40, { seed = Evolution.trainerSeed(5, t) })
  local b = evolve("EEVEE", 40, { seed = Evolution.trainerSeed(5, t) })
  check(a == b, "the same trainer, the same Eevee")
  seen[a] = true
end
local kinds = 0
for _ in pairs(seen) do kinds = kinds + 1 end
check(kinds >= 3, "Eevees vary between trainers: " .. kinds)

-- New moves for a Pokemon with its own moves.
local powers = { [1] = 40, [2] = 0, [3] = 60, [4] = 35, [5] = 90, [6] = 0, [7] = 120, [8] = 1 }
local function power(id) return powers[id] end
local learn = { { 1, 1 }, { 10, 2 }, { 22, 5 }, { 30, 6 }, { 35, 7 }, { 40, 8 } }
local function learnset() return learn end
local cand = Scaling.levelCandidates(learnset, 1, 20, 40)
check(table.concat(cand, ",") == "8,7,6,5", "candidates newest first: " .. table.concat(cand, ","))
local moves = { 1, 2, 3, 4 }
local added = Scaling.addMoves(moves, cand, power)
check(added == 2, "two at most: " .. added)
check(table.concat(moves, ",") == "5,2,3,7",
  "power-1 move skipped, 7 and 5 replaced the two weakest attacks: " .. table.concat(moves, ","))
check(moves[2] == 2, "a status move is never replaced")
local short = { 2 }
Scaling.addMoves(short, { 6 }, power)
check(table.concat(short, ",") == "2,6", "a status move only takes a free slot")

-- A whole team.
local rows = {
  { species = ids.ZIGZAGOON, level = 10, heldItem = "ORAN_BERRY" },
  { species = ids.GEODUDE, level = 12, moves = { 1, 2 } },
}
local raise = Scaling.raiseTeam(rows, {
  mode = Scaling.ALL, boss = true, reference = 40, seed = 1, data = data,
  learnset = learnset, power = power,
})
check(raise == 30, "team raised by 30: " .. raise)
check(rows[1].level == 40 and names[rows[1].species] == "LINOONE", "Zigzagoon 10 -> Linoone 40")
check(rows[1].moves == nil, "no ROM moves: the game builds them")
check(rows[1].heldItem == "SITRUS_BERRY", "Oran Berry -> Sitrus Berry from 30")
check(rows[2].level == 42 and names[rows[2].species] == "GOLEM", "Geodude 12 -> Golem 42")
check(#rows[2].moves == 4, "own moves kept and two learned: " .. #rows[2].moves)
check(rows[2].raisedFrom == 12 and rows[2].evolvedFrom == ids.GEODUDE, "marks")
local kept = { { species = ids.ZIGZAGOON, level = 10 }, { species = ids.GEODUDE, level = 12 } }
Scaling.raiseTeam(kept, { mode = Scaling.ALL, boss = true, reference = 40, seed = 1, data = data,
  learnset = learnset, power = power, stays = function(species) return species == ids.ZIGZAGOON end })
check(names[kept[1].species] == "ZIGZAGOON" and kept[1].level == 40 and names[kept[2].species] == "GOLEM",
  "one that never evolves is raised all the same")
local same = { { species = ids.ZIGZAGOON, level = 50 } }
check(Scaling.raiseTeam(same, { mode = Scaling.ALL, boss = true, reference = 40, data = data }) == 0
  and same[1].raisedFrom == nil, "a team above the reference is left alone")

-- ------------------------------------------------------------ wild (PR 6)
local function slot(name, lo, hi) return { species = ids[name], minLevel = lo, maxLevel = hi or lo } end
local areas = {
  land = { slot("ZIGZAGOON", 2, 3), slot("WURMPLE", 2, 3), slot("ZIGZAGOON", 3), slot("WURMPLE", 3),
    slot("ZIGZAGOON", 2), slot("ZIGZAGOON", 4), slot("GEODUDE", 3), slot("GEODUDE", 3),
    slot("ODDISH", 5), slot("ODDISH", 5), slot("ZUBAT", 4), slot("ZUBAT", 4) },
  water = { slot("ZUBAT", 20, 30), slot("ZUBAT", 20, 30), slot("GEODUDE", 25, 30), slot("GEODUDE", 25, 30),
    slot("GEODUDE", 25, 30) },
  fishing = { slot("ZUBAT", 5, 10), slot("GEODUDE", 5, 10), slot("ZUBAT", 10, 30), slot("ZUBAT", 10, 30),
    slot("GEODUDE", 10, 30), slot("ZUBAT", 30, 35), slot("ZUBAT", 30, 35), slot("ZUBAT", 30, 35),
    slot("ZUBAT", 35, 40), slot("GEODUDE", 35, 45) },
}
local f = Scaling.findSlot(areas, ids.ZIGZAGOON, 3)
check(f and f.area == "land" and f.top == 5 and not f.rare, "Zigzagoon 3: land, top 5, common")
f = Scaling.findSlot(areas, ids.ODDISH, 5)
check(f and f.rare, "Oddish 5 (slot 9): rare")
f = Scaling.findSlot(areas, ids.GEODUDE, 28)
check(f and f.area == "water" and f.top == 30 and f.rare, "Geodude 28: water slot 3, rare")
f = Scaling.findSlot(areas, ids.ZUBAT, 7)
check(f and f.area == "fishing" and f.top == 10 and not f.rare, "Old Rod Zubat: top 10, common")
f = Scaling.findSlot(areas, ids.GEODUDE, 8)
check(f and f.rare, "Old Rod Geodude (slot 2): rare")
f = Scaling.findSlot(areas, ids.ZUBAT, 33)
check(f and f.area == "fishing" and f.top == 45, "Super Rod Zubat 33: top 45")
check(Scaling.findSlot(areas, ids.GOLEM, 30) == nil, "no slot: nil")
check(Scaling.findSlot(nil, ids.ZUBAT, 4) == nil, "no table: nil")

check(Scaling.wildLevel(3, 5, 40) == 28, "land 3 (top 5), ref 40 -> 28: " .. Scaling.wildLevel(3, 5, 40))
check(Scaling.wildLevel(5, 5, 40) == 30, "top slot reaches ref - 10")
check(Scaling.wildLevel(3, 5, 12) == 3, "ref 12: top 5 is above 2, no raise")
check(Scaling.wildLevel(3, 5, 100) == 88, "ref 100: 3 -> 88")
check(Scaling.wildLevel(5, 5, 200) == 100, "never above 100")
check(Scaling.scriptedLevel(50, 40) == 50, "scripted above ref - 10: left")
check(Scaling.scriptedLevel(30, 60) == 50, "scripted 30, ref 60 -> 50")
check(Scaling.mapSeed(1) == Scaling.mapSeed(1) and Scaling.mapSeed(1) ~= Scaling.mapSeed(2), "map seed")

local roll = { species = ids.ZIGZAGOON, level = 3 }
check(Scaling.raiseWild(roll, { areas = areas, reference = 40, data = data, mapId = 1 }), "raised")
check(roll.level == 28 and roll.species == ids.ZIGZAGOON, "common Zigzagoon 28 counts 18: no Linoone")
roll = { species = ids.ZIGZAGOON, level = 3 }
Scaling.raiseWild(roll, { areas = areas, reference = 45, data = data, mapId = 1 })
check(roll.level == 33 and roll.species == ids.LINOONE and roll.evolvedFrom == ids.ZIGZAGOON,
  "common Zigzagoon 33 counts 23: Linoone")
roll = { species = ids.ZIGZAGOON, level = 3 }
Scaling.raiseWild(roll, { areas = areas, reference = 45, data = data, mapId = 1, keepSpecies = true })
check(roll.level == 33 and roll.species == ids.ZIGZAGOON and not roll.evolvedFrom,
  "keepSpecies: raised, still a Zigzagoon")
roll = { species = ids.ODDISH, level = 5 }
Scaling.raiseWild(roll, { areas = areas, reference = 31, data = data, mapId = 1 })
check(roll.level == 21 and names[roll.species] == "GLOOM", "rare Oddish 21 -> Gloom")
roll = { species = ids.ZUBAT, level = 4 }
check(not Scaling.raiseWild(roll, { areas = areas, reference = 10, data = data }), "ref 10: no raise")
roll = { species = ids.GOLEM, level = 30 }
check(not Scaling.raiseWild(roll, { areas = areas, reference = 60, data = data }), "no slot, not scripted")
check(Scaling.raiseWild(roll, { areas = areas, scripted = true, reference = 60, data = data })
  and roll.level == 50 and roll.species == ids.GOLEM, "scripted: 50, same species")
roll = { species = ids.GEODUDE, level = 30 }
check(not Scaling.raiseWild(roll, { areas = areas, reference = nil, data = data }), "no reference")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
