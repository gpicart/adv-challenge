-- A personality with a nature (shared/Personality.lua): run from the
-- repository's root with luajit shared/tests/personality_test.lua.
package.path = "./?.lua;" .. package.path
local withNature = require("shared.Personality").withNature

local t = require("shared.tests.kit").new()
local check = t.check

-- The personality: nature set, low byte kept.
for nature = 0, 24 do
  local p = withNature(0x12345688, nature)
  if p % 25 ~= nature or p % 256 ~= 0x88 then check(false, "personality for nature " .. nature) end
end
check(withNature(0xFFFFFF88, 3) % 25 == 3, "wraps at 2^32")
local skipped = withNature(0x88, 0x88 % 25, function(p) return p == 0x88 end)
check(skipped ~= 0x88 and skipped % 25 == 0x88 % 25, "avoid skips a step")

local withSlot = withNature(0x1088, 3, nil, 1)
check(withSlot % 2 == 1 and withSlot % 25 == 3 and withSlot % 256 == 0x89, "ability slot 1: low bit set, nature kept")
check(withNature(0x1089, 3, nil, 1) % 256 == 0x89, "slot already right: low byte kept")
check(withNature(0x1089, 3, nil, 0) % 256 == 0x88, "slot 0: low bit cleared")

t.finish()
