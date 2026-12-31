-- Advance Difficulty: a better trainer AI and the Hard and Ultra
-- difficulties for the Gen 3 games.  One of the mods of the Advance Challenge
-- pack (docs/dev/split-plan.md); it needs none of the others.
--
--   * its options (src/Options.lua) on the CHALLENGE page of the game's
--     OPTIONS screen (src/shared/OptionsPage.lua), their values kept per
--     save in the mod's save bucket (src/shared/Settings.lua);
--   * on HARD and ULTRA a boss's team takes its written rows and
--     extras (src/Teams.lua, src/teams/) and is trained (src/Difficulty.lua:
--     EVs, IVs, natures) by src/BossStep.lua, and its bag gets healing items
--     (src/BossBag.lua); the row of balls before the battle counts the team
--     it brings (src/BallTray.lua); the other trainers', from the
--     first badge, by src/OrdinaryStep.lua (evolutions, one more where a map
--     has little, moves, items, EVs).  With Advance Items bosses have abilities
--     of the later games (src/BossAbilities.lua).  TRAINER DEX on NATIONAL gives both
--     Pokemon of every region (src/National.lua, src/Foreign.lua);
--   * TRAINER AI: the game's own AI scripts raised per trainer
--     (src/AiFlags.lua), and the port's script commands that read the
--     battle wrong fixed so the scripts' own rules fire (src/TurnCount.lua,
--     src/ScriptFixes.lua), and the foe's choice made before the player's
--     item works, not after (src/TurnChoice.lua); on IMPROVED and SHARP, no
--     move that would do nothing now (src/Spent.lua), nor one that the
--     ability in front makes bad, once seen (src/FoeAbilities.lua), no
--     set-up that is not worth its turn (src/SetUps.lua), the knock-out
--     first (src/Finish.lua), and adv_moves' new moves judged
--     (src/NewMovesAi.lua), in double battles for each of the player's two
--     (src/DoubleChoice.lua) and the player's ally too, on SHARP as a team
--     (src/Teamwork.lua); a move at several that an ability absorbs no
--     longer stops the battle (src/SpreadAbsorb.lua); on SHARP,
--     switches under threat and a better pick after a knock-out
--     (src/Switches.lua), no wasted heal (src/Heals.lua), and screens and
--     stat drops judged by the moves (src/Screens.lua).
-- Who is a boss: src/shared/Bosses.lua.  A move's category: src/Categories.lua.
-- With Advance Scaling the teams are worked on at the levels it gives
-- (src/shared/FoeSteps.lua).
--
-- Other mods read the options through
-- `mod.find("adv_difficulty").exports.option(key)`.

local MODULES = {
  "BossStep", "BossAbilities", "AceAbility", "Difficulty", "Side", "ModernItems", "BossItems", "BossBag", "BallTray",
  "Teams", "NewMoves", "Known", "Upgrade",
  "Legal", "AiFlags", "TurnCount", "TurnChoice", "ScriptFixes", "Field", "Sides", "Switches", "Heals",
  "Screens", "Weather", "Spent", "FoeAbilities", "SetUps", "NewMovesAi", "OwnAbilities", "Finish", "DoubleChoice",
  "Teamwork", "SpreadAbsorb", "Categories",
  "Sets", "Extras", "OrdinaryItems", "GruntStep", "OrdinaryStep", "Zones", "National", "Foreign", "Late",
}
local SHARED = { "Engine", "OptionsPage", "Bosses", "Evolution", "SpeciesData", "GameData", "SplitMod", "FoeSteps",
  "Regions" }
-- The bosses' written teams, one table for each (src/teams/).
local TEAM_TABLES = { "emerald", "rs", "frlg", "johto", "rocket" }
-- And the GRUNTS', into the table of their region.
local GRUNT_TABLES = { "emerald", "rs", "frlg", "johto" }

-- The mod's own modules by name; `src` is the folder as `require` takes it.
local function loadModules(src)
  local m = {}
  for _, name in ipairs(MODULES) do m[name] = require(src .. name) end
  m.Settings = require(src .. "shared.Settings").new(require(src .. "Options"))
  for _, name in ipairs(SHARED) do m[name] = require(src .. "shared." .. name) end
  for _, name in ipairs(TEAM_TABLES) do m.Teams.register(name, require(src .. "teams." .. name)) end
  m.grunts = {}
  for _, name in ipairs(GRUNT_TABLES) do
    m.grunts[name] = require(src .. "teams.grunts_" .. name)
    m.Teams.register(name, m.grunts[name])
  end
  m.Switches.Heals, m.Switches.Field, m.Switches.Sides = m.Heals, m.Field, m.Sides
  return m
end

-- One of the engine's modules, nil when it is not there (off a Gen 3 boot).
local engine

-- What the steps below share: `mod`, the modules `m`, the engine's OPTIONS
-- page table `optionRows` (only there on a Gen 3 boot) and `option(key)`.
local function newApp(mod)
  local m = loadModules(mod.path:gsub("[/\\]", ".") .. ".src.")
  engine = m.Engine.module
  local app = { mod = mod, m = m, optionRows = engine("ui.game3.option_rows") }
  function app.option(key) return m.Settings.get(mod.save, key) end
  return app
end

-- The rules over the scripts' scores, in the order they are asked, and the
-- choice in a double battle.  `plays.raised(st)`: does the battle play
-- IMPROVED or SHARP?  `plays.sharp(st)`: SHARP?
local function installRules(app, ModBattle, Ai, Engine, plays)
  local mod, m = app.mod, app.m
  m.Spent.install(ModBattle, plays.raised, m.Spent.env(m.Switches.note, m.Switches.shownMoves, m.Sides))
  local categories = m.Categories.new(m.SplitMod.new(mod.find))
  m.Screens.install(ModBattle, plays.sharp,
    m.Screens.env(categories.of, categories.splitOn, m.Switches.threatMoves))
  local weatherEnv = m.Weather.env(m.Switches, m.Sides)
  local abilitiesEnv = m.FoeAbilities.env(weatherEnv, m.SetUps.RISES, m.Switches)
  m.FoeAbilities.install(ModBattle, plays.raised, abilitiesEnv)
  m.SetUps.install(ModBattle, plays.raised, weatherEnv)
  m.Weather.install(ModBattle, plays.sharp, weatherEnv)
  local newMovesEnv = m.NewMovesAi.env(weatherEnv)
  m.NewMovesAi.install(ModBattle, plays.raised, newMovesEnv)
  local finishEnv = m.Finish.env(newMovesEnv, m.NewMovesAi)
  m.OwnAbilities.install(ModBattle, plays.raised, m.OwnAbilities.env(finishEnv))
  m.Finish.install(ModBattle, plays.raised, finishEnv) -- the last word
  if not Ai then return end
  local team = m.DoubleChoice.teams(m.Teamwork, m.Teamwork.env(m.Finish, finishEnv), plays.sharp,
    m.DoubleChoice.playerChose)
  m.DoubleChoice.install(Ai, plays.raised, m.DoubleChoice.env(Ai, ModBattle, weatherEnv, team, m.Sides))
  if Engine then m.FoeAbilities.hide(Ai, Engine, plays.raised, abilitiesEnv) end -- around all of them
end

-- TRAINER AI: the scripts' flags and fixes at every level, the moves that
-- would do nothing and the knock-out on IMPROVED and SHARP, SHARP's switches,
-- heals, screens and weather.
local function installAi(app)
  local mod, m = app.mod, app.m
  local Ai, BattleProfile = engine("core.game3.battle.ai"), engine("core.game3.battle.profile")
  if Ai and BattleProfile then m.AiFlags.install(Ai, BattleProfile, app.option) end
  local AiCmds = engine("core.game3.battle.ai_cmds")
  if AiCmds then
    m.TurnCount.install(AiCmds)
    m.ScriptFixes.install(AiCmds)
  end
  m.TurnChoice.install(m.Engine.parts({
    Battle = "core.game3.battle.init", BattleItems = "core.game3.battle.items",
    Commands = "core.game3.battle.commands", State = "core.game3.battle.state",
  }))
  local function sharpFor(st)
    return m.AiFlags.level(app.option) == "sharp" and m.AiFlags.eligible(st)
  end
  local function raisedFor(st)
    return m.AiFlags.level(app.option) ~= "game" and m.AiFlags.eligible(st)
  end
  local Engine = engine("core.game3.battle.engine")
  m.SpreadAbsorb.install(Engine)
  if Engine and Ai then m.Switches.install(mod.hooks, Engine, Ai, sharpFor) end
  local ModBattle = engine("core.game3.battle.mod_registries")
  if ModBattle then installRules(app, ModBattle, Ai, Engine, { raised = raisedFor, sharp = sharpFor }) end
end

-- app.zones(region): where the trainers of a region (a row of
-- src/shared/Regions.lua, nil without any) stand and what they use
-- (src/Zones.lua), built once each, the first time HARD or ULTRA needs it.
local function addZones(app)
  local m, zonesOf = app.m, {}
  local function build(region)
    local bosses = app.bosses()
    return m.Zones.new({
      data = app.gameData(), game = region and region.game or app.gameData().game(),
      G3 = require("src.mods.Gen3Compat"),
      Extras = m.Extras, Evolution = m.Evolution, SpeciesData = m.SpeciesData,
      seed = m.Evolution.trainerSeed,
      ordinary = function(id, row)
        return (not region or region.ownTrainer(id) ~= nil)
          and not bosses:isBoss(id, row.class) and not bosses:untouched(id)
      end,
    })
  end
  function app.zones(region)
    local key = region and region.id or "all"
    if not zonesOf[key] and m.Difficulty.raised(app.option("difficulty")) then zonesOf[key] = build(region) end
    return zonesOf[key]
  end
end

-- The abilities of the later games, from Advance Items: the ones a species can
-- have and giving one to a trainer's row, by name.  Without it, or with a
-- version that does not give them, `data` has neither.
local function addLaterAbilities(app, data)
  local items = app.mod.find("adv_items")
  local abilities = items and items.exports and items.exports.abilities
  if not (abilities and abilities.later and abilities.give) then return end
  local G3 = require("src.mods.Gen3Compat")
  function data.laterAbilities(species) return abilities.later(G3.speciesId(species)) end
  function data.giveAbility(mon, name) return abilities.give(mon, G3.speciesId(mon.species), name) end
end

-- app.bosses(): the game's boss list (src/shared/Bosses.lua).
-- app.gameData(): the game's data as the difficulty reads it, built once
-- (nil off a Gen 3 boot).
local function addGameLookups(app)
  local m, data = app.m, nil
  app.regions = m.Regions.new(app.mod.find)
  app.bosses = m.Bosses.finder(app.regions)
  function app.gameData()
    if not data and app.optionRows then
      data = m.GameData.new(m.SplitMod.new(app.mod.find))
      -- What the teams hold goes by the badges of every region, as the clerk of
      -- Advance Items; with FRESH START on, badges() has only those of one.
      function data.itemBadges() return app.regions:badgeCount() or data.badges() end
      -- The moves of the teams go by the region's badges until the player has
      -- the eight of one: then they carry its TMs, and so do the trainers.  An
      -- ordinary trainer's EVs, IVs and nature go by them too.
      function data.moveBadges()
        local most = app.regions:mostBadges() or 0
        return most >= m.Sets.FREE_BADGES and most or data.badges()
      end
      -- Any region's League, as for what the clerk sells.
      function data.league()
        local won = app.regions:anyLeague()
        if won == nil then return data.gameClear() end
        return won
      end
      addLaterAbilities(app, data)
    end
    return data
  end
  addZones(app)
end

-- Is this the rematch of a leader whose team Advance Scaling wrote?  Then
-- the table's first battle does not go over it.
local function writtenRematch(app, trainerId)
  local scaling = app.mod.find("adv_scaling")
  local exports = scaling and scaling.exports
  return exports and exports.writtenRematch and exports.writtenRematch(trainerId) or false
end

-- Where the trainer is from, for src/BossStep.lua: only with more than one
-- region is it anything but the game being played.  A boss of a region read
-- from no game goes by name in its table (src/teams/johto.lua), and so do that
-- mod's own (src/teams/rocket.lua); an ordinary trainer of it by the `key` that
-- mod says (src/teams/grunts_johto.lua).
local function addRegion(ctx, app, foe)
  local region, romId = app.regions:trainer(foe.trainerId)
  ctx.zones = app.zones(region or app.regions:rows()[1])
  local drawn = not region and app.regions:drawnTrainer(foe.trainerId)
  local isOwn = app.bosses():isOwn(foe.trainerId)
  local Trainers = engine("core.game3.scripting.trainers")
  local rom = Trainers.get(foe.trainerId)
  local Late, was = app.m.Late, rom and rom.party
  ctx.raised, ctx.stale = Late.raised(foe.party, was), Late.stale(foe.party, was)
  ctx.late = Late.is(foe.party, was)
  ctx.lent = rom and Trainers.pack().trainers[rom.id].lent -- what `get` gives has only the game's fields
  if region then
    ctx.game, ctx.romId = region.game, romId
  elseif isOwn then
    ctx.game, ctx.anyDex = "rocket", true
    ctx.romId = app.m.Teams.ownKey(rom.name, rom.party, require("src.mods.Gen3Compat").speciesName)
  elseif drawn then
    ctx.game, ctx.anyDex = drawn.region, true
    ctx.romId = not drawn.boss and drawn.key or rom and app.m.Teams.keyOf(drawn.region, rom.name, rom.party)
  end
end

-- The difficulty's step on a ROM trainer's team (src/shared/FoeSteps.lua),
-- at the levels Advance Scaling gave: it replaces or fills a boss's team,
-- trains it, and fills the boss's bag by its top level; and works on an
-- ordinary trainer's, from the first badge.
local function buildTeam(app, foe)
  local m, bosses = app.m, app.bosses()
  local G3 = require("src.mods.Gen3Compat")
  local ctx = {
    written = writtenRematch(app, foe.trainerId),
    difficulty = app.option("difficulty"),
    national = app.option("trainerDex") == "national",
    isBoss = function(id, classId) return bosses:isBoss(id, classId) end,
    untouched = function(id) return bosses:untouched(id) end,
    keepsBag = function(id) return bosses:keepsBag(id) end,
    staysAs = function(id, species) return bosses:staysAs(id, species) end,
    data = app.gameData(),
    seed = m.Evolution.trainerSeed,
  }
  addRegion(ctx, app, foe)
  m.BossStep.onFoe(foe, foe.trainerId, ctx, G3)
  m.BossBag.onFoe(foe, foe.trainerId, ctx)
  m.OrdinaryStep.onFoe(foe, foe.trainerId, ctx, G3)
end

local function installTeams(app)
  app.m.FoeSteps.install(engine("core.game3.scripting.trainers"), "difficulty",
    function(foe) buildTeam(app, foe) end)
  app.m.BossBag.install(engine("core.game3.battle"))
  app.m.BallTray.install(engine("core.game3.battle.intro_seq"), engine("core.game3.scripting.trainers"))
end

local function exportTeams(exports, app)
  local m = app.m
  exports.bosses = app.bosses
  exports.Difficulty = m.Difficulty
  exports.Side = m.Side
  exports.Teams = m.Teams
  exports.grunts = m.grunts
  exports.BossItems = m.BossItems
  exports.BossAbilities = m.BossAbilities
  exports.AceAbility = m.AceAbility
  exports.BossBag = m.BossBag
  exports.Legal = m.Legal
  exports.gameData = app.gameData
  exports.zones = app.zones
  exports.Extras = m.Extras
  exports.Sets = m.Sets
  exports.NewMoves = m.NewMoves
  exports.Known = m.Known
  exports.National = m.National
end

local function exportAi(exports, app)
  local AiFlags, Switches, Heals, Screens = app.m.AiFlags, app.m.Switches, app.m.Heals, app.m.Screens
  local Weather = app.m.Weather
  -- The TRAINER AI level that plays (HARD and ULTRA play SHARP), and what
  -- the last trainer battle got: { level, rom, flags, trainerId }.
  exports.aiLevel = function() return AiFlags.level(app.option) end
  exports.lastAiFlags = function() return AiFlags.last end
  -- SHARP's switch counters ({ threat, notouch, stuck, replaced,
  -- changed }).
  exports.switchStats = function() return Switches.stats end
  exports.resetSwitchStats = Switches.resetStats
  exports.healStats = function() return Heals.stats end
  exports.screenStats = function() return Screens.stats end
  exports.spentStats = function() return app.m.Spent.stats end
  exports.foeAbilityStats = function() return app.m.FoeAbilities.stats end
  exports.ownAbilityStats = function() return app.m.OwnAbilities.stats end
  exports.setUpStats = function() return app.m.SetUps.stats end
  exports.newMovesStats = function() return app.m.NewMovesAi.stats end
  exports.finishStats = function() return app.m.Finish.stats end
  exports.weatherStats = function() return Weather.stats end
  exports.doubleStats = function() return app.m.DoubleChoice.stats end
  exports.teamStats = function() return app.m.Teamwork.stats end
  -- The last error each rule kept to itself, by module: none in a sound run.
  exports.aiErrors = function()
    local out = {}
    for name, module in pairs(app.m) do out[name] = module.lastError end
    return out
  end
  exports.resetAiStats = function()
    for _, name in ipairs({ "DoubleChoice", "Teamwork", "Switches", "Heals", "Screens", "Weather", "Spent",
      "FoeAbilities", "OwnAbilities", "SetUps", "Finish",
      "NewMovesAi" }) do app.m[name].resetStats() end
  end
end

return function(mod)
  local app = newApp(mod)
  addGameLookups(app)
  app.m.OptionsPage.add(mod, app.optionRows, app.m.Settings)
  installAi(app)
  installTeams(app)
  mod.exports = mod.exports or {}
  app.m.Settings.export(mod.exports, mod.save)
  exportTeams(mod.exports, app)
  exportAi(mod.exports, app)
end
