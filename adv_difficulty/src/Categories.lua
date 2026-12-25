-- Move categories at battle time: Advance Split's when it is there, else
-- the type's, as Gen 3 has it.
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

-- `split`: src/shared/SplitMod.lua's.  Answers
--   of(moveNum)   "physical", "special" or "status"
--   splitOn()     whether Advance Split plays
function Categories.new(split)
  return {
    of = function(moveNum) return split.category(moveNum) or byType(moveNum) end,
    splitOn = split.on,
  }
end

return Categories
