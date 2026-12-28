-- The options and their save bucket (shared/Settings.lua): run from the
-- repository's root with luajit shared/tests/settings_test.lua.
package.path = "./?.lua;" .. package.path
local Mods = require("shared.tests.mods")
local Settings = require("shared.Settings").new(Mods.rows())

local Kit = require("shared.tests.kit")
local t = Kit.new()
local check, bucket = t.check, Kit.bucket

-- The eleven rows, in the page's order, with the plan's labels.
local labels = {}
for i, row in ipairs(Settings.ROWS) do
  labels[i] = row.label
  check(row.place == i, row.key .. " has the place " .. i)
end
check(table.concat(labels, ",") ==
  "TRAINER AI,DIFFICULTY,TRAINER DEX,LEVEL SCALING,WILD SCALING,SCALE FROM,"
  .. "LEVEL CAP,EXP SHARE,EXP RATE,CATCH EXP,REMATCH",
  "rows in order: " .. table.concat(labels, ","))

-- Defaults: IMPROVED, CATCH EXP on, and the rest as the ROM plays.
local s = bucket()
local all = Settings.all(s)
check(all.trainerAi == "improved", "TRAINER AI defaults to IMPROVED")
check(all.difficulty == "normal", "DIFFICULTY defaults to NORMAL")
check(all.trainerDex == "regional", "TRAINER DEX defaults to REGIONAL")
check(all.levelScaling == "off", "LEVEL SCALING defaults to OFF")
check(all.levelCap == "off", "LEVEL CAP defaults to OFF")
check(all.expShare == "game", "EXP SHARE defaults to GAME")
check(all.expRate == "100", "EXP RATE defaults to 100%")
check(all.catchExp == "on", "CATCH EXP defaults to ON")
check(all.rematch == "off", "REMATCH defaults to OFF")
check(all.wildScaling == "off", "WILD SCALING defaults to OFF")
check(all.scaleFrom == "party", "SCALE FROM defaults to PARTY")
check(next(s.data) == nil, "reading never writes the save")
check(Settings.label(s, "trainerAi") == "IMPROVED", "label of the default")

-- Every label fits the value column of both OPTIONS screens (13 characters,
-- GEN 6 REDUCED being the longest: it ends at the edge in FireRed).
for _, row in ipairs(Settings.ROWS) do
  check(#row.label <= 13, row.key .. " label fits")
  for _, pair in ipairs(row.values) do check(#pair[2] <= 13, row.key .. " value " .. pair[2] .. " fits") end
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

-- What another mod reads.
local exports, own = {}, bucket()
Settings.export(exports, own)
exports.setOption("rematch", "all")
check(exports.option("rematch") == "all" and exports.options().rematch == "all" and own.data["option.rematch"] == "all",
  "set and read through the exports")

t.finish()
