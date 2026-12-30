-- Advance Scaling: trainers and wild Pokemon that keep up with the player's
-- levels, and trainers who fight again, for the Gen 3 games.  One of the mods
-- of the Advance Challenge pack (docs/dev/split-plan.md); it needs none of the
-- others.
--
--   * LEVEL SCALING raises a ROM trainer's team where the engine builds it
--     and evolves it on the way (src/Scaling.lua, src/TrainerLevels.lua),
--     before Advance Difficulty works on it (src/shared/FoeSteps.lua);
--   * WILD SCALING raises wild Pokemon where the engine starts the battle
--     (src/WildLevels.lua), or where Vivid Worlds puts them on the map
--     (src/SeenWild.lua);
--   * REMATCH lets trainers already beaten fight again when talked to
--     (src/Rematch.lua, src/RematchTalk.lua), and the gym leaders once a
--     day after the champion (src/LeaderRematch.lua), which A Tale Across
--     the Sea shows on its TODAY (src/LeaderToday.lua).
--
-- Its options are on the CHALLENGE page of OPTIONS.  Other mods read them
-- through `mod.find("adv_scaling").exports.option(key)`;
-- `exports.writtenRematch(trainerId)` says whether the battle being built is
-- a leader's rematch with a team of src/teams/leaders.lua;
-- `exports.rolledSpecies(encounter)` what a wild one that evolved on the map
-- was before, for Advance DexNav's chain; `exports.wildPreview(areas)` what
-- the wild ones of a map's table are in a battle, for its screens.

local MODULES = { "Scaling", "TrainerLevels", "WildLevels", "Rematch", "RematchTalk", "LeaderRematch",
  "LeaderToday", "SeenWild" }
local SHARED = { "Engine", "OptionsPage", "Bosses", "SpeciesData", "GameData", "SplitMod", "FoeParty", "FoeSteps",
  "Regions" }

-- One of the engine's modules, nil when it is not there (off a Gen 3 boot).
local engine

-- The mod's own modules by name; `src` is the folder as `require` takes it.
local function loadModules(src)
  local m = {}
  for _, name in ipairs(MODULES) do m[name] = require(src .. name) end
  for _, name in ipairs(SHARED) do m[name] = require(src .. "shared." .. name) end
  m.Settings = require(src .. "shared.Settings").new(require(src .. "Options"))
  return m
end

-- What the steps below share: `mod`, the modules `m`, the engine's OPTIONS
-- page table `optionRows` (only there on a Gen 3 boot), `option(key)`,
-- `bosses()` (the game's boss list) and `gameData()` (nil off a Gen 3 boot).
local function newApp(mod)
  local m, data = loadModules(mod.path:gsub("[/\\]", ".") .. ".src."), nil
  engine = m.Engine.module
  local regions = m.Regions.new(mod.find)
  local app = { mod = mod, m = m, optionRows = engine("ui.game3.option_rows"), regions = regions,
    bosses = m.Bosses.finder(regions) }
  function app.option(key) return m.Settings.get(mod.save, key) end
  function app.gameData()
    if not data and app.optionRows then data = m.GameData.new(m.SplitMod.new(mod.find)) end
    return data
  end
  return app
end

-- The game a trainer is from and their number in it, for the written teams.
local function romOf(app, trainerId)
  local region, own = app.regions:trainer(trainerId)
  return region and region.game or app.gameData().game(), own
end

-- Is the battle a leader's rematch with a team written here?  Only where
-- the ROM has none.
local function writtenRematch(app, trainerId)
  local m = app.m
  if not m.RematchTalk.leader(trainerId) then return false end
  return m.LeaderRematch.written(romOf(app, trainerId)) ~= nil
end

local function writeLeader(app, foe)
  local m, data = app.m, app.gameData()
  m.FoeParty.edit(foe, require("src.mods.Gen3Compat"), data.itemId, function(party)
    local game, id = romOf(app, foe.trainerId)
    m.LeaderRematch.write(party, game, id, data)
  end)
end

-- A ROM trainer's team: a leader's written rematch, then the levels
-- (evolutions, moves on the way); an ordinary trainer's rematch is raised
-- whatever LEVEL SCALING says.
local function buildTeam(app, foe)
  local m, id = app.m, foe.trainerId
  if writtenRematch(app, id) then writeLeader(app, foe) end
  local ordinaryRematch = m.RematchTalk.fighting(id) and not m.RematchTalk.leader(id)
  m.TrainerLevels.apply(foe, {
    mode = ordinaryRematch and m.Scaling.ALL or app.option("levelScaling"),
    scaleFrom = app.option("scaleFrom"),
    bosses = app.bosses(),
    Scaling = m.Scaling,
  })
end

-- WILD SCALING: every wild battle, where the engine starts it
-- (BattleBridge.startWild, wrapped once by src/WildLevels.lua).
local function installWild(app)
  local m, species = app.m, nil
  function app.wildOptions()
    species = species or m.SpeciesData.new()
    return {
      on = app.option("wildScaling") == "on",
      scaleFrom = app.option("scaleFrom"),
      data = species,
      Scaling = m.Scaling,
      TrainerLevels = m.TrainerLevels,
    }
  end
  -- And Advance Wild's guests, for one that is not in a battle.
  local function mapOptions(mapId)
    local opts, wild = app.wildOptions(), app.mod.find("adv_wild")
    opts.mapId, opts.guestsOf = mapId, wild and wild.exports and wild.exports.guestsOf
    return opts
  end
  app.seen = m.SeenWild.install(app.mod, function(encounter, mapId)
    m.WildLevels.apply(encounter, nil, mapOptions(mapId))
  end)
  function app.wildPreview(areas) return m.WildLevels.preview(areas, mapOptions()) end
  m.WildLevels.install(engine("core.game3.battle_bridge"), app.wildOptions, app.seen.raised)
end

-- Has the player beaten the champion, the leader's region's where there are
-- several?  The flag's number is each game's.
local function championBeaten(app, leaderId)
  local region = app.regions:trainer(leaderId)
  if region then return region.league() end
  local session = require("src.core.game3.runtime").getSession()
  local flag = require("src.core.game3.constants").active(session):require("flags", "FLAG_SYS_GAME_CLEAR")
  local store = require("src.core.game3.scripting.space").getStore()
  return require("src.core.game3.scripting.flags").getFlag(store, nil, flag) == true
end

-- The number of the team a leader brings: a written one goes by their own.
local function leaderTeam(app, id, teams, beaten)
  local Leaders, game, romId = app.m.LeaderRematch, romOf(app, id)
  return Leaders.written(game, romId) and id or Leaders.team(game, romId, teams, beaten)
end

local function familyOf(app, id)
  local region = app.regions:trainer(id)
  return region and region.family
    or engine("core.game3.profile").family(require("src.core.game3.runtime").getSession())
end

-- REMATCH: a beaten trainer's talk ends in "Battle again?".
local function installRematch(app)
  local Game3 = app.optionRows and engine("core.Game3")
  if not Game3 then return end
  local save, Leaders = app.mod.save, app.m.LeaderRematch
  Leaders.follow(app.mod.find)
  app.m.RematchTalk.install(app.mod, Game3, {
    value = function() return app.option("rematch") end,
    familyOf = function(id) return familyOf(app, id) end,
    bosses = app.bosses,
    Rematch = app.m.Rematch,
    leaderReady = function(id) return championBeaten(app, id) and not Leaders.done(save, id) end,
    leaderTeam = function(id, teams, beaten) return leaderTeam(app, id, teams, beaten) end,
    leaderBeaten = function(id) Leaders.won(save, id) end,
  })
end

-- The leaders of the day on A Tale Across the Sea's TODAY.
local function installToday(app)
  app.mod.events:on("game.ready", function()
    local sea = app.mod.find(app.m.Regions.MOD)
    app.m.LeaderToday.addTo(sea and sea.exports, app.mod.save, function() return app.option("rematch") == "all" end)
  end)
end

local function export(exports, app)
  local m = app.m
  m.Settings.export(exports, app.mod.save)
  exports.writtenRematch = function(trainerId) return writtenRematch(app, trainerId) end
  exports.bosses = app.bosses
  for _, name in ipairs(MODULES) do exports[name] = m[name] end
  exports.wildOptions, exports.rolledSpecies = app.wildOptions, app.seen.rolledSpecies
  exports.wildPreview = app.wildPreview
end

return function(mod)
  local app = newApp(mod)
  app.m.OptionsPage.add(mod, app.optionRows, app.m.Settings)
  app.m.FoeSteps.install(engine("core.game3.scripting.trainers"), "scaling",
    function(foe) buildTeam(app, foe) end)
  installWild(app)
  installRematch(app)
  installToday(app)
  mod.exports = mod.exports or {}
  export(mod.exports, app)
end
