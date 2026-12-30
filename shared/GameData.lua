-- What the difficulty needs to know about the game being played, read from
-- gen1recomp's Gen 3 modules (permission `engine_internals`).  Only built
-- on a Gen 3 boot.  Species, moves, items and abilities go by the engine's
-- names ("SWAMPERT", "SURF", "LEFTOVERS", "TORRENT"), as
-- Gen3Compat.partyNames gives them.
local GameData = {}

local function canonical(display)
  if type(display) ~= "string" then return nil end
  local s = display:upper()
  s = s:gsub("[%.']", ""):gsub("[%s%-]+", "_")
  s = s:gsub("[^%w_]", ""):gsub("_+", "_"):gsub("^_", ""):gsub("_$", "")
  return s
end

-- The evolutions that are not by level (pret's EVO_* numbers).
GameData.EVOLUTION_KINDS = { "friendship", "friendship", "friendship", [5] = "trade", [6] = "trade",
  [7] = "stone", [15] = "beauty" }

-- Advance Movesets' own: its TMs' item numbers (700 + the TM's number, TM51 to
-- TM99) and its tutors' (from 101).  Without it the engine answers that
-- nobody learns them.
GameData.NEW_TMS = { 751, 799 }
GameData.NEW_TUTORS = { 101, 130 }

GameData.LAST_TYPE = 18   -- Advance Fairy's; hits everyone the same without it

-- Each add* below puts its functions on `data`; `eng` is the engine's
-- modules (engineModules).

local function addGame(data, eng)
  function data.game()
    local ok, row = pcall(eng.Profile.active)
    return ok and row and row.id or nil
  end

  -- The engine counts them: each game's badge flags have their own numbers.
  function data.badges()
    local store = eng.Space.getStore()
    return store and eng.Flags.countBadges(store) or 0
  end

  -- Has the player won the game's League?  The flag's number is each game's.
  function data.gameClear()
    local store = eng.Space.getStore()
    local flag = eng.Flags.forVersion(eng.Profile.active().id).IDS.FLAG_SYS_GAME_CLEAR
    return store ~= nil and eng.Flags.getFlag(store, nil, flag) == true
  end

  function data.random32() return eng.Rng.Random32() end
end

local function addLookups(data, eng)
  local G3, Pokemon, sid = eng.G3, eng.Pokemon, eng.sid

  function data.exists(species)
    local id = sid(species)
    return id ~= nil and id > 0 and Pokemon.stats(id) ~= nil
  end

  function data.base(species)
    local id = sid(species)
    return id and Pokemon.stats(id) or nil
  end

  function data.moveExists(move) return G3.moveId(move) ~= nil end
  -- An item's number.  The engine names number 187 KINGS_ROCK but only finds
  -- it with its apostrophe.
  function data.itemId(item)
    return G3.itemId(item) or (item == "KINGS_ROCK" and G3.itemId("KING'S_ROCK")) or nil
  end
  function data.itemExists(item) return data.itemId(item) ~= nil end
end

local function addCategories(data, eng, split)
  local G3, Pokemon, Types = eng.G3, eng.Pokemon, eng.Types

  -- "physical", "special" or "status": Advance Split's when it is installed
  -- (its own answer follows its SPLIT option), else by the move's type as
  -- Gen 3 has it.
  function data.categoryOf(move)
    local id = G3.moveId(move)
    if not id then return nil end
    local category = split.category(id)
    if category then return category end
    local def = Pokemon.battleMove(id)
    if not def or (tonumber(def.power) or 0) <= 1 then return "status" end
    return Types.isPhysical(def.type) and "physical" or "special"
  end
end

local function addTypes(data, eng)
  local G3, Pokemon, sid = eng.G3, eng.Pokemon, eng.sid
  local names = {}
  for name, id in pairs(eng.Types.ID) do names[id] = name end

  -- A species' types ("GROUND", "ROCK"), and a move's type and power.
  -- A type the games do not have (Advance Fairy's) goes by its number.
  local function typeName(id) return names[tonumber(id)] or ("TYPE_" .. tostring(id)) end

  function data.types(species)
    local out, id = {}, sid(species)
    for _, t in ipairs(id and Pokemon.types(id) or {}) do out[#out + 1] = typeName(t) end
    return out
  end

  -- How many times harder each type hits a species: { ICE = 4, FIRE = 0.5 }.
  function data.weakTo(species)
    local out, id = {}, sid(species)
    local own = id and Pokemon.types(id) or {}
    for kind = 0, GameData.LAST_TYPE do
      out[typeName(kind)] = own[1] and eng.Types.effectiveness(kind, own[1], own[2]) or 1
    end
    return out
  end

  function data.moveType(move)
    local def = Pokemon.battleMove(G3.moveId(move))
    if not def then return nil, 0 end
    return typeName(def.type), tonumber(def.power) or 0
  end

  -- All a set needs of a move (src/Sets.lua), nil for none.
  function data.move(move)
    local def = Pokemon.battleMove(G3.moveId(move))
    if not def then return nil end
    return { type = typeName(def.type), power = tonumber(def.power) or 0,
      accuracy = tonumber(def.accuracy) or 0, effect = tonumber(def.effect) or 0 }
  end
end

local function addLevelMoves(data, eng)
  local G3, Pokemon, sid = eng.G3, eng.Pokemon, eng.sid

  -- A party row's moves as the battle will have them: its own, or the
  -- ROM's level moves at its level.
  function data.moves(mon)
    if type(mon.moves) == "table" and #mon.moves > 0 then return mon.moves end
    local out = {}
    local id = sid(mon.species)
    if id then
      for _, m in ipairs((Pokemon.movesAtLevel(id, mon.level))) do out[#out + 1] = G3.moveName(m) end
    end
    return out
  end

  function data.levelMoves(species)
    local out, id = {}, sid(species)
    for _, e in ipairs(id and Pokemon.learnset(id) or {}) do
      local move = tonumber(e[2] or e.move)
      if move and move > 0 then out[#out + 1] = { tonumber(e[1] or e.level) or 0, G3.moveName(move) } end
    end
    return out
  end

  function data.eggMoves(species)
    local out, id = {}, sid(species)
    for _, move in ipairs(id and Pokemon.eggMoves(id) or {}) do out[#out + 1] = G3.moveName(move) end
    return out
  end
end

local function addEvolutions(data, eng)
  local G3, Pokemon, sid = eng.G3, eng.Pokemon, eng.sid

  function data.evolutions(species)
    local out = {}
    local id = sid(species)
    for _, e in ipairs(id and Pokemon.evolutions(id) or {}) do
      local into = tonumber(e.target)
      if into and into > 0 then out[#out + 1] = G3.speciesName(into) end
    end
    return out
  end

  -- How `from` evolves into `into`: the level, or nil and the kind of
  -- evolution it is.
  function data.evolvesAt(from, into)
    for _, e in ipairs(Pokemon.evolutions(sid(from)) or {}) do
      if tonumber(e.target) == sid(into) then
        local kind = GameData.EVOLUTION_KINDS[e.method]
        return not kind and tonumber(e.param) or nil, kind
      end
    end
  end
end

local function addPreEvolutions(data, eng)
  local G3, Pokemon, sid = eng.G3, eng.Pokemon, eng.sid
  local preCache
  function data.preEvolutions(species)
    if not preCache then
      preCache = {}
      local n = tonumber(Pokemon._manifest and Pokemon._manifest.numSpecies) or 412
      for from = 1, n do
        for _, e in ipairs(Pokemon.evolutions(from) or {}) do
          local into = tonumber(e.target)
          if into and into > 0 and not preCache[into] then preCache[into] = from end
        end
      end
    end
    local out, id = {}, sid(species)
    while id and preCache[id] and #out < 3 do
      id = preCache[id]
      out[#out + 1] = G3.speciesName(id)
    end
    return out
  end
end

local function addTaughtMoves(data, eng)
  local G3, Pokemon, MoveLearn, sid = eng.G3, eng.Pokemon, eng.MoveLearn, eng.sid

  local function add(out, move)
    local name = move and Pokemon.battleMove(move) and G3.moveName(move)
    if name then out[name] = true end
  end

  function data.machineMoves(species)
    local out, id = {}, sid(species)
    if not id then return out end
    for index = 0, 57 do
      if Pokemon.canLearnTmIndex(id, index) then add(out, Pokemon.moveFromTmItem(289 + index)) end
    end
    for item = GameData.NEW_TMS[1], GameData.NEW_TMS[2] do
      if Pokemon.canLearnTmItem(id, item) then add(out, Pokemon.moveFromTmItem(item)) end
    end
    return out
  end

  function data.tutorMoves(species)
    local out, id = {}, sid(species)
    if not id then return out end
    for tutor = 0, MoveLearn.tutorMoveCount() + 3 do
      if MoveLearn.canLearnTutorMove(id, tutor) then add(out, MoveLearn.tutorMove(tutor)) end
    end
    for tutor = GameData.NEW_TUTORS[1], GameData.NEW_TUTORS[2] do
      if MoveLearn.canLearnTutorMove(id, tutor) then add(out, MoveLearn.tutorMove(tutor)) end
    end
    return out
  end
end

local function addAbilities(data, eng)
  local Pokemon, sid = eng.Pokemon, eng.sid

  function data.abilities(species)
    local out, id = {}, sid(species)
    for _, a in ipairs(id and Pokemon.abilities(id) or {}) do
      if tonumber(a) and a > 0 then out[#out + 1] = canonical(Pokemon.abilityName(a)) end
    end
    return out
  end

  -- The slot (0 or 1) of an ability a species has two of, from its name;
  -- nil when it has one ability only or not that one.
  function data.abilitySlot(species, name)
    local id = sid(species)
    local pair = id and Pokemon.abilities(id) or {}
    if not (tonumber(pair[2]) and pair[2] > 0) then return nil end
    for slot = 1, 2 do
      if canonical(Pokemon.abilityName(pair[slot])) == name then return slot - 1 end
    end
    return nil
  end
end

local function addRows(data, eng)
  local Pokemon, sid = eng.Pokemon, eng.sid

  -- Would personality `p` make the row's Pokemon shiny?  Trainers' Pokemon
  -- have no OT id until the battle gives one (Ruby/Sapphire roll it till it
  -- is not shiny), so only a row that has one can be.
  function data.shiny(mon, p)
    if mon.otId == nil then return false end
    return Pokemon.isShiny({ personality = p, otId = mon.otId, otSecretId = mon.otSecretId })
  end

  -- A party row (name-keyed, as Gen3Compat.partyNames gives them) for a
  -- written team row: the template's IVs and personality, the row's
  -- species, moves and item, no EVs (the difficulty trains them, and sets
  -- the written ability's slot in the personality).
  function data.build(row, species, level, template)
    if not data.exists(species) then return nil end
    local mon = {}
    for k, v in pairs(template or {}) do mon[k] = v end
    mon.species, mon.speciesId = species, sid(species)
    mon.level = level
    mon.moves, mon.moveIds = nil, nil
    if type(row.moves) == "table" then
      mon.moves = {}
      for i, m in ipairs(row.moves) do mon.moves[i] = m end
    end
    mon.heldItem, mon.heldItemId = row.item, nil
    mon.ability, mon.abilityId = nil, nil
    mon.evs = { hp = 0, atk = 0, def = 0, spe = 0, spa = 0, spd = 0 }
    mon.nickname = nil
    return mon
  end
end

local function engineModules()
  local G3 = require("src.mods.Gen3Compat")
  return {
    G3 = G3,
    Pokemon = require("src.core.game3.pokemon"),
    Types = require("src.core.game3.battle.types"),
    MoveLearn = require("src.core.game3.move_learn"),
    Profile = require("src.core.game3.profile"),
    Rng = require("src.core.game3.rng"),
    Space = require("src.core.game3.scripting.space"),
    Flags = require("src.core.game3.scripting.flags"),
    sid = function(species) return G3.speciesId(species) end,
  }
end

-- `split`: src/shared/SplitMod.lua's, for the moves' categories.
function GameData.new(split)
  local data, eng = {}, engineModules()
  addGame(data, eng)
  addLookups(data, eng)
  addCategories(data, eng, split)
  addTypes(data, eng)
  addLevelMoves(data, eng)
  addEvolutions(data, eng)
  addPreEvolutions(data, eng)
  addTaughtMoves(data, eng)
  addAbilities(data, eng)
  addRows(data, eng)
  return data
end

return GameData
