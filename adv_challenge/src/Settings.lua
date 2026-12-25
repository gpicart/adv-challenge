-- The ten Challenge options (docs/dev/challenge-plan.md, "The mod").
--
-- Each one is kept per save, in the mod's save bucket (`mod.save`), so every
-- playthrough has its own difficulty.  The values are plain strings; an
-- unknown or missing value reads as the option's default, so an old or
-- edited save never breaks a battle.
--
-- Pure Lua: no engine module.  `store` is anything with
-- `get(self, key, default)` and `set(self, key, value)` (mod.save).
local Settings = {}

-- In the order the CHALLENGE page shows them.  `values` pairs a stored
-- value with the label the page shows; the first is the default unless
-- `default` names another.
Settings.ROWS = {
  { key = "trainerAi", label = "TRAINER AI", default = "improved",
    values = { { "game", "GAME" }, { "improved", "IMPROVED" }, { "sharp", "SHARP" } } },
  { key = "difficulty", label = "DIFFICULTY",
    values = { { "normal", "NORMAL" }, { "hard", "HARD" }, { "ultra", "ULTRA" } } },
  { key = "trainerDex", label = "TRAINER DEX",
    values = { { "regional", "REGIONAL" }, { "national", "NATIONAL" } } },
  { key = "levelScaling", label = "LEVEL SCALING",
    values = { { "off", "OFF" }, { "bosses", "BOSSES" }, { "all", "ALL" } } },
  { key = "wildScaling", label = "WILD SCALING",
    values = { { "off", "OFF" }, { "on", "ON" } } },
  { key = "scaleFrom", label = "SCALE FROM",
    values = { { "party", "PARTY" }, { "boxes", "PARTY+BOX" } } },
  { key = "levelCap", label = "LEVEL CAP",
    values = { { "off", "OFF" }, { "on", "ON" } } },
  { key = "expShare", label = "EXP SHARE",
    values = { { "game", "GAME" }, { "gen6", "GEN 6" }, { "reduced", "REDUCED" } } },
  { key = "expRate", label = "EXP RATE",
    values = { { "100", "100%" }, { "75", "75%" }, { "50", "50%" }, { "25", "25%" } } },
  { key = "rematch", label = "REMATCH",
    values = { { "off", "OFF" }, { "trainers", "TRAINERS" }, { "all", "ALL" } } },
}

-- The save bucket's keys are prefixed, so later parts of the mod can keep
-- their own state in the same bucket without a clash.
Settings.PREFIX = "option."

local byKey = {}
for _, row in ipairs(Settings.ROWS) do
  row.default = row.default or row.values[1][1]
  byKey[row.key] = row
end
Settings.byKey = byKey

local function indexOf(row, value)
  for i, pair in ipairs(row.values) do
    if pair[1] == value then return i end
  end
  return nil
end

-- The option's value as the mod reads it: always one of its values.
function Settings.get(store, key)
  local row = assert(byKey[key], "no Challenge option " .. tostring(key))
  local value = store and store:get(Settings.PREFIX .. key, nil)
  if indexOf(row, value) then return value end
  return row.default
end

function Settings.set(store, key, value)
  local row = assert(byKey[key], "no Challenge option " .. tostring(key))
  assert(indexOf(row, value), "no value " .. tostring(value) .. " for " .. key)
  store:set(Settings.PREFIX .. key, value)
end

function Settings.label(store, key)
  local row = byKey[key]
  return row.values[indexOf(row, Settings.get(store, key))][2]
end

-- LEFT (dir -1) and RIGHT (dir 1) on a row: the values go round.
function Settings.step(store, key, dir)
  local row = byKey[key]
  local n = #row.values
  local i = indexOf(row, Settings.get(store, key))
  local nextIndex = ((i - 1 + ((dir and dir < 0) and -1 or 1)) % n) + 1
  Settings.set(store, key, row.values[nextIndex][1])
  return true
end

-- Every option's value, for the other parts of the mod and the debug.
function Settings.all(store)
  local out = {}
  for _, row in ipairs(Settings.ROWS) do out[row.key] = Settings.get(store, row.key) end
  return out
end

return Settings
