-- The ordinary trainers on HARD and ULTRA (src/Extras.lua, src/Sets.lua,
-- src/OrdinaryItems.lua, src/OrdinaryStep.lua): run from the repository's
-- root with luajit adv_difficulty/tests/ordinary_test.lua.
package.path = "./?.lua;" .. package.path
local Extras = require("adv_difficulty.src.Extras")
local Sets = require("adv_difficulty.src.Sets")
local OrdinaryItems = require("adv_difficulty.src.OrdinaryItems")
local OrdinaryStep = require("adv_difficulty.src.OrdinaryStep")
local Difficulty = require("adv_difficulty.src.Difficulty")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- ---------------------------------------------------------------- extras
local function byId(id) return id end
local function map(...)
  local out = {}
  for id, size in ipairs({ ... }) do out[id] = { id = id, size = size } end
  return out
end
local function added(trainers, target)
  local out = {}
  for id in pairs(Extras.chosen(trainers, target, byId)) do out[#out + 1] = id end
  table.sort(out)
  return table.concat(out, " ")
end
check(added(map(1, 1, 1, 1), 1.5) == "1 2", "four with one: two more on HARD")
check(added(map(1, 1, 1, 1), 2) == "1 2 3 4", "and four on ULTRA")
check(added(map(3, 1, 1), 1.5) == "", "a map that reaches it gets none")
check(added(map(2, 1, 1), 1.5) == "2", "who has one goes first")

local TYPES = { ZUBAT = { "POISON", "FLYING" }, GOLBAT = { "POISON", "FLYING" }, GEODUDE = { "ROCK", "GROUND" },
  MACHOP = { "FIGHTING" }, DITTO = { "NORMAL" }, GASTLY = { "GHOST" }, ABRA = { "PSYCHIC" } }
local function use(count, level) return { count = count, level = level } end
local function pick(env)
  env.level, env.seed, env.lines = env.level or 10, env.seed or 0, env.lines or {}
  env.baseOf = function(s) return s == "GOLBAT" and "ZUBAT" or s end
  env.grow = function(s) return s ~= "ABRA" and (s == "ZUBAT" and env.level >= 22 and "GOLBAT" or s) or nil end
  env.types = function(s) return TYPES[s] end
  return Extras.pick(env)
end
local HIKER = { GEODUDE = use(3, 5), ZUBAT = use(1, 5), MACHOP = use(1, 20) }
check(pick({ type = "ROCK", pool = HIKER }) == "GEODUDE", "one the class uses, of its type")
check(pick({ type = "FIRE", pool = HIKER, seed = 2 }) == "GEODUDE" and pick({ type = "FIRE", pool = HIKER, seed = 3 })
  == "ZUBAT", "else any the class uses, the most used more often")
check(pick({ type = "POISON", pool = HIKER, level = 30 }) == "GOLBAT", "grown to the trainer's level")
check(pick({ type = "FIGHTING", pool = { MACHOP = use(1, 20) }, own = "GASTLY" }) == "GASTLY",
  "not one the class uses only later")
check(pick({ type = "ROCK", pool = HIKER, lines = { GEODUDE = true } }) == "ZUBAT", "not of a line the team has")
check(pick({ type = "FIGHTING", gym = true, pool = { MACHOP = use(1, 5), GEODUDE = use(9, 5) } }) == "MACHOP",
  "a gym: always its type")
check(pick({ type = "FLYING", gym = true, pool = { ZUBAT = use(1, 5) } }) == "ZUBAT", "even as its second type")
check(pick({ type = "FIRE", gym = true, pool = HIKER, own = "GEODUDE" }) == "GEODUDE", "and never another")
check(pick({ type = "GHOST", pool = { GASTLY = use(9, 5) }, lines = { GASTLY = true }, own = "GASTLY" }) == "GASTLY",
  "a class with nothing else: a second one")
check(pick({ type = "NORMAL", pool = { DITTO = use(1, 1), ABRA = use(1, 1) }, own = "ZUBAT" }) == "ZUBAT",
  "never a Ditto, nor one without an attack")
check(Extras.mainType({ "NORMAL", "FLYING" }, { NORMAL = 2, FLYING = 6 }) == "FLYING", "the gym's type")

-- ------------------------------------------------------------------ sets
local MOVES = {
  TACKLE = { "NORMAL", 35, 95, 0, "physical" }, BITE = { "DARK", 60, 100, 31, "special" },
  EMBER = { "FIRE", 40, 100, 4, "special" }, FLAMETHROWER = { "FIRE", 95, 100, 4, "special" },
  DIG = { "GROUND", 60, 100, 155, "physical" }, IRON_TAIL = { "STEEL", 100, 75, 69, "physical" },
  WILL_O_WISP = { "FIRE", 0, 75, 167, "status" }, CALM_MIND = { "PSYCHIC", 0, 0, 211, "status" },
  LEER = { "NORMAL", 0, 100, 19, "status" }, ROAR = { "NORMAL", 0, 100, 28, "status" },
  EXPLOSION = { "NORMAL", 250, 100, 7, "physical" }, DOUBLE_TEAM = { "NORMAL", 0, 0, 16, "status" },
  REST = { "PSYCHIC", 0, 0, 37, "status" },
}
local LEARN = {
  VULPIX = { { 1, "EMBER" }, { 5, "LEER" }, { 9, "BITE" }, { 13, "WILL_O_WISP" }, { 40, "FLAMETHROWER" },
    { 1, "TACKLE" }, { 6, "EXPLOSION" }, { 7, "DOUBLE_TEAM" }, { 8, "ROAR" } },
  NINETALES = { { 1, "EMBER" } },
  ABRA = { { 1, "DOUBLE_TEAM" } },
}
local function known(mon)
  return mon.moves or mon.knows or (mon.species == "WURMPLE" and { "DOUBLE_TEAM" }) or { "EMBER", "LEER" }
end
local function env(badges)
  return {
    badges = badges, seed = 1, moves = known,
    levelMoves = function(s) return LEARN[s] end,
    preEvolutions = function(s) return s == "NINETALES" and { "VULPIX" } or {} end,
    machineMoves = function(s)
      return (s == "ABRA" or s == "WURMPLE") and {} or { DIG = true, IRON_TAIL = true, FLAMETHROWER = true,
  CALM_MIND = true }
    end,
    move = function(m)
      local d = MOVES[m]
      return d and { type = d[1], power = d[2], accuracy = d[3], effect = d[4] }
    end,
    moveType = function(m) return MOVES[m][1], MOVES[m][2] end,
    types = function() return { "FIRE" } end,
    base = function() return { hp = 40, atk = 50, def = 40, spe = 65, spa = 80, spd = 65 } end,
    categoryOf = function(m) return MOVES[m][5] end,
  }
end
local function built(species, level, badges)
  return table.concat(Sets.build({ species = species, level = level }, env(badges)) or {}, " ")
end
check(built("VULPIX", 20, 1) == "BITE EMBER WILL_O_WISP TACKLE",
  "one badge: level moves only")
check(built("VULPIX", 20, 2) == "BITE EMBER DIG WILL_O_WISP", "two: one TM")
check(built("VULPIX", 20, 8):find("^FLAMETHROWER BITE"), "eight: any power")
check(built("NINETALES", 45, 1):find("FLAMETHROWER"), "from the species it evolved from")
check(built("ABRA", 10, 1):find("EMBER"), "what it knows counts")
check(Sets.build({ species = "ABRA", level = 10, knows = { "DOUBLE_TEAM" } }, env(8)) == nil,
  "no attack: keeps its own")
local late = built("VULPIX", 30, 8)
check(not late:find("EXPLOSION") and not late:find("DOUBLE_TEAM"), "never those")
check(Sets.cap(4) == 60 and Sets.cap(5) == 80 and Sets.cap(8) == math.huge, "the cap by badges")

-- ----------------------------------------------------------------- items
local function item(mon, badges, seed) return OrdinaryItems.pick(mon, env(badges), seed, {}) end
check(item({ species = "VULPIX", moves = { "EMBER" } }, 1, 1) == "CHARCOAL", "its type's item")
check(item({ species = "VULPIX", moves = { "EMBER" } }, 1, 3) == "ORAN_BERRY", "or a berry")
check(item({ species = "VULPIX", moves = { "EMBER" } }, 4, 3) == "SITRUS_BERRY", "a better one from the fourth badge")
check(item({ species = "VULPIX", moves = { "EMBER" } }, 6, 3) == "LUM_BERRY", "and Lum from the sixth")
check(item({ species = "PIKACHU", moves = { "EMBER" } }, 4, 1) == "LIGHT_BALL", "the species' own")
check(item({ species = "VULPIX", moves = { "REST" } }, 1, 1) == "CHESTO_BERRY", "Rest: a Chesto Berry")

-- ------------------------------------------------------------------ step
local function step(difficulty, badges, party, who, most)
  local e = env(badges)
  local data = {}
  for k, v in pairs(e) do data[k] = v end
  data.badges = function() return badges end
  data.itemBadges = data.badges
  data.moveBadges = function() return most or badges end
  data.game = function() return "emerald" end
  data.random32 = function() return 0x12345679 end
  data.build = function(_, species, level) return { species = species, level = level, evs = {} } end
  local ctx = {
    difficulty = difficulty, data = data, seed = function() return 1 end,
    isBoss = function() return who == "boss" end, untouched = function() return who == "rival" end,
    zones = {
      grow = function(s, level) return s == "VULPIX" and level >= 30 and "NINETALES" or s end,
      baseOf = function(s) return s end, extraFor = function() return "ROUTE" end,
      typesOn = function() return {} end, isGym = function() return false end, inDex = function() return true end,
      usedBy = function() return { WURMPLE = use(9, 1), ABRA = use(1, 1) } end,
      used = function() return {} end,
    },
  }
  return OrdinaryStep.apply(1, 1, party, ctx)
end
local function vulpix(level, moves) return { species = "VULPIX", level = level, moves = moves } end
check(#step("normal", 8, { vulpix(30) }) == 1, "NORMAL: nothing")
check(#step("hard", 0, { vulpix(30) }) == 1, "no badge: nothing")
check(#step("hard", 3, { vulpix(30) }, "boss") == 1 and #step("ultra", 3, { vulpix(30) }, "rival") == 1,
  "not a boss, not the first rival")
local team = step("ultra", 3, { vulpix(30), vulpix(28, { "ROAR" }) })
check(#team == 3 and team[1].species == "ABRA" and team[1].level == 28,
  "one more that has an attack, first, at the lowest level")
check(team[2].species == "NINETALES", "past its level: evolved")
check(#team[2].moves == 4 and table.concat(team[3].moves) == "ROAR", "a set, but the ROM's moves stay")
check(team[2].heldItem and team[2].evs.spa == 252, "an item and its EVs")

local first = step("hard", 0, { vulpix(30), vulpix(20, { "ROAR" }) }, nil, 8)
check(#first == 2 and first[1].species == "VULPIX" and not first[1].heldItem and first[1].moves[1] == "FLAMETHROWER"
  and first[2].moves[1] == "ROAR", "a new region with the eight badges of another: no more Pokemon, any power")

local function trained(badges, mon)
  local got = step("hard", badges, { mon })
  return got[#got]
end
local function ivs(n) return { hp = n, atk = n, def = n, spe = n, spa = n, spd = n } end
local TIMID, MODEST = 10, 15
local function fits(mon) return mon.personality % 25 == TIMID or mon.personality % 25 == MODEST end
check(trained(1, vulpix(20)).ivs.spa == 10 and trained(4, vulpix(20)).ivs.spa == 20
  and trained(6, vulpix(20)).ivs.spa == 31, "IVs grow by the badges, as the EVs do")
local mon = vulpix(20)
mon.ivs, mon.personality = ivs(25), 0xABCDEF01
mon = trained(1, mon)
check(mon.ivs.hp == 27 and mon.iv == nil, "from the ones the game gives it")
check(fits(mon) and mon.personality % 256 == 1, "a nature that fits, its gender and ability as they were")
check(fits(trained(1, vulpix(20))), "and also with a personality left to the battle")

local function abroad(here, difficulty) return step(difficulty, here, { vulpix(20) }, nil, 8) end
for here = 0, 3 do
  for _, difficulty in ipairs({ "hard", "ultra" }) do
    local got = abroad(here, difficulty)
    got = got[#got]
    check(got.evs.spa == 252 and got.ivs.hp == 31 and got.ivs.spe == 31 and fits(got),
      ("eight badges elsewhere, %d here, %s: all the EVs and IVs, a nature that fits"):format(here, difficulty))
  end
end
check(not abroad(0, "normal")[1].evs, "and nothing on NORMAL")

local shares = {}
for badges = 0, 8 do shares[#shares + 1] = Difficulty.ordinaryShare("hard", badges) end
check(table.concat(shares) == "111122333", "HARD's share by badges")
check(Difficulty.ordinaryShare("ultra", 1) == 3 and Difficulty.ordinaryShare("normal", 8) == 0,
  "ULTRA all, NORMAL none")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
