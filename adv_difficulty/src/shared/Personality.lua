-- A Pokemon's personality made to have a nature.
local Personality = {}

local TWO32 = 4294967296

-- A personality with the nature `nature` that keeps `personality`'s low
-- byte (gender, ability slot).  Adding 256 moves the nature by 6 (mod 25),
-- so one of the next 25 steps has it; `avoid(p)` (a shiny check) skips a
-- step.  `slot` (0 or 1, optional) first sets the low bit, the ability
-- slot, moving the low byte by one at most.
function Personality.withNature(personality, nature, avoid, slot)
  personality = math.floor(tonumber(personality) or 0) % TWO32
  if (slot == 0 or slot == 1) and personality % 2 ~= slot then
    personality = personality + ((personality % 2 == 0) and 1 or -1)
  end
  for k = 0, 24 + 25 * 4 do
    local p = (personality + 256 * k) % TWO32
    if p % 25 == nature and not (avoid and avoid(p)) then return p end
  end
  return personality
end

return Personality
