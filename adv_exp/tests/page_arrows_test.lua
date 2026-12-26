-- The CHALLENGE page's arrows in FireRed and LeafGreen
-- (adv_exp/src/PageArrows.lua): run from the repository's root with
-- luajit adv_exp/tests/page_arrows_test.lua.
package.path = "./?.lua;" .. package.path
local PageArrows = require("adv_exp.src.PageArrows")
local t = require("shared.tests.kit").new()

local at
local menu = { open = true, _pages = { { title = "OPTION" }, { title = "CHALLENGE" } } }
local chrome = { drawArrow = function(_, x, y) at = x .. "," .. y; return true end }
PageArrows.install(menu, chrome, "CHALLENGE")
t.check(chrome.drawArrow("down", 208, 136) == true and at == "120,136", "between the names and the values")
menu._pages[2].title = "AUDIO"
chrome.drawArrow("down", 208, 136)
t.check(at == "208,136", "another page keeps its own")
menu._pages[2].title, menu.open = "CHALLENGE", false
chrome.drawArrow("up", 208, 56)
t.check(at == "208,56", "and so does another screen")
t.finish()
