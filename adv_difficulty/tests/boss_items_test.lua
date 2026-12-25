-- What the bosses hold (src/BossItems.lua): run from the repository's root
-- with luajit adv_difficulty/tests/boss_items_test.lua.
package.path = "./?.lua;" .. package.path
local BossItems = require("adv_difficulty.src.BossItems")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

local MOVES = {
  TACKLE = { "NORMAL", 35, "physical" }, SLASH = { "NORMAL", 70, "physical" },
  EARTHQUAKE = { "GROUND", 100, "physical" }, ROCK_SLIDE = { "ROCK", 75, "physical" },
  SURF = { "WATER", 95, "special" }, OVERHEAT = { "FIRE", 140, "special" },
  REST = { "PSYCHIC", 0, "status" }, SWORDS_DANCE = { "NORMAL", 0, "status" }, GROWL = { "NORMAL", 0, "status" },
}
local SPECIES = {
  RHYDON = { { "GROUND", "ROCK" }, { hp = 105, atk = 130, def = 120, spe = 40, spa = 45, spd = 45 } },
  RATTATA = { { "NORMAL", "NORMAL" }, { hp = 30, atk = 56, def = 35, spe = 72, spa = 25, spd = 35 } },
  LAPRAS = { { "WATER", "ICE" }, { hp = 130, atk = 85, def = 80, spe = 60, spa = 85, spd = 95 } },
  PIKACHU = { { "ELECTRIC", "ELECTRIC" }, { hp = 35, atk = 55, def = 30, spe = 90, spa = 50, spd = 40 } },
}
local function env(share, badges)
  return {
    share = share, badges = badges,
    moves = function(mon) return mon.moves end,
    categoryOf = function(move) return MOVES[move][3] end,
    base = function(species) return SPECIES[species][2] end,
    side = function() return "atk" end,
    types = function(species) return SPECIES[species][1] end,
    moveType = function(move) return MOVES[move][1], MOVES[move][2] end,
  }
end
local function mon(species, moves, item) return { species = species, moves = moves, heldItem = item } end
local function given(party, share, badges)
  BossItems.give(party, env(share, badges))
  local out = {}
  for i, m in ipairs(party) do out[i] = m.heldItem or "-" end
  return table.concat(out, " ")
end
local function rats(n)
  local out = {}
  for i = 1, n do out[i] = mon("RATTATA", { "TACKLE", "GROWL" }) end
  return out
end

-- How many, and who.
check(BossItems.count(3, 1) == 1 and BossItems.count(4, 1) == 2 and BossItems.count(6, 3) == 6
  and BossItems.count(6, 0) == 0, "count")
check(given(rats(3), 1, 0) == "- - SILK_SCARF", "a third: the last one only")
check(given(rats(3), 2, 2) == "SILK_SCARF - SILK_SCARF", "two thirds: the last, then the first")
check(given(rats(6), 3, 0) == "SILK_SCARF SITRUS_BERRY ORAN_BERRY LUM_BERRY PERSIM_BERRY SILK_SCARF",
  "before the third badge: berries and type items")
check(given(rats(6), 3, 3) == "SILK_SCARF LUM_BERRY SALAC_BERRY LIECHI_BERRY SCOPE_LENS SILK_SCARF",
  "from the third: the strong ones")

-- What suits each.
local BAND = { "EARTHQUAKE", "ROCK_SLIDE", "TACKLE", "SURF" }
check(given({ mon("RHYDON", BAND) }, 3, 3) == "CHOICE_BAND", "four attacks: Choice Band")
check(given({ mon("RHYDON", BAND) }, 3, 2) == "SOFT_SAND", "not before the third badge")
check(given({ mon("RATTATA", { "TACKLE", "GROWL" }), mon("LAPRAS", { "SURF", "GROWL" }) }, 3, 8)
  == "SILK_SCARF LEFTOVERS", "the bulky one takes the Leftovers")
check(given({ mon("LAPRAS", { "SURF", "REST" }) }, 3, 0) == "CHESTO_BERRY", "Rest: a Chesto Berry")
check(given({ mon("LAPRAS", { "OVERHEAT", "SURF" }) }, 3, 3) == "WHITE_HERB", "Overheat: a White Herb")
check(given({ mon("RATTATA", { "SWORDS_DANCE", "SLASH" }) }, 3, 3) == "LUM_BERRY", "sets up: a Lum Berry")
check(given({ mon("RATTATA", { "SLASH", "GROWL" }) }, 3, 3) == "SCOPE_LENS", "Slash: a Scope Lens")
check(given({ mon("PIKACHU", { "TACKLE", "GROWL" }) }, 3, 3) == "LIGHT_BALL", "Pikachu: a Light Ball")

check(given({ mon("PIKACHU", { "TACKLE" }), mon("PIKACHU", { "TACKLE" }), mon("PIKACHU", { "TACKLE" }),
  mon("PIKACHU", { "TACKLE" }), mon("PIKACHU", { "TACKLE" }) }, 3, 3)
  == "LIGHT_BALL LUM_BERRY LIECHI_BERRY SALAC_BERRY LIGHT_BALL", "fast ones: Liechi first")

-- No item of luck on a full team, fast or slow.
local LUCK = { QUICK_CLAW = true, KINGS_ROCK = true, BRIGHTPOWDER = true, FOCUS_BAND = true }
for _, species in ipairs({ "RATTATA", "PIKACHU", "LAPRAS" }) do
  local party, luck, bare = {}, 0, 0
  for i = 1, 6 do party[i] = mon(species, { "GROWL" }) end
  BossItems.give(party, env(3, 8))
  for _, m in ipairs(party) do
    if LUCK[m.heldItem] then luck = luck + 1 end
    if not m.heldItem then bare = bare + 1 end
  end
  check(luck == 0 and bare == 0, species .. ": six items, none of luck")
end

-- Items of its own.
check(given({ mon("RATTATA", { "TACKLE" }, "SITRUS_BERRY") }, 3, 2) == "SITRUS_BERRY", "a small berry stays early")
check(given({ mon("RATTATA", { "TACKLE" }, "SITRUS_BERRY") }, 3, 3) == "SILK_SCARF", "and gives way later")
check(given({ mon("RATTATA", { "TACKLE" }, "KINGS_ROCK") }, 3, 8) == "KINGS_ROCK", "a strong one stays")
check(given({ mon("RATTATA", { "TACKLE" }, "WHITE_HERB"), mon("RATTATA", { "TACKLE" }, "WHITE_HERB") }, 3, 8)
  == "WHITE_HERB WHITE_HERB", "the ROM's own stay, repeated or not")

-- adv_moves' items: only when the game has them, from the third badge, one
-- a team but for the Life Orb.
local HITTER = { "EARTHQUAKE", "ROCK_SLIDE", "SLASH", "SURF" }
local function modern(party, badges, evolves)
  local e = env(3, badges)
  e.itemExists = function() return true end
  e.evolves = function(species) return species == evolves end
  BossItems.give(party, e)
  local out = {}
  for i, m in ipairs(party) do out[i] = m.heldItem or "-" end
  return table.concat(out, " ")
end
check(modern({ mon("LAPRAS", { "SURF", "REST", "GROWL" }) }, 8, "LAPRAS") == "CHESTO_BERRY", "a move's own item first")
check(modern({ mon("RATTATA", { "TACKLE" }) }, 2, "RATTATA") ~= "EVIOLITE", "none before the third badge")
check(modern({ mon("RATTATA", { "TACKLE" }), mon("RATTATA", { "TACKLE" }) }, 3, "RATTATA") == "SILK_SCARF EVIOLITE",
  "one Eviolite a team")
local three = { mon("PIKACHU", HITTER, "X"), mon("RATTATA", HITTER), mon("RATTATA", HITTER) }
check(modern(three, 8) == "X LIFE_ORB LIFE_ORB", "two Life Orbs at most")
check(given({ mon("RATTATA", HITTER) }, 3, 8) ~= "LIFE_ORB", "and none without adv_moves")
local wanted = mon("RATTATA", { "TACKLE" }); wanted.adv_row = { want = "SALAC_BERRY" }
check(given({ wanted }, 3, 8) == "SALAC_BERRY", "a NATIONAL set's item")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
