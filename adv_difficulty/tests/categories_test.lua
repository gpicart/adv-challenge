-- Move categories at battle time (src/Categories.lua): run from the
-- repository's root with luajit adv_difficulty/tests/categories_test.lua.
package.path = "./?.lua;" .. package.path
local Categories = require("adv_difficulty.src.Categories")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- The engine's tables, as small as the module reads them.
local MOVES = {
  [1] = { power = 40, type = 0 },
  [2] = { power = 95, type = 11 },
  [3] = { power = 0, type = 0 },
}
package.loaded["src.core.game3.battle.moves"] = { get = function(num) return MOVES[num] or error("no move") end }
package.loaded["src.core.game3.battle.types"] = { isPhysical = function(t) return t < 9 end }

local function findOf(exports)
  return function(id) return id == "adv_moves" and { exports = exports } or nil end
end

local alone = Categories.new(function() return nil end)
check(alone.of(1) == "physical", "by type: physical")
check(alone.of(2) == "special", "by type: special")
check(alone.of(3) == "status", "no power: status")
check(alone.of(99) == "status", "an unknown move: status")
check(alone.splitOn() == false, "no Advance Moves: no split")
check(Categories.new(nil).of(1) == "physical", "no mod.find: by type")

local on = Categories.new(findOf({
  enabled = function() return true end,
  category = function(num) if num == 99 then error("unknown") end return num == 1 and "special" or nil end,
}))
check(on.splitOn() == true, "Advance Moves' split on")
check(on.of(1) == "special", "Advance Moves' answer wins")
check(on.of(2) == "special", "no answer from it: by type")
check(on.of(99) == "status", "an error in it: by type")
check(Categories.new(findOf({ enabled = function() return false end })).splitOn() == false, "split off")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
