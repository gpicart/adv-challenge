-- Advance Challenge: a better trainer AI, level scaling and the Hard and
-- Ultra difficulties for the Gen 3 games (docs/dev/challenge-plan.md).
--
--   * the five options (TRAINER AI, DIFFICULTY, LEVEL SCALING, WILD
--     SCALING, SCALE FROM) on a CHALLENGE page of the game's OPTIONS
--     screen (src/OptionsPage.lua), kept per save in the mod's save bucket
--     (src/Settings.lua);
--   * on HARD and ULTRA a boss's team takes its written rows and extras
--     (src/Teams.lua, src/teams/) and is trained (src/Difficulty.lua: EVs,
--     IVs, natures) when the game builds it (src/BossStep.lua).
--
-- Other mods read the options through
-- `mod.find("adv_challenge").exports.option(key)`.
return function(mod)
  local src = mod.path:gsub("[/\\]", ".") .. ".src."
  local Settings = require(src .. "Settings")
  local OptionsPage = require(src .. "OptionsPage")

  -- The engine's page table: only there on a Gen 3 boot.
  local onGen3, Rows = pcall(require, "src.ui.game3.option_rows")
  if onGen3 then OptionsPage.install(Rows, Settings) end

  mod.hooks:wrap("ui.options.rows", function(next, game, rows)
    rows = next(game, rows)
    if type(rows) ~= "table" then return rows end
    return OptionsPage.append(rows, Settings, mod.save)
  end)

  -- The bosses' written teams, one table for each (src/teams/).
  local Teams = require(src .. "Teams")
  for _, name in ipairs({ "emerald", "rs", "frlg" }) do
    Teams.register(name, require(src .. "teams." .. name))
  end
  local BossStep = require(src .. "BossStep")
  local Bosses = require(src .. "Bosses")
  local data
  local function gameData()
    if not data and onGen3 then data = require(src .. "GameData").new(mod.find) end
    return data
  end

  -- A boss's team is trained where the game builds it from the ROM
  -- (Trainers.foeFromId), after LEVEL SCALING: the `trainer.party` hook's
  -- records (Portable API 3) cannot write EVs, IVs or a personality.
  if onGen3 then
    local Trainers = require("src.core.game3.scripting.trainers")
    local G3 = require("src.mods.Gen3Compat")
    local romFoe = Trainers.foeFromId
    Trainers.foeFromId = function(trainerId)
      return BossStep.onFoe(romFoe(trainerId), trainerId, {
        difficulty = Settings.get(mod.save, "difficulty"),
        isBoss = Bosses.isBoss, untouched = Bosses.untouched, data = gameData(),
      }, G3)
    end
  end

  local exports = mod.exports or {}
  mod.exports = exports
  exports.Settings = Settings
  exports.option = function(key) return Settings.get(mod.save, key) end
  exports.options = function() return Settings.all(mod.save) end
  -- For the drivers and a debug menu: sets an option in this save.
  exports.setOption = function(key, value) Settings.set(mod.save, key, value) end
  exports.Difficulty = require(src .. "Difficulty")
  exports.Teams = Teams
  exports.Legal = require(src .. "Legal")
  exports.Bosses = Bosses
  -- The game's data as the difficulty reads it (nil off a Gen 3 boot).
  exports.gameData = gameData
end
