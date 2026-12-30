-- adv_moves' new moves in the bosses' sets (src/Upgrade.lua, src/Known.lua,
-- src/NewMoves.lua) and in the other trainers' (src/Sets.lua): run from the
-- repository's root with luajit adv_difficulty/tests/upgrade_test.lua.
package.path = "./?.lua;" .. package.path
local Known = require("adv_difficulty.src.Known")
local NewMoves = require("adv_difficulty.src.NewMoves")
local Sets = require("adv_difficulty.src.Sets")
local Upgrade = require("adv_difficulty.src.Upgrade")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- { type, power, accuracy, category }
local MOVES = {
  ROCK_SLIDE = { "ROCK", 75, 90 }, STONE_EDGE = { "ROCK", 100, 80 }, POWER_GEM = { "ROCK", 80, 100, "special" },
  EARTHQUAKE = { "GROUND", 100, 100 }, BULLDOZE = { "GROUND", 60, 100 }, TACKLE = { "NORMAL", 35, 95 },
  FAKE_OUT = { "NORMAL", 40, 100 }, HARDEN = { "NORMAL", 0, 0 }, DEFENSE_CURL = { "NORMAL", 0, 0 },
  ROLLOUT = { "ROCK", 30, 90 }, IRON_HEAD = { "STEEL", 80, 100 }, DUAL_CHOP = { "DRAGON", 40, 90 },
  U_TURN = { "BUG", 70, 100 }, STEEL_WING = { "STEEL", 70, 90 }, WHIRLWIND = { "NORMAL", 0, 0 },
  ROOST = { "FLYING", 0, 0 }, GIGA_IMPACT = { "NORMAL", 150, 90 }, SPIKES = { "GROUND", 0, 0 },
  ROCK_THROW = { "ROCK", 50, 90 }, DIG = { "GROUND", 60, 100 },
  SEISMIC_TOSS = { "FIGHTING", 100, 100 },
  HEX = { "GHOST", 65, 100, "special" }, SHADOW_BALL = { "GHOST", 80, 100, "special" },
  ICE_PUNCH = { "ICE", 75, 100, "special" }, PSYCHIC = { "PSYCHIC", 90, 100, "special" },
  THUNDERBOLT = { "ELECTRIC", 95, 100, "special" }, DESTINY_BOND = { "GHOST", 0, 0 },
}
local SPECIES = {
  GOLEM = { types = { "ROCK", "GROUND" }, base = { atk = 110, spa = 55 }, pre = { "GEODUDE" }, tms = { "STONE_EDGE" },
    level = {} },
  GENGAR = { types = { "GHOST", "POISON" }, base = { atk = 65, spa = 130 }, tms = { "SHADOW_BALL" },
    level = { { 19, "HEX" } } },
  GEODUDE = { types = { "ROCK", "GROUND" }, base = { atk = 80, spa = 30 },
    tms = { "BULLDOZE", "DUAL_CHOP", "SEISMIC_TOSS" },
    level = { { 30, "IRON_HEAD" }, { 20, "ROCK_SLIDE" }, { 1, "U_TURN" }, { 1, "GIGA_IMPACT" } } },
  SKARMORY = { types = { "STEEL", "FLYING" }, base = { atk = 80, spa = 40 }, tms = { "ROOST" }, level = {} },
}
local function asSet(list)
  local out = {}
  for _, move in ipairs(list or {}) do out[move] = true end
  return out
end
local function newData(withNew)
  return {
    move = function(name)
      local m = MOVES[name]
      if not m or (NewMoves.IS[name] and not withNew) then return nil end
      return { type = m[1], power = m[2], accuracy = m[3], effect = 0 }
    end,
    categoryOf = function(name) return MOVES[name][4] or "physical" end,
    types = function(species) return SPECIES[species].types end,
    base = function(species) return SPECIES[species].base end,
    preEvolutions = function(species) return SPECIES[species].pre end,
    machineMoves = function(species) return withNew and asSet(SPECIES[species].tms) or {} end,
    tutorMoves = function() return {} end,
    levelMoves = function(species) return withNew and SPECIES[species].level or {} end,
    eggMoves = function() return {} end,
    moves = function(mon) return mon.moves end,
  }
end
local function env(badges, without) return { data = newData(not without), badges = badges } end
local function moves(species, level, badges, list, without)
  return table.concat(Upgrade.moves({ species = species, level = level }, list, env(badges, without)), " ")
end

-- ---------------------------------------------------------------- what it may know
local GEODUDE = { species = "GEODUDE", level = 12 }
check(not Known.of(GEODUDE, env(0)).BULLDOZE, "no new TM before the first badge")
check(Known.of(GEODUDE, env(1)).BULLDOZE, "from it on, within the power allowed")
check(not Known.of(GEODUDE, env(4)).DUAL_CHOP and Known.of(GEODUDE, env(5)).DUAL_CHOP,
  "a move of two hits counts by both")
check(not Known.of(GEODUDE, env(8)).IRON_HEAD, "a level move only from its level")
check(Known.of({ species = "GOLEM", level = 30 }, env(8)).IRON_HEAD, "and what it learned before it evolved")
check(not Known.of(GEODUDE, env(8, true)).BULLDOZE, "without adv_moves none")

-- ---------------------------------------------------------------- the rule
local OLD = { "ROCK_SLIDE", "EARTHQUAKE", "TACKLE", "HARDEN" }
check(moves("GOLEM", 45, 8, OLD, true) == table.concat(OLD, " "), "without adv_moves the set stays")
check(moves("GOLEM", 20, 7, { "ROCK_SLIDE", "EARTHQUAKE", "TACKLE", "FAKE_OUT" })
  == "ROCK_SLIDE EARTHQUAKE DUAL_CHOP FAKE_OUT", "the weakest attack goes for a new type")
check(moves("GOLEM", 45, 8, OLD) == "STONE_EDGE EARTHQUAKE DUAL_CHOP IRON_HEAD",
  "a stronger one of its type, and new types: " .. moves("GOLEM", 45, 8, OLD))
check(moves("GEODUDE", 12, 1, { "FAKE_OUT", "ROLLOUT", "DEFENSE_CURL", "EARTHQUAKE" })
  == "FAKE_OUT ROLLOUT DEFENSE_CURL EARTHQUAKE", "Fake Out, and Rollout with its Defense Curl, stay")
check(not moves("GEODUDE", 40, 8, OLD):match("U_TURN") and not moves("GEODUDE", 40, 8, OLD):match("GIGA_IMPACT"),
  "U-turn and Giga Impact never go in on their own")
check(moves("SKARMORY", 40, 8, { "STEEL_WING", "SPIKES", "WHIRLWIND", "EARTHQUAKE" })
  == "STEEL_WING SPIKES ROOST EARTHQUAKE", "Roost for the ones that hold, in Whirlwind's place")

local GENGAR_SET = { "THUNDERBOLT", "PSYCHIC", "ICE_PUNCH", "DESTINY_BOND" }
check(moves("GENGAR", 45, 8, GENGAR_SET) == "THUNDERBOLT PSYCHIC SHADOW_BALL DESTINY_BOND",
  "an older attack of the new type worth more goes in: " .. moves("GENGAR", 45, 8, GENGAR_SET))
check(moves("GENGAR", 45, 4, GENGAR_SET) == "THUNDERBOLT PSYCHIC HEX DESTINY_BOND",
  "but only within what the badges allow")

local party = { { species = "GOLEM", level = 45, moves = OLD, moveIds = {} }, { species = "SKARMORY", level = 40,
  moves = { "SPIKES" }, moveIds = {} } }
Upgrade.team(party, env(8))
check(party[1].moves[1] == "STONE_EDGE" and party[1].moveIds == nil and OLD[1] == "ROCK_SLIDE",
  "a team's sets change, the written rows do not")

-- ---------------------------------------------------------------- a raised team
-- All the moves it may have, not only the new ones, for the attacks its level has
-- left behind.
local function raised(list, level)
  local all = env(8)
  all.all = true
  return Upgrade.moves({ species = "GEODUDE", level = level }, list, all)
end
local function has(list, wanted)
  for _, move in ipairs(list) do
    if move == wanted then return true end
  end
  return false
end
local OLD_SET = { "ROCK_THROW", "DIG", "TACKLE", "DEFENSE_CURL" }
local set40 = raised(OLD_SET, 40)
check(has(set40, "ROCK_SLIDE") and not has(set40, "ROCK_THROW"),
  "a stronger one of its type: " .. table.concat(set40, " "))
check(not has(raised(OLD_SET, 19), "ROCK_SLIDE"), "not before its level")
check(has(set40, "DIG"), "what is there for its type stays")
check(#set40 == 4 and not has(set40, "SEISMIC_TOSS"), "never Seismic Toss")
check(not moves("GEODUDE", 40, 8, OLD_SET):match("ROCK_SLIDE"), "only the new moves for a team at its level")

-- ---------------------------------------------------------------- the data
for _, row in ipairs(Upgrade.STATUS) do check(NewMoves.IS[row.move], row.move .. " is a new move") end
for move in pairs(Upgrade.SKIP) do check(NewMoves.IS[move], move .. " is a new move") end
for _, part in ipairs({ "FACTOR", "NEVER", "WEAK", "CAP_POWER" }) do
  for move in pairs(NewMoves[part]) do check(NewMoves.IS[move], part .. ": " .. move .. " is a new move") end
end
local count = 0
for _ in pairs(NewMoves.IS) do count = count + 1 end
check(count == 76, "all 76 of them: " .. count)

-- ---------------------------------------------------------------- the other trainers
local data = newData(true)
data.badges = 8
local GOLEM = { species = "GOLEM", level = 45 }
check(Sets.worth(GOLEM, "GIGA_IMPACT", data) == 0, "a turn to recharge: never")
check(Sets.worth(GOLEM, "DUAL_CHOP", data) == 40 * 2 * 0.9, "both hits count")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
