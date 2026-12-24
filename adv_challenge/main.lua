-- Advance Challenge: a better trainer AI, level scaling and the Hard and
-- Ultra difficulties for the Gen 3 games (docs/dev/challenge-plan.md).
--
--   * the six options (TRAINER AI, DIFFICULTY, LEVEL SCALING, WILD
--     SCALING, SCALE FROM, LEVEL CAP) on a CHALLENGE page of the game's OPTIONS
--     screen (src/OptionsPage.lua), their values kept per save in the
--     mod's save bucket (src/Settings.lua);
--   * LEVEL SCALING raises a ROM trainer's team where the engine builds it
--     and evolves it on the way (src/Scaling.lua, src/TrainerLevels.lua),
--     before the difficulty works on it;
--   * on HARD and ULTRA a boss's team then takes its written rows and
--     extras (src/Teams.lua, src/teams/) and is trained (src/Difficulty.lua:
--     EVs, IVs, natures) by src/BossStep.lua;
--   * WILD SCALING raises wild Pokemon where the engine starts the battle
--     (src/WildLevels.lua);
--   * TRAINER AI: the game's own AI scripts raised per trainer
--     (src/AiFlags.lua), and the port's script commands that read the
--     battle wrong fixed so the scripts' own rules fire (src/TurnCount.lua,
--     src/ScriptFixes.lua); on SHARP,
--     switches under threat and a better pick after a knock-out
--     (src/Switches.lua), no wasted heal (src/Heals.lua), and screens and
--     stat drops judged by the moves (src/Screens.lua);
--   * LEVEL CAP stops battle EXP and Rare Candies at the next leader's
--     ace (src/LevelCap.lua).
-- Who is a boss: src/Bosses.lua.
--
-- Other mods read the options through
-- `mod.find("adv_challenge").exports.option(key)`.
return function(mod)
  local src = mod.path:gsub("[/\\]", ".") .. ".src."
  local Settings = require(src .. "Settings")
  local OptionsPage = require(src .. "OptionsPage")
  local Bosses = require(src .. "Bosses")
  local Scaling = require(src .. "Scaling")
  local TrainerLevels = require(src .. "TrainerLevels")
  local BossStep = require(src .. "BossStep")
  local Teams = require(src .. "Teams")
  -- The bosses' written teams, one table for each (src/teams/).
  for _, name in ipairs({ "emerald", "rs", "frlg" }) do
    Teams.register(name, require(src .. "teams." .. name))
  end
  local WildLevels = require(src .. "WildLevels")
  local AiFlags = require(src .. "AiFlags")
  local TurnCount = require(src .. "TurnCount")
  local ScriptFixes = require(src .. "ScriptFixes")
  local Switches = require(src .. "Switches")
  local Heals = require(src .. "Heals")
  local Screens = require(src .. "Screens")
  Switches.Heals = Heals
  local function option(key) return Settings.get(mod.save, key) end
  local LevelCap = require(src .. "LevelCap")

  -- The engine's page table: only there on a Gen 3 boot.
  local ok, Rows = pcall(require, "src.ui.game3.option_rows")
  if ok then OptionsPage.install(Rows, Settings) end

  -- The battle AI: only there on a Gen 3 boot.
  local okAi, Ai = pcall(require, "src.core.game3.battle.ai")
  local okProfile, BattleProfile = pcall(require, "src.core.game3.battle.profile")
  if okAi and okProfile then AiFlags.install(Ai, BattleProfile, option) end
  local okCmds, AiCmds = pcall(require, "src.core.game3.battle.ai_cmds")
  if okCmds then
    TurnCount.install(AiCmds)
    ScriptFixes.install(AiCmds)
  end
  local okEngine, Engine = pcall(require, "src.core.game3.battle.engine")
  local function sharpFor(st)
    return AiFlags.level(option) == "sharp" and AiFlags.eligible(st)
  end
  if okEngine and okAi then Switches.install(mod.hooks, Engine, sharpFor) end

  -- Move categories at battle time: Advance Moves' (its split, its new
  -- moves and types) when it is there, else the type's.
  local function advMoves()
    local found = type(mod.find) == "function" and mod.find("adv_moves")
    return type(found) == "table" and found.exports or nil
  end
  local function splitOn()
    local ex = advMoves()
    return ex ~= nil and type(ex.enabled) == "function" and ex.enabled() == true
  end
  local function category(moveNum)
    local ex = advMoves()
    if ex and type(ex.category) == "function" then
      local okCat, cat = pcall(ex.category, moveNum)
      if okCat and cat then return cat end
    end
    local okMoves, Moves = pcall(require, "src.core.game3.battle.moves")
    if not okMoves then return nil end
    local okRow, m = pcall(Moves.get, moveNum)
    if not okRow or not m or (tonumber(m.power) or 0) == 0 then return "status" end
    local Types = require("src.core.game3.battle.types")
    return Types.isPhysical(m.type) and "physical" or "special"
  end
  local okReg, ModBattle = pcall(require, "src.core.game3.battle.mod_registries")
  if okReg then
    Screens.install(ModBattle, sharpFor, Screens.env(category, splitOn, Switches.threatMoves))
  end

  mod.hooks:wrap("ui.options.rows", function(next, game, rows)
    rows = next(game, rows)
    if type(rows) ~= "table" then return rows end
    return OptionsPage.append(rows, Settings, mod.save, {
      levelCap = function()
        local okC, cap = pcall(LevelCap.current, Settings.get(mod.save, "levelCap") == "on")
        return okC and cap and ("LV " .. cap) or nil
      end,
    })
  end)

  -- The game's boss list, built once its constants are known.
  local bossesOf = {}
  local function bosses()
    local Constants = require("src.core.game3.constants")
    local session = require("src.core.game3.runtime").getSession()
    local key = Constants.gameKey(Constants.versionOf(session))
    bossesOf[key] = bossesOf[key] or Bosses.new(Constants.of(key))
    return bossesOf[key]
  end

  -- A ROM trainer's team, built where the engine builds it
  -- (Trainers.foeFromId, wrapped once by src/TrainerLevels.lua): API 3's
  -- `trainer.party` records take no new move, EV, IV or personality on
  -- Gen 3, the engine's own rows do.  In this order:
  --   (1) LEVEL SCALING raises the ROM's team (levels, evolutions, moves
  --       on the way);
  --   (2) the difficulty replaces or fills a boss's team at those levels
  --       and trains it.
  local data
  local function gameData()
    if not data and ok then data = require(src .. "GameData").new(mod.find) end
    return data
  end

  local function buildTeam(foe)
    TrainerLevels.apply(foe, {
      mode = Settings.get(mod.save, "levelScaling"),
      scaleFrom = Settings.get(mod.save, "scaleFrom"),
      bosses = bosses(),
      Scaling = Scaling,
    })
    local b = bosses()
    BossStep.onFoe(foe, foe.trainerId, {
      difficulty = Settings.get(mod.save, "difficulty"),
      isBoss = function(id, classId) return b:isBoss(id, classId) end,
      untouched = function(id) return b:untouched(id) end,
      data = gameData(),
    }, require("src.mods.Gen3Compat"))
  end
  local okT, Trainers = pcall(require, "src.core.game3.scripting.trainers")
  if okT then TrainerLevels.install(Trainers, buildTeam) end

  -- WILD SCALING: every wild battle, where the engine starts it
  -- (BattleBridge.startWild, wrapped once by src/WildLevels.lua).
  local wildData
  local function wildOptions()
    wildData = wildData or TrainerLevels.speciesData()
    return {
      on = Settings.get(mod.save, "wildScaling") == "on",
      scaleFrom = Settings.get(mod.save, "scaleFrom"),
      data = wildData,
      Scaling = Scaling,
      TrainerLevels = TrainerLevels,
    }
  end
  local okB, BattleBridge = pcall(require, "src.core.game3.battle_bridge")
  if okB then WildLevels.install(BattleBridge, wildOptions) end

  -- LEVEL CAP: battle EXP and Rare Candies stop at the next leader's ace
  -- (src/LevelCap.lua wraps the engine's EXP and Rare Candy once).
  if okB then
    LevelCap.install(function() return Settings.get(mod.save, "levelCap") == "on" end)
  end

  local exports = mod.exports or {}
  mod.exports = exports
  exports.Settings = Settings
  exports.option = option
  exports.options = function() return Settings.all(mod.save) end
  exports.setOption = function(key, value) Settings.set(mod.save, key, value) end
  exports.Scaling = Scaling
  exports.bosses = bosses
  exports.Difficulty = require(src .. "Difficulty")
  exports.Teams = Teams
  exports.Legal = require(src .. "Legal")
  -- The game's data as the difficulty reads it (nil off a Gen 3 boot).
  exports.gameData = gameData
  exports.WildLevels = WildLevels
  exports.wildOptions = wildOptions
  -- The TRAINER AI level that plays (HARD and ULTRA play SHARP), and what
  -- the last trainer battle got: { level, rom, flags, trainerId }.
  exports.aiLevel = function() return AiFlags.level(option) end
  exports.lastAiFlags = function() return AiFlags.last end
  -- SHARP's switch counters ({ threat, notouch, replaced, changed }).
  exports.switchStats = function() return Switches.stats end
  exports.resetSwitchStats = Switches.resetStats
  exports.healStats = function() return Heals.stats end
  exports.screenStats = function() return Screens.stats end
  exports.resetAiStats = function()
    Switches.resetStats()
    Heals.resetStats()
    Screens.resetStats()
  end
  exports.LevelCap = LevelCap
  exports.levelCap = function() return LevelCap.current(Settings.get(mod.save, "levelCap") == "on") end
end
