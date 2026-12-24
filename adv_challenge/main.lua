-- Advance Challenge: a better trainer AI, level scaling and the Hard and
-- Ultra difficulties for the Gen 3 games (docs/dev/challenge-plan.md).
--
--   * the five options (TRAINER AI, DIFFICULTY, LEVEL SCALING, WILD
--     SCALING, SCALE FROM) on a CHALLENGE page of the game's OPTIONS
--     screen (src/OptionsPage.lua), their values kept per save in the
--     mod's save bucket (src/Settings.lua);
--   * LEVEL SCALING raises a ROM trainer's team where the engine builds it
--     and evolves it on the way (src/Scaling.lua, src/TrainerLevels.lua),
--     before the difficulty works on it;
--   * on HARD and ULTRA a boss's team then takes its written rows and
--     extras (src/Teams.lua, src/teams/) and is trained (src/Difficulty.lua:
--     EVs, IVs, natures) by src/BossStep.lua.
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

  -- The engine's page table: only there on a Gen 3 boot.
  local ok, Rows = pcall(require, "src.ui.game3.option_rows")
  if ok then OptionsPage.install(Rows, Settings) end

  mod.hooks:wrap("ui.options.rows", function(next, game, rows)
    rows = next(game, rows)
    if type(rows) ~= "table" then return rows end
    return OptionsPage.append(rows, Settings, mod.save)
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

  local exports = mod.exports or {}
  mod.exports = exports
  exports.Settings = Settings
  exports.option = function(key) return Settings.get(mod.save, key) end
  exports.options = function() return Settings.all(mod.save) end
  exports.setOption = function(key, value) Settings.set(mod.save, key, value) end
  exports.Scaling = Scaling
  exports.bosses = bosses
  exports.Difficulty = require(src .. "Difficulty")
  exports.Teams = Teams
  exports.Legal = require(src .. "Legal")
  -- The game's data as the difficulty reads it (nil off a Gen 3 boot).
  exports.gameData = gameData
end
