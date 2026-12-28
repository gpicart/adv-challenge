-- CATCH EXP's rules (src/CatchExp.lua, its pure part): run from the
-- repository's root with luajit adv_exp/tests/catch_exp_test.lua.
package.path = "./?.lua;" .. package.path
local CatchExp = require("adv_exp.src.CatchExp")
local t = require("shared.tests.kit").new()
local check = t.check

check(CatchExp.pays(true, { wild = true }), "a wild battle pays")
check(not CatchExp.pays(false, { wild = true }), "OFF: nothing")
check(not CatchExp.pays(true, { wild = true, safari = true }), "the Safari Zone pays nothing")
check(not CatchExp.pays(true, { safariState = { balls = 30 } }), "nor by its count of balls")
check(not CatchExp.pays(true, nil), "no battle: nothing")

local function closing(changes)
  local battle = { _phase = "ending", _pendingEnd = "catch", _leveledUp = { [2] = true } }
  for key, value in pairs(changes or {}) do battle[key] = value end
  return CatchExp.isClosing(battle)
end
check(closing(), "a catch that made somebody grow")
check(not closing({ _leveledUp = {} }), "nobody grew")
check(not closing({ _pendingEnd = "win" }), "a win evolves by itself")
check(not closing({ _phase = "catch_nickname_prompt" }), "not before the name")
check(not closing({ _headless = true }), "not in a battle without a screen")
check(not CatchExp.isClosing({ _phase = "ending", _pendingEnd = "catch" }), "no list of who grew")

t.finish()
