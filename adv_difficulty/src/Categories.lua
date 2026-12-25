-- Move categories at battle time: Advance Moves' (its split, its new moves
-- and types) when it is there, else the type's, as Gen 3 has it.
local Categories = {}

-- By the engine's own tables; nil when they are not there.
local function byType(moveNum)
  local okMoves, Moves = pcall(require, "src.core.game3.battle.moves")
  if not okMoves then return nil end
  local okRow, m = pcall(Moves.get, moveNum)
  if not okRow or not m or (tonumber(m.power) or 0) == 0 then return "status" end
  local Types = require("src.core.game3.battle.types")
  return Types.isPhysical(m.type) and "physical" or "special"
end

-- `find(id)`: the mod API's mod.find.  Answers
--   of(moveNum)   "physical", "special" or "status"
--   splitOn()     whether Advance Moves' split plays
function Categories.new(find)
  local function advMoves()
    local found = type(find) == "function" and find("adv_moves")
    return type(found) == "table" and found.exports or nil
  end
  local self = {}
  function self.splitOn()
    local ex = advMoves()
    return ex ~= nil and type(ex.enabled) == "function" and ex.enabled() == true
  end
  function self.of(moveNum)
    local ex = advMoves()
    if ex and type(ex.category) == "function" then
      local ok, category = pcall(ex.category, moveNum)
      if ok and category then return category end
    end
    return byType(moveNum)
  end
  return self
end

return Categories
