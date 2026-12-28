-- The CHALLENGE page against the engine's own OPTIONS row table
-- (.upstream/src/ui/game3/option_rows.lua): run from the repository's root
-- with luajit shared/tests/options_page_test.lua.
local ENGINE = os.getenv("ENGINE") or ".upstream"
package.path = "./?.lua;" .. ENGINE .. "/?.lua;" .. ENGINE .. "/?/init.lua;" .. package.path
local Mods = require("shared.tests.mods")
local OptionsPage = require("shared.OptionsPage")
local Rows = require("src.ui.game3.option_rows")

local Kit = require("shared.tests.kit")
local t = Kit.new()
local check, bucket = t.check, Kit.bucket

local mods = {}
for i, id in ipairs(Mods.IDS) do mods[i] = Mods.settings(id) end
local Settings = mods[1]

local groupsBefore, orderBefore = #Rows.GROUPS, #Rows.ORDER
for i, own in ipairs(mods) do check(OptionsPage.install(Rows, own), Mods.IDS[i] .. " in the page") end
check(OptionsPage.install(Rows, Settings), "installing twice is fine")
check(#Rows.GROUPS == groupsBefore + 1, "one page for all")
check(#Rows.GROUPS[#Rows.GROUPS].members == 11, "eleven rows, none twice")
check(#Rows.ORDER == orderBefore + 1, "one ORDER entry added")
local battle, ours
for i, id in ipairs(Rows.ORDER) do
  if id == "group.battle" then battle = i end
  if id == OptionsPage.GROUP_ID then ours = i end
end
check(battle ~= nil and ours == battle + 1, "CHALLENGE right after BATTLE OPTIONS")
check(OptionsPage.install({}, Settings) == false, "no engine table: nothing installed")

-- The engine groups a row list the way both screens do: the eleven rows go
-- under one CHALLENGE row that opens their page.
local store = bucket()
local rows = {
  { id = "battleScene", label = "BATTLE SCENE" },
  { id = "battleStyle", label = "BATTLE STYLE" },
  { id = "buttonMode", label = "BUTTON MODE" },
}
for _, own in ipairs(mods) do OptionsPage.append(rows, own, store) end
check(#rows == 14, "eleven rows appended")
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
check(page and page.value() == "11 OPTIONS", "CHALLENGE shows 11 OPTIONS")
if page then page.activate({}) end
check(opened and opened.title == "CHALLENGE", "A opens the CHALLENGE page")
local labels = {}
for i, row in ipairs(opened and opened.members or {}) do labels[i] = row.label end
check(table.concat(labels, ",") ==
  "TRAINER AI,DIFFICULTY,TRAINER DEX,LEVEL SCALING,WILD SCALING,SCALE FROM,"
  .. "LEVEL CAP,EXP SHARE,EXP RATE,CATCH EXP,REMATCH",
  "the eleven rows in the page's order: " .. table.concat(labels, ","))

-- One mod alone: the page has its rows only.
local alone = Rows.group(OptionsPage.append({}, Settings, store), function() end)
check(#alone == 1 and alone[1].value() == "4 OPTIONS", "Advance Exp alone: four rows")

-- A row of the page reads and steps the save bucket.
local difficulty = opened and opened.members[2]
check(difficulty and difficulty.label == "DIFFICULTY", "second row is DIFFICULTY")
check(difficulty and difficulty.value() == "NORMAL", "DIFFICULTY shows NORMAL")
if difficulty then difficulty.step(nil, 1) end
check(difficulty and difficulty.value() == "HARD", "RIGHT shows HARD")
check(store.data["option.difficulty"] == "hard", "and the save bucket holds hard")

-- Text after a value: LEVEL CAP's "LV 15", only when answered.
local capped = OptionsPage.append({}, Settings, store, function(key) return key == "levelCap" and "LV 15" or nil end)
local capRow
for _, row in ipairs(capped) do if row.id == OptionsPage.rowId("levelCap") then capRow = row end end
check(capRow and capRow.value() == "OFF LV 15", "extra text after the value: " .. tostring(capRow and capRow.value()))
capped = OptionsPage.append({}, Settings, store, function() return nil end)
for _, row in ipairs(capped) do if row.id == OptionsPage.rowId("levelCap") then capRow = row end end
check(capRow.value() == "OFF", "no extra text: the value alone")

t.finish()
