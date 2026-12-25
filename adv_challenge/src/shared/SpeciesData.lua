-- The game's species, as src/shared/Evolution.lua reads them.
local SpeciesData = {}

local function engine(name)
  return require("src.core.game3." .. name)
end

-- The game's species, as Evolution reads them (built once per session of
-- data: the species tables do not change while the game runs).
function SpeciesData.new()
  local Pokemon = engine("pokemon")
  local list
  return {
    evolutions = function(species)
      local out = {}
      for _, evo in ipairs(Pokemon.evolutions(species) or {}) do
        out[#out + 1] = {
          method = tonumber(evo.method or evo[1]) or 0,
          param = tonumber(evo.param or evo[2]) or 0,
          into = tonumber(evo.target or evo[3]) or 0,
        }
      end
      return out
    end,
    name = function(species) return Pokemon.keyName(species) end,
    id = function(name) return Pokemon.speciesFromName(name) end,
    species = function()
      if not list then
        list = {}
        for sp = 1, 1023 do
          local ok, key = pcall(Pokemon.keyName, sp)
          if ok and key then list[#list + 1] = sp end
        end
      end
      return list
    end,
  }
end

-- Tyrogue's stats at a level, with the row's own IVs and personality.
function SpeciesData.stats(species, level, row)
  local Pokemon = engine("pokemon")
  if not Pokemon.calcStats then return nil end
  local ok, s = pcall(Pokemon.calcStats, species, level, row.ivs, row.evs, row.personality)
  if not ok or type(s) ~= "table" then return nil end
  return { attack = s.attack or s.atk, defense = s.defense or s.def }
end

return SpeciesData
