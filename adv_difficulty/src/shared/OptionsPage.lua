-- The CHALLENGE page of the game's OPTIONS screen, one for all the mods of
-- the pack: each adds its rows to it, and they show in the same order
-- whichever are installed and whichever loads first.
--
-- The rows go in through the `ui.options.rows` hook.  The Gen 3 OPTIONS
-- screens gather rows into pages from one table, src/ui/game3/option_rows.lua
-- `GROUPS` (and `ORDER` for where a page's row sits); no hook adds a page,
-- so the first mod to load adds the entry there (permission engine_internals).
-- The page's row sits right after BATTLE OPTIONS.
--
-- A mod outside the pack has a page of its own: its Settings carry
-- `page = { id, label, prefix, after }`, `after` naming the rows its page goes
-- below, those of them that are there.
local OptionsPage = {}

OptionsPage.GROUP_ID = "group.adv_challenge"
OptionsPage.LABEL = "CHALLENGE"
OptionsPage.AFTER = { "group.battle" }
OptionsPage.ROW_PREFIX = "adv_challenge."

local CHALLENGE = { id = OptionsPage.GROUP_ID, label = OptionsPage.LABEL, prefix = OptionsPage.ROW_PREFIX,
  after = OptionsPage.AFTER }

local function pageFor(Settings) return Settings.page or CHALLENGE end

function OptionsPage.rowId(key, page)
  return (page or CHALLENGE).prefix .. key
end

-- Where the page's row goes in ORDER: below every one of `after`, else last.
local function placeIn(order, after)
  local place
  for i, id in ipairs(order) do
    for _, other in ipairs(after) do
      if id == other then place = i + 1 end
    end
  end
  return place or #order + 1
end

-- The page's entry in the engine's table, made the first time.
local function groupOf(Rows, page)
  for _, group in ipairs(Rows.GROUPS) do
    if group.id == page.id then return group end
  end
  local group = { id = page.id, label = page.label, members = {} }
  Rows.GROUPS[#Rows.GROUPS + 1] = group
  table.insert(Rows.ORDER, placeIn(Rows.ORDER, page.after), page.id)
  return group
end

-- Puts the mod's rows in the page.  `Rows` is the engine module (passed in so
-- the tests can hand a copy).  Returns true when they are there.
function OptionsPage.install(Rows, Settings)
  if type(Rows) ~= "table" or type(Rows.GROUPS) ~= "table" or type(Rows.ORDER) ~= "table" then
    return false
  end
  local page = pageFor(Settings)
  local members, there = groupOf(Rows, page).members, {}
  for _, id in ipairs(members) do there[id] = true end
  for _, row in ipairs(Settings.ROWS) do
    local id = OptionsPage.rowId(row.key, page)
    if not there[id] then members[#members + 1] = id end
  end
  return true
end

-- Before the first row of the page that goes after it, else last.
local function insert(rows, row)
  for i, other in ipairs(rows) do
    local place = other.advChallengePlace
    if place and place > row.advChallengePlace then return table.insert(rows, i, row) end
  end
  rows[#rows + 1] = row
end

-- One option as the screen shows it.
local function lineOf(row, Settings, store, extra)
  local key = row.key
  return {
    id = OptionsPage.rowId(key, Settings.page),
    label = row.label,
    advChallengePlace = row.place,
    value = function()
      local text, more = Settings.label(store, key), extra and extra(key)
      return more and (text .. " " .. more) or text
    end,
    step = function(_, dir) return Settings.step(store, key, dir) end,
  }
end

-- The mod's rows, put in the list the hook is given.  `store` is the mod's
-- save bucket (mod.save); `extra(key)`, when given, answers text shown after
-- a row's value (LEVEL CAP's "LV 15"), or nil.  A row with a `shown()` is left
-- out while that answers false: an option the game being played has no use for.
function OptionsPage.append(rows, Settings, store, extra)
  for _, row in ipairs(Settings.ROWS) do
    if not row.shown or row.shown() then insert(rows, lineOf(row, Settings, store, extra)) end
  end
  return rows
end

-- Both, for `mod`.  `Rows` may be nil, off a Gen 3 boot.
function OptionsPage.add(mod, Rows, Settings, extra)
  if Rows then OptionsPage.install(Rows, Settings) end
  mod.hooks:wrap("ui.options.rows", function(next, game, rows)
    rows = next(game, rows)
    if type(rows) ~= "table" then return rows end
    return OptionsPage.append(rows, Settings, mod.save, extra)
  end)
end

return OptionsPage
