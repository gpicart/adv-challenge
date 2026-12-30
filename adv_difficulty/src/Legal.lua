-- Is a boss's written Pokemon one a player could have in that game
-- (docs/dev/challenge-plan.md, "Difficulty")?  Every move must be one the
-- species, or a species it evolved from, learns by level up to its level,
-- by TM or HM, from the game's move tutors, or as an egg move of its
-- line's first species.  Its ability must be one of the species' two, its
-- `later` one of those Advance Items gives the species, when it is there, its
-- nature a nature, its spread legal (src/Difficulty.lua).  A row's `early`
-- is the one move it may know before its level, chosen by hand.
--
-- Pure Lua: what the game knows comes in `data` (src/shared/GameData.lua on a
-- real boot, a hand-made table in the tests):
--   data.exists(species)          is it one of the game's species?
--   data.levelMoves(species)      { { level, move }, ... }
--   data.preEvolutions(species)   the species it evolves from, nearest first
--   data.machineMoves(species)    { [move] = true } by TM and HM
--   data.tutorMoves(species)      { [move] = true } by the game's tutors
--   data.eggMoves(species)        { move, ... }
--   data.moveExists(move), data.itemExists(item)
--   data.abilities(species)       { name, name? }
--   data.laterAbilities(species)  { [name] = true }; nil without Advance Items
-- Species, moves, items and abilities are the engine's names ("SWAMPERT",
-- "SURF", "LEFTOVERS", "TORRENT").
local Difficulty = require((...):gsub("Legal$", "Difficulty"))

local Legal = {}

-- The species and the ones it evolved from, nearest first.
local function line(species, data)
  local out = { species }
  for _, pre in ipairs(data.preEvolutions(species) or {}) do out[#out + 1] = pre end
  return out
end

-- How `species` at `level` can know `move`: "level", "machine", "tutor",
-- "egg", or nil when it cannot.
function Legal.how(species, level, move, data)
  level = tonumber(level) or 100
  local chain = line(species, data)
  for _, sp in ipairs(chain) do
    for _, entry in ipairs(data.levelMoves(sp) or {}) do
      if entry[2] == move and (tonumber(entry[1]) or 0) <= level then return "level" end
    end
  end
  for _, sp in ipairs(chain) do
    if (data.machineMoves(sp) or {})[move] then return "machine" end
  end
  for _, sp in ipairs(chain) do
    if (data.tutorMoves(sp) or {})[move] then return "tutor" end
  end
  for _, m in ipairs(data.eggMoves(chain[#chain]) or {}) do
    if m == move then return "egg" end
  end
  return nil
end

-- The abilities of a written row that its species cannot have.
local function wrongAbilities(row, data)
  local out, own = {}, {}
  for _, name in ipairs(row.ability and data.abilities(row.species) or {}) do own[name] = true end
  if row.ability and not own[row.ability] then out[1] = row.ability end
  local later = row.later and data.laterAbilities and data.laterAbilities(row.species)
  if later and not later[row.later] then out[#out + 1] = row.later end
  return out
end

-- What is wrong with a written row at a level: a list of strings, empty
-- when it is legal.
function Legal.problems(row, level, data)
  local out = {}
  local species = row.species
  if not data.exists(species) then
    out[#out + 1] = "no species " .. tostring(species)
    return out
  end
  local moves = row.moves or {}
  if #moves > 4 then out[#out + 1] = ("%s has %d moves"):format(species, #moves) end
  local seen = {}
  for _, move in ipairs(moves) do
    if seen[move] then out[#out + 1] = ("%s has %s twice"):format(species, move) end
    seen[move] = true
    if not data.moveExists(move) then
      out[#out + 1] = "no move " .. tostring(move)
    elseif move ~= row.early and not Legal.how(species, level, move, data) then
      out[#out + 1] = ("%s cannot learn %s by level %s"):format(species, move, tostring(level))
    end
  end
  if row.item ~= nil and not data.itemExists(row.item) then
    out[#out + 1] = "no item " .. tostring(row.item)
  end
  for _, ability in ipairs(wrongAbilities(row, data)) do
    out[#out + 1] = ("%s cannot have %s"):format(species, tostring(ability))
  end
  if row.nature ~= nil and not Difficulty.natureOf(row.nature) then
    out[#out + 1] = "no nature " .. tostring(row.nature)
  end
  if row.evs ~= nil then
    local p = Difficulty.evProblem(row.evs)
    if p then out[#out + 1] = species .. ": " .. p end
  end
  return out
end

return Legal
