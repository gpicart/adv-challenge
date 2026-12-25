-- The options of one of the mods (docs/dev/split-plan.md).
--
-- Each one is kept per save, in the mod's save bucket (`mod.save`), so every
-- playthrough has its own.  The values are plain strings; an unknown or
-- missing value reads as the option's default, so an old or edited save
-- never breaks the game.
--
-- Pure Lua: no engine module.  `store` is anything with
-- `get(self, key, default)` and `set(self, key, value)` (mod.save).
local Shared = {}

-- The save bucket's keys are prefixed, so a mod can keep its own state in the
-- same bucket without a clash.
Shared.PREFIX = "option."

local function indexOf(row, value)
  for i, pair in ipairs(row.values) do
    if pair[1] == value then return i end
  end
  return nil
end

local function rowsByKey(rows)
  local byKey = {}
  for _, row in ipairs(rows) do
    row.default = row.default or row.values[1][1]
    byKey[row.key] = row
  end
  return byKey
end

-- What reads and sets one value.  `row(key)` answers its row or fails.
local function addValues(Settings, row)
  -- The option's value as the mod reads it: always one of its values.
  function Settings.get(store, key)
    local own = row(key)
    local value = store and store:get(Shared.PREFIX .. key, nil)
    if indexOf(own, value) then return value end
    return own.default
  end

  function Settings.set(store, key, value)
    assert(indexOf(row(key), value), "no value " .. tostring(value) .. " for " .. key)
    store:set(Shared.PREFIX .. key, value)
  end

  function Settings.label(store, key)
    local own = row(key)
    return own.values[indexOf(own, Settings.get(store, key))][2]
  end

  -- LEFT (dir -1) and RIGHT (dir 1) on a row: the values go round.
  function Settings.step(store, key, dir)
    local own = row(key)
    local i = indexOf(own, Settings.get(store, key))
    i = (i - 1 + ((dir and dir < 0) and -1 or 1)) % #own.values + 1
    Settings.set(store, key, own.values[i][1])
    return true
  end
end

-- `rows`, in the mod's own order: { key, label, place, values, default }.
-- `place` is where the row goes on the CHALLENGE page, among those of every mod
-- (src/shared/OptionsPage.lua).  `values` pairs a stored value with the label
-- the page shows; the first is the default unless `default` names another.
function Shared.new(rows)
  local Settings = { ROWS = rows, byKey = rowsByKey(rows) }
  addValues(Settings, function(key)
    return assert(Settings.byKey[key], "no option " .. tostring(key))
  end)

  -- Every option's value.
  function Settings.all(store)
    local out = {}
    for _, row in ipairs(rows) do out[row.key] = Settings.get(store, row.key) end
    return out
  end

  -- What other mods and the debug menu read.
  function Settings.export(exports, store)
    exports.Settings = Settings
    exports.option = function(key) return Settings.get(store, key) end
    exports.options = function() return Settings.all(store) end
    exports.setOption = function(key, value) Settings.set(store, key, value) end
  end
  return Settings
end

return Shared
