-- The CHALLENGE page against the engine's own OPTIONS row table
-- (.upstream/src/ui/game3/option_rows.lua): run from the repository's root
-- with luajit adv_challenge/tests/options_page_test.lua.
local ENGINE = os.getenv("ENGINE") or ".upstream"
package.path = "./?.lua;" .. ENGINE .. "/?.lua;" .. ENGINE .. "/?/init.lua;" .. package.path
local Settings = require("adv_challenge.src.Settings")
local OptionsPage = require("adv_challenge.src.OptionsPage")
local Rows = require("src.ui.game3.option_rows")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

local function bucket()
  local data = {}
  return {
    data = data,
    get = function(_, key, default) local v = data[key]; if v == nil then return default end; return v end,
    set = function(_, key, value) data[key] = value end,
  }
end

local groupsBefore, orderBefore = #Rows.GROUPS, #Rows.ORDER
check(OptionsPage.install(Rows, Settings), "page installed")
check(OptionsPage.install(Rows, Settings), "installing twice is fine")
check(#Rows.GROUPS == groupsBefore + 1, "one group added")
check(#Rows.ORDER == orderBefore + 1, "one ORDER entry added")
local battle, ours
for i, id in ipairs(Rows.ORDER) do
  if id == "group.battle" then battle = i end
  if id == OptionsPage.GROUP_ID then ours = i end
end
check(battle ~= nil and ours == battle + 1, "CHALLENGE right after BATTLE OPTIONS")
check(OptionsPage.install({}, Settings) == false, "no engine table: nothing installed")

-- The engine groups a row list the way both screens do: the five rows go
-- under one CHALLENGE row that opens their page.
local store = bucket()
local rows = {
  { id = "battleScene", label = "BATTLE SCENE" },
  { id = "battleStyle", label = "BATTLE STYLE" },
  { id = "buttonMode", label = "BUTTON MODE" },
}
OptionsPage.append(rows, Settings, store)
check(#rows == 11, "eight rows appended")
local opened
local view = Rows.group(rows, function(title, members) opened = { title = title, members = members } end)
local ids = {}
for _, row in ipairs(view) do ids[#ids + 1] = row.id end
local list = table.concat(ids, ",")
check(list:find("group.battle,group.adv_challenge", 1, true) ~= nil, "top page: " .. list)
check(list:find("adv_challenge.difficulty", 1, true) == nil, "no loose rows on the top page")
local page
for _, row in ipairs(view) do if row.id == OptionsPage.GROUP_ID then page = row end end
check(page and page.group == true, "CHALLENGE is a page row")
check(page and page.value() == "8 OPTIONS", "CHALLENGE shows 8 OPTIONS")
if page then page.activate({}) end
check(opened and opened.title == "CHALLENGE", "A opens the CHALLENGE page")
check(opened and #opened.members == 8, "the page holds the eight rows")

-- A row of the page reads and steps the save bucket.
local difficulty = opened and opened.members[2]
check(difficulty and difficulty.label == "DIFFICULTY", "second row is DIFFICULTY")
check(difficulty and difficulty.value() == "NORMAL", "DIFFICULTY shows NORMAL")
if difficulty then difficulty.step(nil, 1) end
check(difficulty and difficulty.value() == "HARD", "RIGHT shows HARD")
check(store.data["option.difficulty"] == "hard", "and the save bucket holds hard")

-- Text after a value: LEVEL CAP's "LV 15", only when answered.
local capped = OptionsPage.append({}, Settings, store, { levelCap = function() return "LV 15" end })
local capRow
for _, row in ipairs(capped) do if row.id == OptionsPage.rowId("levelCap") then capRow = row end end
check(capRow and capRow.value() == "OFF LV 15", "extra text after the value: " .. tostring(capRow and capRow.value()))
capped = OptionsPage.append({}, Settings, store, { levelCap = function() return nil end })
for _, row in ipairs(capped) do if row.id == OptionsPage.rowId("levelCap") then capRow = row end end
check(capRow.value() == "OFF", "no extra text: the value alone")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
