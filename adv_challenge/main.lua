-- Advance Challenge: a better trainer AI, level scaling and the Hard and
-- Ultra difficulties for the Gen 3 games (docs/dev/challenge-plan.md).
--
--   * the ten options (TRAINER AI, DIFFICULTY, TRAINER DEX, LEVEL SCALING, WILD
--     SCALING, SCALE FROM, LEVEL CAP, EXP SHARE, EXP RATE, REMATCH) on a CHALLENGE
--     page of the game's OPTIONS screen (src/OptionsPage.lua), their values kept per save in the
--     mod's save bucket (src/Settings.lua);
--   * LEVEL SCALING raises a ROM trainer's team where the engine builds it
--     and evolves it on the way (src/Scaling.lua, src/TrainerLevels.lua),
--     before the difficulty works on it;
--   * on HARD and ULTRA a boss's team then takes its written rows and
--     extras (src/Teams.lua, src/teams/) and is trained (src/Difficulty.lua:
--     EVs, IVs, natures) by src/BossStep.lua, and its bag gets healing items
--     (src/BossBag.lua); the other trainers', from the
--     first badge, by src/OrdinaryStep.lua (evolutions, one more where a map
--     has little, moves, items, EVs).  TRAINER DEX on NATIONAL gives both
--     Pokemon of every region (src/National.lua, src/Foreign.lua);
--   * WILD SCALING raises wild Pokemon where the engine starts the battle
--     (src/WildLevels.lua);
--   * TRAINER AI: the game's own AI scripts raised per trainer
--     (src/AiFlags.lua), and the port's script commands that read the
--     battle wrong fixed so the scripts' own rules fire (src/TurnCount.lua,
--     src/ScriptFixes.lua); on IMPROVED and SHARP, no move that would do
--     nothing now (src/Spent.lua) and the knock-out first
--     (src/Finish.lua), and adv_moves' new moves judged
--     (src/NewMovesAi.lua); on SHARP,
--     switches under threat and a better pick after a knock-out
--     (src/Switches.lua), no wasted heal (src/Heals.lua), and screens and
--     stat drops judged by the moves (src/Screens.lua);
--   * LEVEL CAP stops battle EXP and Rare Candies at the next leader's
--     ace (src/LevelCap.lua);
--   * EXP SHARE pays the whole party (src/ExpShare.lua) and EXP RATE a
--     share of what a battle gives (src/ExpRate.lua);
--   * REMATCH lets trainers already beaten fight again when talked to
--     (src/Rematch.lua, src/RematchTalk.lua), and the gym leaders once a
--     day after the champion (src/LeaderRematch.lua).
-- Who is a boss: src/Bosses.lua.  A move's category: src/Categories.lua.
--
-- Other mods read the options through
-- `mod.find("adv_challenge").exports.option(key)`.

local MODULES = {
  "Settings", "OptionsPage", "Bosses", "Scaling", "TrainerLevels", "BossStep", "Difficulty", "BossItems", "BossBag",
  "Teams", "NewMoves", "Known", "Upgrade",
  "Legal", "GameData", "WildLevels", "AiFlags", "TurnCount", "ScriptFixes", "Field", "Switches", "Heals",
  "Screens", "Weather", "Spent", "NewMovesAi", "Finish", "Categories", "LevelCap", "ExpShare",
  "ExpRate",
  "FoeParty", "Sets", "Extras", "OrdinaryItems", "OrdinaryStep", "Zones", "National", "Foreign",
  "Rematch", "RematchTalk", "LeaderRematch",
}
-- The bosses' written teams, one table for each (src/teams/).
local TEAM_TABLES = { "emerald", "rs", "frlg" }

-- The mod's own modules by name; `src` is the folder as `require` takes it.
local function loadModules(src)
  local m = {}
  for _, name in ipairs(MODULES) do m[name] = require(src .. name) end
  for _, name in ipairs(TEAM_TABLES) do m.Teams.register(name, require(src .. "teams." .. name)) end
  m.Switches.Heals, m.Switches.Field = m.Heals, m.Field
  return m
end

-- One of the engine's modules, nil when it is not there (off a Gen 3 boot).
local function engine(name)
  local ok, module = pcall(require, "src." .. name)
  return ok and module or nil
end

-- What the steps below share: `mod`, the modules `m`, the engine's OPTIONS
-- page table `optionRows` (only there on a Gen 3 boot), `option(key)` and
-- `levelCapOn()`.
local function newApp(mod)
  local m = loadModules(mod.path:gsub("[/\\]", ".") .. ".src.")
  local app = { mod = mod, m = m, optionRows = engine("ui.game3.option_rows") }
  function app.option(key) return m.Settings.get(mod.save, key) end
  function app.levelCapOn() return app.option("levelCap") == "on" end
  return app
end

-- The CHALLENGE page and its rows.
local function installOptions(app)
  local mod, m = app.mod, app.m
  if app.optionRows then m.OptionsPage.install(app.optionRows, m.Settings) end
  local extra = {
    levelCap = function()
      local ok, cap = pcall(m.LevelCap.current, app.levelCapOn())
      return ok and cap and ("LV " .. cap) or nil
    end,
  }
  mod.hooks:wrap("ui.options.rows", function(next, game, rows)
    rows = next(game, rows)
    if type(rows) ~= "table" then return rows end
    return m.OptionsPage.append(rows, m.Settings, mod.save, extra)
  end)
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
  local function sharpFor(st)
    return m.AiFlags.level(app.option) == "sharp" and m.AiFlags.eligible(st)
  end
  local function raisedFor(st)
    return m.AiFlags.level(app.option) ~= "game" and m.AiFlags.eligible(st)
  end
  local Engine = engine("core.game3.battle.engine")
  if Engine and Ai then m.Switches.install(mod.hooks, Engine, sharpFor) end
  local ModBattle = engine("core.game3.battle.mod_registries")
  if ModBattle then
    m.Spent.install(ModBattle, raisedFor, m.Spent.env(m.Switches.note, m.Switches.shownMoves))
    local categories = m.Categories.new(mod.find)
    m.Screens.install(ModBattle, sharpFor,
      m.Screens.env(categories.of, categories.splitOn, m.Switches.threatMoves))
    local weatherEnv = m.Weather.env(m.Switches)
    m.Weather.install(ModBattle, sharpFor, weatherEnv)
    local newMovesEnv = m.NewMovesAi.env(weatherEnv)
    m.NewMovesAi.install(ModBattle, raisedFor, newMovesEnv)
    m.Finish.install(ModBattle, raisedFor, m.Finish.env(newMovesEnv, m.NewMovesAi)) -- the last word
  end
end

-- app.zones(): where the trainers stand and what they use
-- (src/Zones.lua), built once, the first time HARD or ULTRA needs it.
local function addZones(app)
  local m, zones = app.m, nil
  function app.zones()
    if zones or not m.Difficulty.raised(app.option("difficulty")) then return zones end
    local bosses = app.bosses()
    zones = m.Zones.new({
      data = app.gameData(), G3 = require("src.mods.Gen3Compat"),
      Extras = m.Extras, Scaling = m.Scaling, TrainerLevels = m.TrainerLevels,
      seed = m.Scaling.trainerSeed,
      ordinary = function(id, row) return not bosses:isBoss(id, row.class) and not bosses:untouched(id) end,
    })
    return zones
  end
end

-- app.bosses(): the game's boss list, built once its constants are known.
-- app.gameData(): the game's data as the difficulty reads it, built once
-- (nil off a Gen 3 boot).
local function addGameLookups(app)
  local m, bossesOf, data = app.m, {}, nil
  function app.bosses()
    local Constants = require("src.core.game3.constants")
    local session = require("src.core.game3.runtime").getSession()
    local key = Constants.gameKey(Constants.versionOf(session))
    bossesOf[key] = bossesOf[key] or m.Bosses.new(Constants.of(key))
    return bossesOf[key]
  end
  function app.gameData()
    if not data and app.optionRows then data = m.GameData.new(app.mod.find) end
    return data
  end
  addZones(app)
end

-- A leader's rematch: their written team, where the ROM has none.
local function writeLeader(app, foe, G3)
  local m, data = app.m, app.gameData()
  if not m.LeaderRematch.written(data.game(), foe.trainerId) then return false end
  m.FoeParty.edit(foe, G3, data.itemId, function(party)
    m.LeaderRematch.write(party, foe.trainerId, data)
  end)
  return true
end

-- A ROM trainer's team, built where the engine builds it
-- (Trainers.foeFromId, wrapped once by src/TrainerLevels.lua): API 3's
-- `trainer.party` records take no new move, EV, IV or personality on
-- Gen 3, the engine's own rows do.  In this order:
--   (0) a leader's rematch without a ROM team gets its written one;
--   (1) LEVEL SCALING raises the team (levels, evolutions, moves on the
--       way); an ordinary trainer's rematch whatever the row says;
--   (2) the difficulty replaces or fills a boss's team at those levels
--       and trains it, and fills the boss's bag by its top level;
--   (3) and works on an ordinary trainer's, from the first badge.
local function buildTeam(app, foe)
  local m, bosses = app.m, app.bosses()
  local G3 = require("src.mods.Gen3Compat")
  local rematch, leader = m.RematchTalk.fighting(foe.trainerId), m.RematchTalk.leader(foe.trainerId)
  local written = leader and writeLeader(app, foe, G3)
  m.TrainerLevels.apply(foe, {
    mode = rematch and not leader and m.Scaling.ALL or app.option("levelScaling"),
    scaleFrom = app.option("scaleFrom"),
    bosses = bosses,
    Scaling = m.Scaling,
  })
  local ctx = {
    written = written,
    difficulty = app.option("difficulty"),
    national = app.option("trainerDex") == "national",
    isBoss = function(id, classId) return bosses:isBoss(id, classId) end,
    untouched = function(id) return bosses:untouched(id) end,
    keepsBag = function(id) return bosses:keepsBag(id) end,
    data = app.gameData(),
    zones = app.zones(),
    seed = m.Scaling.trainerSeed,
  }
  m.BossStep.onFoe(foe, foe.trainerId, ctx, G3)
  m.BossBag.onFoe(foe, foe.trainerId, ctx)
  m.OrdinaryStep.onFoe(foe, foe.trainerId, ctx, G3)
end

local function installTeams(app)
  local Trainers = engine("core.game3.scripting.trainers")
  if Trainers then
    app.m.TrainerLevels.install(Trainers, function(foe) buildTeam(app, foe) end)
  end
  app.m.BossBag.install(engine("core.game3.battle"))
end

-- WILD SCALING: every wild battle, where the engine starts it
-- (BattleBridge.startWild, wrapped once by src/WildLevels.lua).
-- LEVEL CAP: battle EXP and Rare Candies stop at the next leader's ace
-- (src/LevelCap.lua wraps the engine's EXP and Rare Candy once).
local function installWildAndCap(app)
  local m, wildData = app.m, nil
  function app.wildOptions()
    wildData = wildData or m.TrainerLevels.speciesData()
    return {
      on = app.option("wildScaling") == "on",
      scaleFrom = app.option("scaleFrom"),
      data = wildData,
      Scaling = m.Scaling,
      TrainerLevels = m.TrainerLevels,
    }
  end
  local BattleBridge = engine("core.game3.battle_bridge")
  if not BattleBridge then return end
  m.WildLevels.install(BattleBridge, app.wildOptions)
  m.LevelCap.install(app.levelCapOn)
end

-- EXP SHARE and EXP RATE.  `exp.gain` answers what the engine would pay
-- one Pokemon: the rest's half or quarter is taken there, then the rate.
-- LEVEL CAP works after both, where the EXP is added.
local function installExp(app)
  local m = app.m
  if not engine("core.game3.battle.experience") then return end
  m.ExpShare.install(function() return app.option("expShare") end)
  app.mod.hooks:wrap("exp.gain", function(next, ctx)
    local amount = m.ExpRate.cut(next(ctx), m.ExpShare.fraction())
    return m.ExpRate.apply(amount, app.option("expRate"))
  end)
end

-- Has the player beaten the champion?  The flag's number is each game's.
local function championBeaten()
  local session = require("src.core.game3.runtime").getSession()
  local flag = require("src.core.game3.constants").active(session):require("flags", "FLAG_SYS_GAME_CLEAR")
  local store = require("src.core.game3.scripting.space").getStore()
  return require("src.core.game3.scripting.flags").getFlag(store, nil, flag) == true
end

-- REMATCH: a beaten trainer's talk ends in "Battle again?".
local function installRematch(app)
  local Game3 = app.optionRows and engine("core.Game3")
  if not Game3 then return end
  local save, Leaders = app.mod.save, app.m.LeaderRematch
  app.m.RematchTalk.install(app.mod, Game3, {
    value = function() return app.option("rematch") end,
    bosses = app.bosses,
    Rematch = app.m.Rematch,
    leaderReady = function(id) return championBeaten() and not Leaders.done(save, id) end,
    leaderTeam = function(id, teams, beaten) return Leaders.team(app.gameData().game(), id, teams, beaten) end,
    leaderBeaten = function(id) Leaders.won(save, id) end,
  })
end

local function exportOptions(exports, app)
  local mod, Settings = app.mod, app.m.Settings
  exports.Settings = Settings
  exports.option = app.option
  exports.options = function() return Settings.all(mod.save) end
  exports.setOption = function(key, value) Settings.set(mod.save, key, value) end
end

local function exportTeams(exports, app)
  local m = app.m
  exports.Scaling = m.Scaling
  exports.bosses = app.bosses
  exports.Difficulty = m.Difficulty
  exports.Teams = m.Teams
  exports.BossItems = m.BossItems
  exports.BossBag = m.BossBag
  exports.Legal = m.Legal
  exports.gameData = app.gameData
  exports.zones = app.zones
  exports.Extras = m.Extras
  exports.Sets = m.Sets
  exports.NewMoves = m.NewMoves
  exports.Known = m.Known
  exports.National = m.National
  exports.Rematch = m.Rematch
  exports.RematchTalk = m.RematchTalk
  exports.LeaderRematch = m.LeaderRematch
  exports.WildLevels = m.WildLevels
  exports.wildOptions = app.wildOptions
  exports.LevelCap = m.LevelCap
  exports.levelCap = function() return m.LevelCap.current(app.levelCapOn()) end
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
  exports.newMovesStats = function() return app.m.NewMovesAi.stats end
  exports.finishStats = function() return app.m.Finish.stats end
  exports.weatherStats = function() return Weather.stats end
  exports.resetAiStats = function()
    Switches.resetStats()
    Heals.resetStats()
    Screens.resetStats()
    Weather.resetStats()
    app.m.Spent.resetStats()
    app.m.Finish.resetStats()
    app.m.NewMovesAi.resetStats()
  end
end

return function(mod)
  local app = newApp(mod)
  addGameLookups(app)
  installOptions(app)
  installAi(app)
  installTeams(app)
  installWildAndCap(app)
  installExp(app)
  installRematch(app)
  mod.exports = mod.exports or {}
  exportOptions(mod.exports, app)
  exportTeams(mod.exports, app)
  exportAi(mod.exports, app)
end
