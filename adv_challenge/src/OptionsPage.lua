-- The CHALLENGE page of the game's OPTIONS screen.
--
-- The rows go in through the `ui.options.rows` hook.  Both Gen 3 OPTIONS
-- screens (Ruby/Sapphire/Emerald and FireRed/LeafGreen) gather rows into
-- pages from one table, src/ui/game3/option_rows.lua `GROUPS` (and `ORDER`
-- for where a page's row sits); no hook adds a page, so the mod adds its
-- own entry there (permission engine_internals).  The CHALLENGE row sits
-- right after BATTLE OPTIONS.
local OptionsPage = {}

OptionsPage.GROUP_ID = "group.adv_challenge"
OptionsPage.LABEL = "CHALLENGE"
OptionsPage.AFTER = "group.battle"
OptionsPage.ROW_PREFIX = "adv_challenge."

function OptionsPage.rowId(key)
  return OptionsPage.ROW_PREFIX .. key
end

-- Adds the page to the engine's table once.  `Rows` is the engine module
-- (passed in so the tests can hand a copy).  Returns true when it is there.
function OptionsPage.install(Rows, Settings)
  if type(Rows) ~= "table" or type(Rows.GROUPS) ~= "table" or type(Rows.ORDER) ~= "table" then
    return false
  end
  for _, g in ipairs(Rows.GROUPS) do
    if g.id == OptionsPage.GROUP_ID then return true end
  end
  local members = {}
  for _, row in ipairs(Settings.ROWS) do members[#members + 1] = OptionsPage.rowId(row.key) end
  Rows.GROUPS[#Rows.GROUPS + 1] = { id = OptionsPage.GROUP_ID, label = OptionsPage.LABEL, members = members }
  local at = #Rows.ORDER + 1
  for i, id in ipairs(Rows.ORDER) do
    if id == OptionsPage.AFTER then at = i + 1 end
  end
  table.insert(Rows.ORDER, at, OptionsPage.GROUP_ID)
  return true
end

-- The rows, appended to the list the hook is given.  `store` is the mod's
-- save bucket (mod.save); `extra[key]`, when given, answers text shown
-- after a row's value (LEVEL CAP's "LV 15").
function OptionsPage.append(rows, Settings, store, extra)
  for _, row in ipairs(Settings.ROWS) do
    local key = row.key
    rows[#rows + 1] = {
      id = OptionsPage.rowId(key),
      label = row.label,
      value = function()
        local text = Settings.label(store, key)
        local more = extra and extra[key] and extra[key]()
        return more and (text .. " " .. more) or text
      end,
      step = function(_, dir) return Settings.step(store, key, dir) end,
    }
  end
  return rows
end

return OptionsPage
