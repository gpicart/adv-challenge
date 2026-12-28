-- LEVEL CAP's rules (src/LevelCap.lua, its pure part): run from the
-- repository's root with luajit adv_exp/tests/level_cap_test.lua.
package.path = "./?.lua;" .. package.path
local LevelCap = require("adv_exp.src.LevelCap")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- Emerald's aces as read from the ROM (2026-12-24).
local aces = { 15, 19, 24, 29, 31, 33, 42, 46, 58 }
check(LevelCap.capFor(0, false, aces) == 15, "no badge: Roxanne's Nosepass, 15")
check(LevelCap.capFor(7, false, aces) == 46, "7 badges: Juan's Kingdra, 46")
check(LevelCap.capFor(8, false, aces) == 58, "8 badges: the champion's ace for the whole League")
check(LevelCap.capFor(12, false, aces) == 58, "more than 8 reads 8")
check(LevelCap.capFor(8, true, aces) == nil, "champion beaten: no cap")
check(LevelCap.capFor(3, false, nil) == nil, "no tables: no cap")

-- Two regions: the badges of both count.
do
  local KANTO = { 14, 21, 24, 29, 43, 43, 47, 50, 63 }
  local function over(hoenn, kanto, hoennWon, kantoWon, inKanto)
    local h = { badges = hoenn, league = hoennWon or false, aces = aces }
    local k = { badges = kanto, league = kantoWon or false, aces = KANTO }
    return LevelCap.capOver(inKanto and { k, h } or { h, k })
  end
  check(over(0, 0) == 15 and over(0, 0, false, false, true) == 14, "no badge: the first leader of where you are")
  check(over(3, 0) == 29 and over(7, 0) == 46, "one region: its own leaders")
  check(over(2, 2) == 43, "badges of both: the count's highest ace")
  check(over(8, 0) == 58 and over(8, 0, false, false, true) == 63, "8 badges: the champion")
  check(over(8, 0, true, false, true) == 63 + 4, "in Kanto after Hoenn's champion: 67, not Brock's 14")
  local last = 0
  for kanto = 0, 8 do
    local cap = over(8, kanto, true, false, true)
    check(cap > last and cap <= 100, "each badge gives more: " .. cap)
    last = cap
  end
  check(last == 100, "all 16 and one champion: 100")
  check(over(8, 8) == 63 + math.floor(37 * 8 / 9), "16 badges and no champion")
  check(over(8, 8, true, true) == nil, "both champions: no cap")
  check(LevelCap.capOver({ { badges = 9, league = false } }) == nil, "no tables: no cap")

  local JOHTO = { 14, 19, 23, 28, 33, 37, 40, 45, 58 }
  check(LevelCap.aces({ id = "johto", aces = JOHTO }) == JOHTO, "a region read from no game says its own aces")
  local function three(johto, kanto, hoenn, champions)
    return LevelCap.capOver({ { badges = johto, league = champions > 0, aces = JOHTO },
      { badges = kanto, league = champions > 1, aces = KANTO },
      { badges = hoenn, league = champions > 2, aces = aces } })
  end
  check(three(0, 0, 0, 0) == 14 and three(3, 0, 0, 0) == 28 and three(8, 0, 0, 0) == 58, "three regions: Johto first")
  check(three(8, 8, 8, 2) == 100 and three(8, 8, 8, 3) == nil, "100 before the last champion, then none")
  check(three(8, 8, 0, 2) < 100, "two regions are not all of them")
end

-- A medium-fast table: level n needs n^3.
local function cube(lv) return lv * lv * lv end
check(LevelCap.allowed(500, 10, 1000, nil, cube) == 500, "no cap: all of it")
check(LevelCap.allowed(500, 15, cube(15), 15, cube) == 0, "at the cap: nothing")
check(LevelCap.allowed(500, 20, cube(20), 15, cube) == 0, "past the cap (traded in): nothing")
check(LevelCap.allowed(500, 14, cube(15) - 100, 15, cube) == 100, "up to the cap's first point")
check(LevelCap.allowed(50, 14, cube(15) - 100, 15, cube) == 50, "below the room: all of it")
check(LevelCap.allowed(5000, 10, 1000, 15, cube) == cube(15) - 1000, "several levels at once stop at the cap")
check(LevelCap.allowed(5000, 14, nil, 15, cube) == cube(15) - cube(14), "no exp: the level's first point")

check(LevelCap.aceOf({ { level = 12 }, { level = 15 }, { level = 12 } }) == 15, "ace = highest level")
check(LevelCap.aceOf({}) == nil, "empty team: nil")

-- The tables name 8 leaders and a champion for every game key.
for _, key in ipairs({ "emerald", "ruby", "firered" }) do
  check(#LevelCap.LEADERS[key] == 8 and #LevelCap.CHAMPION[key] >= 1, key .. ": 8 leaders and a champion")
end

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
