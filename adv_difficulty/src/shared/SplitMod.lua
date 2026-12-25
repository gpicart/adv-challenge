-- A move's category as the Advance Moves pack has it: Advance Split's
-- answer, or that of an Advance Moves that still is one mod (before 0.2.0,
-- the split was in it).
local SplitMod = {}

SplitMod.IDS = { "adv_split", "adv_moves" }

-- The first of them that says categories.
local function exportsOf(find)
  for _, id in ipairs(type(find) == "function" and SplitMod.IDS or {}) do
    local found = find(id)
    local exports = type(found) == "table" and found.exports
    if exports and type(exports.category) == "function" then return exports end
  end
end

-- `find(id)`: the mod API's mod.find, asked on every call.  Answers
--   category(moveNum)  "physical", "special" or "status"; nil without the
--                      mod, and for a move it does not know
--   on()               whether the split plays
function SplitMod.new(find)
  local self = {}
  function self.category(moveNum)
    local exports = exportsOf(find)
    if not exports then return nil end
    local ok, category = pcall(exports.category, moveNum)
    return ok and category or nil
  end
  function self.on()
    local exports = exportsOf(find)
    return exports ~= nil and type(exports.enabled) == "function" and exports.enabled() == true
  end
  return self
end

return SplitMod
