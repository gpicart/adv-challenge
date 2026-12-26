-- Advance Battle: a battle screen of its own, SELECT to throw the last ball
-- used, and that ball's chance to catch, for the Gen 3 games
-- (docs/dev/battle-plan.md).  It is not one of the Advance Challenge pack's
-- mods, and it needs none of them.
--
-- Its options are on the ADVANCE BATTLE page of OPTIONS.  Other mods read
-- them through `mod.find("adv_battle").exports.option(key)`;
-- `exports.catchChance(ball)` answers a ball's chance in the battle being
-- played, nil out of one.

local function listen(events, lastBall)
  events:on("battle.started", function() lastBall:reset() end)
  events:on("battle.ended", function() lastBall:reset() end)
  events:on("battle.ball_thrown", function(event) lastBall:thrown(event.ballId) end)
end

-- What the engine has of the battle being played: its state and the session.
local function playing(Engine)
  local Battle, Runtime = Engine.module("core.game3.battle.init"), Engine.module("core.game3.runtime")
  if not (Battle and Runtime and Battle.isActive()) then return nil end
  return Battle.getState(), Runtime.getSession()
end

local BATTLE = {
  BattleUi = "core.game3.battle.ui", Bag = "core.game3.bag", BagMenu = "ui.game3.bag_menu",
  Commands = "core.game3.battle.commands", BattleText = "core.game3.battle.battle_text",
  Runtime = "core.game3.runtime",
}

local BOXES = {
  Anim = "core.game3.battle.anim", Healthbox = "core.game3.battle.healthbox", State = "core.game3.battle.state",
  Pokemon = "core.game3.pokemon", ModBattle = "core.game3.battle.mod_registries", LevelDisplay = "ui.LevelDisplay",
  RomText = "core.game3.rom_text", Runtime = "core.game3.runtime", BattleUi = "core.game3.battle.ui",
}

-- BATTLE HUD, on a Gen 3 boot.
local function installHud(src, Engine, option)
  local engine = Engine.parts(BOXES)
  if not engine then return end
  require(src .. "Boxes").new({
    engine = engine, facts = require(src .. "BoxFacts").new(engine),
    state = function() return engine.BattleUi._st end,
    isOn = function() return option("hud") == "on" end,
  }):install()
end

-- SELECT and the chip, on a Gen 3 boot.
local function installBall(src, engine, lastBall, chanceOf, option)
  local pouch = require(src .. "BallPouch").new(engine, lastBall)
  local turn = require(src .. "BallTurn").new({
    BattleUi = engine.BattleUi, pouch = pouch, key = require(src .. "BallKey").new(),
    chip = require(src .. "BallChip"), chanceOf = chanceOf, option = option,
  })
  turn:install()
  return turn
end

return function(mod)
  local src = mod.path:gsub("[/\\]", ".") .. ".src."
  local Engine, Options = require(src .. "shared.Engine"), require(src .. "Options")
  local CatchChance, LastBall = require(src .. "CatchChance"), require(src .. "LastBall")
  local Settings = require(src .. "shared.Settings").new(Options)
  Settings.page = Options.page
  require(src .. "shared.OptionsPage").add(mod, Engine.module("ui.game3.option_rows"), Settings)

  local lastBall = LastBall.new(mod.save)
  listen(mod.events, lastBall)
  local function chanceOf(ball)
    local state, session = playing(Engine)
    local Catching = state and Engine.module("core.game3.battle.catching")
    return Catching and CatchChance.of(Catching, ball, state, session) or nil
  end

  mod.exports = mod.exports or {}
  Settings.export(mod.exports, mod.save)
  mod.exports.lastBall, mod.exports.catchChance = lastBall, chanceOf
  installHud(src, Engine, mod.exports.option)
  local engine = Engine.parts(BATTLE)
  if engine then mod.exports.ballTurn = installBall(src, engine, lastBall, chanceOf, mod.exports.option) end
end
