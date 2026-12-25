-- The options and their save bucket (src/Settings.lua): run from the
-- repository's root with luajit adv_challenge/tests/settings_test.lua.
package.path = "./?.lua;" .. package.path
local Settings = require("adv_challenge.src.Settings")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- A save bucket as mod.save gives it.
local function bucket()
  local data = {}
  return {
    data = data,
    get = function(_, key, default) local v = data[key]; if v == nil then return default end; return v end,
    set = function(_, key, value) data[key] = value end,
  }
end

-- The ten rows, in the page's order, with the plan's labels.
local labels = {}
for _, row in ipairs(Settings.ROWS) do labels[#labels + 1] = row.label end
check(table.concat(labels, ",") ==
  "TRAINER AI,DIFFICULTY,TRAINER DEX,LEVEL SCALING,WILD SCALING,SCALE FROM,LEVEL CAP,EXP SHARE,EXP RATE,REMATCH",
  "rows in order: " .. table.concat(labels, ","))

-- Defaults: IMPROVED, and the rest as the ROM plays.
local s = bucket()
local all = Settings.all(s)
check(all.trainerAi == "improved", "TRAINER AI defaults to IMPROVED")
check(all.difficulty == "normal", "DIFFICULTY defaults to NORMAL")
check(all.trainerDex == "regional", "TRAINER DEX defaults to REGIONAL")
check(all.levelScaling == "off", "LEVEL SCALING defaults to OFF")
check(all.levelCap == "off", "LEVEL CAP defaults to OFF")
check(all.expShare == "game", "EXP SHARE defaults to GAME")
check(all.expRate == "100", "EXP RATE defaults to 100%")
check(all.rematch == "off", "REMATCH defaults to OFF")
check(all.wildScaling == "off", "WILD SCALING defaults to OFF")
check(all.scaleFrom == "party", "SCALE FROM defaults to PARTY")
check(next(s.data) == nil, "reading never writes the save")
check(Settings.label(s, "trainerAi") == "IMPROVED", "label of the default")

-- Every label fits the value column of both OPTIONS screens (9 characters,
-- PARTY+BOX being the longest).
for _, row in ipairs(Settings.ROWS) do
  check(#row.label <= 13, row.key .. " label fits")
  for _, pair in ipairs(row.values) do check(#pair[2] <= 9, row.key .. " value " .. pair[2] .. " fits") end
end

-- RIGHT and LEFT go round.
Settings.step(s, "difficulty", 1)
check(Settings.get(s, "difficulty") == "hard", "RIGHT: NORMAL -> HARD")
Settings.step(s, "difficulty", 1)
check(Settings.get(s, "difficulty") == "ultra", "RIGHT: HARD -> ULTRA")
Settings.step(s, "difficulty", 1)
check(Settings.get(s, "difficulty") == "normal", "RIGHT: ULTRA -> NORMAL")
Settings.step(s, "difficulty", -1)
check(Settings.get(s, "difficulty") == "ultra", "LEFT: NORMAL -> ULTRA")
Settings.step(s, "wildScaling", -1)
check(Settings.get(s, "wildScaling") == "on", "two values: LEFT turns WILD SCALING on")
Settings.step(s, "scaleFrom", 1)
check(Settings.label(s, "scaleFrom") == "PARTY+BOX", "SCALE FROM shows PARTY+BOX")

-- Stored under the prefix, as plain strings.
check(s.data["option.difficulty"] == "ultra", "stored under option.difficulty")
check(s.data["option.scaleFrom"] == "boxes", "stored under option.scaleFrom")

-- A value the mod does not know reads as the default.
local bad = bucket()
bad.data["option.difficulty"] = "nightmare"
bad.data["option.trainerAi"] = 7
check(Settings.get(bad, "difficulty") == "normal", "unknown DIFFICULTY reads NORMAL")
check(Settings.get(bad, "trainerAi") == "improved", "a number reads as the default")
Settings.step(bad, "difficulty", 1)
check(Settings.get(bad, "difficulty") == "hard", "stepping from an unknown value starts at the default")

-- No bucket (no game yet) reads defaults.
check(Settings.get(nil, "levelScaling") == "off", "no save: defaults")

-- Wrong keys and values are refused.
check(not pcall(Settings.get, s, "nope"), "unknown key refused")
check(not pcall(Settings.set, s, "difficulty", "nightmare"), "unknown value refused")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
