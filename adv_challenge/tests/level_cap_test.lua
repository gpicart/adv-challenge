-- LEVEL CAP's rules (src/LevelCap.lua, its pure part): run from the
-- repository's root with luajit adv_challenge/tests/level_cap_test.lua.
package.path = "./?.lua;" .. package.path
local LevelCap = require("adv_challenge.src.LevelCap")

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
