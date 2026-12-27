-- A spread move after an ability absorbs it (src/SpreadAbsorb.lua): run from
-- the repository's root with luajit adv_difficulty/tests/spread_absorb_test.lua.
package.path = "./?.lua;" .. package.path
local SpreadAbsorb = require("adv_difficulty.src.SpreadAbsorb")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- A move's record as the engine builds it: its methods behind it.
local Ctx = { absorbed = function() return "method" end }
local Engine = { resetTargetValues = function(M) M.noEffect = nil end }
check(SpreadAbsorb.install(Engine) and SpreadAbsorb.install(Engine), "installed, once")
local M = setmetatable({ absorbed = true, absorbChecked = true, noEffect = true }, { __index = Ctx })
Engine.resetTargetValues(M)
check(M.noEffect == nil, "the engine's own part runs")
check(type(M.absorbed) == "function" and M:absorbed() == "method", "the next target finds the method again")
check(M.absorbChecked == nil, "and its own ability is looked at")
check(not SpreadAbsorb.install(nil) and not SpreadAbsorb.install({}), "nothing without the engine's function")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
