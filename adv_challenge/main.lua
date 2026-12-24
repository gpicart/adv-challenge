-- Advance Challenge: a better trainer AI, level scaling and the Hard and
-- Ultra difficulties for the Gen 3 games (docs/dev/challenge-plan.md).
--
-- This first version only puts the base in place:
--   * the five options (TRAINER AI, DIFFICULTY, LEVEL SCALING, WILD
--     SCALING, SCALE FROM) on a CHALLENGE page of the game's OPTIONS
--     screen (src/OptionsPage.lua);
--   * their values, kept per save in the mod's save bucket
--     (src/Settings.lua).
-- Nothing reads them yet: the AI, scaling and difficulty come in the next
-- pull requests.
--
-- Other mods read the options through
-- `mod.find("adv_challenge").exports.option(key)`.
return function(mod)
  local src = mod.path:gsub("[/\\]", ".") .. ".src."
  local Settings = require(src .. "Settings")
  local OptionsPage = require(src .. "OptionsPage")

  -- The engine's page table: only there on a Gen 3 boot.
  local ok, Rows = pcall(require, "src.ui.game3.option_rows")
  if ok then OptionsPage.install(Rows, Settings) end

  mod.hooks:wrap("ui.options.rows", function(next, game, rows)
    rows = next(game, rows)
    if type(rows) ~= "table" then return rows end
    return OptionsPage.append(rows, Settings, mod.save)
  end)

  local exports = mod.exports or {}
  mod.exports = exports
  exports.Settings = Settings
  exports.option = function(key) return Settings.get(mod.save, key) end
  exports.options = function() return Settings.all(mod.save) end
end
