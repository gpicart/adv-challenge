-- The bosses' bags (src/BossBag.lua): run from the repository's root with
-- luajit adv_difficulty/tests/boss_bag_test.lua.
package.path = "./?.lua;" .. package.path
local BossBag = require("adv_difficulty.src.BossBag")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end
local function bag(items, top, want) return table.concat(BossBag.fill(items, top, want), " ") end

check(BossBag.potionFor(19) == 22 and BossBag.potionFor(20) == 21, "Super Potion up to 19")
check(BossBag.potionFor(39) == 21 and BossBag.potionFor(40) == 20, "Hyper Potion up to 39")
check(BossBag.potionFor(54) == 20 and BossBag.potionFor(55) == 19, "Max Potion up to 54, then Full Restore")
check(BossBag.count("hard", 4) == 1 and BossBag.count("hard", 5) == 2, "HARD: one, two from five badges")
check(BossBag.count("ultra", 4) == 2 and BossBag.count("ultra", 5) == 3, "ULTRA: one more")

check(bag(nil, 15, 1) == "22 0 0 0", "none in the game: one")
check(bag({ 13, 13, 0, 0 }, 15, 1) == "22 22 0 0", "two weak ones: both lifted, none taken")
check(bag({ 19, 19, 0, 0 }, 49, 3) == "19 19 20 0", "a stronger one stays")
check(bag({ 21, 23, 0, 0 }, 29, 2) == "21 23 21 0", "a Full Heal stays and is not a heal")
check(bag({ 19, 19, 19, 19 }, 58, 3) == "19 19 19 19", "four at most")
check(bag({ 23, 23, 23, 0 }, 58, 3) == "23 23 23 19", "even when it wants more")

local game = { 13, 13, 0, 0 }
local function foe(difficulty, boss, untouched, keeps)
  local out = { items = game, trainerClass = 84, party = { { level = 12 }, { level = 41 } } }
  BossBag.onFoe(out, 414, {
    difficulty = difficulty, data = { badges = function() return 5 end },
    isBoss = function() return boss end, untouched = function() return untouched end,
    keepsBag = function() return keeps end,
  })
  return out.items
end
check(foe("normal", true, false) == game, "NORMAL: the game's")
check(foe("hard", false, false) == game, "an ordinary trainer: the game's")
check(foe("hard", true, true) == game, "an untouched battle: the game's")
check(foe("hard", true, false, true) == game, "a boss that keeps its bag: the game's")
check(table.concat(foe("ultra", true, false), " ") == "20 20 20 0", "a boss: by its top level")
check(table.concat(game, " ") == "13 13 0 0", "the game's own list does not change")

-- The battle gets the foe's bag, once wrapped however many installs.
local seen
local Battle = { start = function(opts) seen = opts.trainerItems; return true, "why" end }
check(BossBag.install(Battle) and BossBag.install(Battle), "installs")
local ok, why = Battle.start({ foe = { items = game } })
check(seen == game and ok and why == "why", "the foe's bag, and every answer of the engine's")
Battle.start({ foe = { items = game }, trainerItems = {} })
check(seen ~= game, "a battle with its own bag keeps it")
Battle.start({ foe = { items = game }, wild = true })
check(seen == nil, "a wild one has none")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
