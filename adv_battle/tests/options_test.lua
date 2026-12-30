-- The ADVANCE BATTLE page against the engine's own OPTIONS row table: run
-- from the repository's root with luajit adv_battle/tests/options_test.lua.
local ENGINE = os.getenv("ENGINE") or ".upstream"
package.path = "./?.lua;" .. ENGINE .. "/?.lua;" .. ENGINE .. "/?/init.lua;" .. package.path
local OptionsPage = require("shared.OptionsPage")
local Kit = require("shared.tests.kit")
local t = Kit.new()

local Options = require("adv_battle.src.Options")
local ours = require("shared.Settings").new(Options)
ours.page = Options.page
local challenge = require("shared.tests.mods").settings("adv_exp")

-- The engine's table, new for each order the mods can load in.
local function order(...)
  package.loaded["src.ui.game3.option_rows"] = nil
  local Rows = require("src.ui.game3.option_rows")
  for _, settings in ipairs({ ... }) do t.check(OptionsPage.install(Rows, settings), "installed") end
  local text = table.concat(Rows.ORDER, ","):match("group%.battle[^,]*,[^,]*,?[^,]*")
  return text, Rows
end
local both = "group.battle,group.adv_challenge,group.adv_battle"
t.check(order(ours, challenge) == both, "below CHALLENGE, loading first")
local text, Rows = order(challenge, ours)
t.check(text == both, "and loading last: " .. text)
t.check(order(ours):find("group.battle,group.adv_battle", 1, true) == 1, "alone, below BATTLE OPTIONS")

local store = Kit.bucket()
local list = OptionsPage.append(OptionsPage.append({}, challenge, store), ours, store)
local opened
for _, page in ipairs(Rows.group(list, function(title, rows) opened = { title = title, rows = rows } end)) do
  if page.id == Options.page.id then page.activate({}) end
end
t.check(opened and opened.title == "ADVANCE BATTLE", "A opens ADVANCE BATTLE")
local labels = {}
for i, row in ipairs(opened and opened.rows or {}) do labels[i] = row.label .. " " .. row.value() end
t.check(table.concat(labels, ",") == "BATTLE HUD ON,LAST BALL ON,CATCH CHANCE ON,CRITICAL CATCH ON,"
  .. "EFFECTIVENESS KNOWN,IDLE ANIMS ON", table.concat(labels, ","))
opened.rows[1].step(nil, 1)
t.check(ours.get(store, "hud") == "off" and ours.get(store, "lastBall") == "on", "RIGHT turns off that one alone")

ours.byKey.idle.shown = function() return false end
local ids = {}
for _, row in ipairs(OptionsPage.append({}, ours, store)) do ids[#ids + 1] = row.id end
t.check(#ids == 5 and not table.concat(ids, ","):find("idle", 1, true), "no IDLE ANIMS where the game has none")
t.finish()
