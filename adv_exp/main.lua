-- Advance Exp: who a battle pays and how much (EXP SHARE, src/ExpShare.lua;
-- EXP RATE, src/ExpRate.lua; CATCH EXP, src/CatchExp.lua), and LEVEL CAP,
-- which stops battle EXP and Rare Candies at the next leader's ace
-- (src/LevelCap.lua), for the Gen 3 games.
-- One of the mods of the Advance Challenge pack (docs/dev/split-plan.md); it
-- needs none of the others.
--
-- Its options are on the CHALLENGE page of OPTIONS.  Other mods read them
-- through `mod.find("adv_exp").exports.option(key)`; `exports.levelCap()`
-- answers the cap now, nil for none.

-- A catch pays like a knock-out: `battle.catch_exp` answers whether it does.
local function installCatch(mod, src, option)
  local CatchExp = require(src .. "CatchExp")
  CatchExp.install()
  mod.hooks:wrap("battle.catch_exp", function(next, ctx)
    return CatchExp.pays(option("catchExp") == "on", ctx and ctx.battle) or next(ctx)
  end)
end

-- `exp.gain` answers what the engine would pay one Pokemon: the rest's half
-- or quarter is taken there, then the rate.  LEVEL CAP works after both,
-- where the EXP is added.
local function installExp(mod, src, option, capNow)
  local ExpShare, ExpRate = require(src .. "ExpShare"), require(src .. "ExpRate")
  require(src .. "LevelCap").install(capNow)
  ExpShare.install(function() return option("expShare") end)
  mod.hooks:wrap("exp.gain", function(next, ctx)
    local amount = ExpRate.cut(next(ctx), ExpShare.fraction())
    return ExpRate.apply(amount, option("expRate"))
  end)
end

-- The CHALLENGE page of OPTIONS, with the mod's rows.
local function installPage(mod, src, Engine, Settings, capText)
  local OptionsPage = require(src .. "shared.OptionsPage")
  OptionsPage.add(mod, Engine.module("ui.game3.option_rows"), Settings, capText)
  local screen = Engine.parts({ OptionMenu = "ui.game3.option_menu", BagChrome = "ui.game3.bag_chrome" })
  if screen then require(src .. "PageArrows").install(screen.OptionMenu, screen.BagChrome, OptionsPage.LABEL) end
end

return function(mod)
  local src = mod.path:gsub("[/\\]", ".") .. ".src."
  local Engine, LevelCap = require(src .. "shared.Engine"), require(src .. "LevelCap")
  local Settings = require(src .. "shared.Settings").new(require(src .. "Options"))
  local function option(key) return Settings.get(mod.save, key) end
  local regions = require(src .. "shared.Regions").new(mod.find)
  local function capNow() return LevelCap.current(option("levelCap") == "on", regions:all()) end

  -- LEVEL CAP's row says the level too.
  local function capText(key)
    if key ~= "levelCap" then return nil end
    local ok, cap = pcall(capNow)
    return ok and cap and ("LV " .. cap) or nil
  end
  installPage(mod, src, Engine, Settings, capText)
  if Engine.module("core.game3.battle.experience") then
    installExp(mod, src, option, capNow)
    installCatch(mod, src, option)
  end

  mod.exports = mod.exports or {}
  Settings.export(mod.exports, mod.save)
  mod.exports.LevelCap = LevelCap
  mod.exports.levelCap = capNow
end
