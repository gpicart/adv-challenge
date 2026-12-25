-- Every move a boss's Pokemon may have at a fight: by level (its own and
-- the species' it evolved from) up to its level, and by TM, HM, tutor and
-- egg up to the power the badges allow (src/Sets.lua's cap).
--
-- Pure Lua: `env.data` is src/shared/GameData.lua's table (or a test's),
-- `env.badges` the player's badges.
local NewMoves = require((...):gsub("Known$", "NewMoves"))
local Sets = require((...):gsub("Known$", "Sets"))

local Known = {}

-- Is a taught move within what the badges allow?
function Known.allowed(move, env)
  local def = env.data.move(move)
  if not def then return false end
  if NewMoves.IS[move] and env.badges < NewMoves.TAUGHT_BADGES then return false end
  return NewMoves.capPower(move, def.power) <= Sets.cap(env.badges)
end

-- { [move] = true } for a Pokemon ({ species, level }).
function Known.of(mon, env)
  local data, out = env.data, {}
  local function taught(move)
    if Known.allowed(move, env) then out[move] = true end
  end
  local line = { mon.species }
  for _, pre in ipairs(data.preEvolutions(mon.species) or {}) do line[#line + 1] = pre end
  for _, species in ipairs(line) do
    for move in pairs(data.machineMoves(species)) do taught(move) end
    for move in pairs(data.tutorMoves(species)) do taught(move) end
    for _, row in ipairs(data.levelMoves(species)) do
      if row[1] <= mon.level then out[row[2]] = true end
    end
  end
  for _, move in ipairs(data.eggMoves(line[#line])) do taught(move) end
  return out
end

return Known
