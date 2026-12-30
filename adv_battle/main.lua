-- Advance Battle: a battle screen of its own, SELECT to throw the last ball
-- used, that ball's chance to catch, critical captures, and how each move fares
-- against the foe, for the Gen 3 games (docs/dev/battle-plan.md).  It is not
-- one of the Advance Challenge pack's mods, and it needs none of them.
--
-- Its options are on the ADVANCE BATTLE page of OPTIONS.  Other mods read
-- them through `mod.find("adv_battle").exports.option(key)`;
-- `exports.catchChance(ball)` answers a ball's chance in the battle being
-- played, nil out of one, and `exports.critical:force()` makes the next throw
-- a critical capture.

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

local ENGINE = {
  Adapter = "core.game3.battle.adapter", Anim = "core.game3.battle.anim",
  Bag = "core.game3.bag", BagMenu = "ui.game3.bag_menu",
  BattleText = "core.game3.battle.battle_text", BattleUi = "core.game3.battle.ui",
  Chrome = "ui.game3.battle_chrome", Commands = "core.game3.battle.commands",
  Dex = "core.game3.dex", EffectIds = "core.game3.battle.effect_ids", Rules = "core.game3.battle.rules",
  Healthbox = "core.game3.battle.healthbox", LevelDisplay = "ui.LevelDisplay",
  ModBattle = "core.game3.battle.mod_registries", Moves = "core.game3.battle.moves",
  Pokemon = "core.game3.pokemon", Profile = "core.game3.battle.profile", RomText = "core.game3.rom_text",
  Runtime = "core.game3.runtime", State = "core.game3.battle.state", Types = "core.game3.battle.types",
}
local IDLE = {
  Adapter = "core.game3.battle.adapter", Anim = "core.game3.battle.anim", BattleUi = "core.game3.battle.ui",
  MonAnim = "core.game3.mon_anim", MonAnimBattle = "core.game3.battle.mon_anim_battle",
  State = "core.game3.battle.state",
}
local TERRAIN = {
  Anim = "core.game3.battle.anim", BattleBg = "core.game3.battle.bg", Chrome = "ui.game3.battle_chrome",
}
-- The card of a new level has its own: without them the game's window stays.
local LEVEL = {
  ExpSeq = "core.game3.battle.exp_seq", Pokemon = "core.game3.pokemon", Profile = "core.game3.profile",
  RomText = "core.game3.rom_text", StatGrowth = "ui.game3.stat_growth",
}

local CRITICAL = {
  Audio = "core.game3.audio", BallOpen = "core.game3.battle.ball_open", BattleUi = "core.game3.battle.ui",
  Catching = "core.game3.battle.catching", CatchSeq = "core.game3.battle.catch_seq", Dex = "core.game3.dex",
  Runtime = "core.game3.runtime", SeIds = "core.game3.se_ids",
}

-- CRITICAL CATCH: its roll and its animation; nil without the engine's.
local function installCritical(mod, src, engine, option)
  if not engine then return nil end
  local critical = require(src .. "CriticalCapture").new({
    Catching = engine.Catching,
    isOn = function() return option("critical") == "on" end,
    caught = function()
      local session = engine.Runtime.getSession()
      return engine.Dex.countCaught(session and session.dex, "national")
    end,
  })
  mod.hooks:wrap("catch.rate", function(...) return critical:answer(...) end)
  local show = require(src .. "CriticalShow").new(engine, critical)
  show:install()
  mod.events:on("battle.ended", function() show:stop() end)
  return critical
end

-- SELECT and the ball's chip.
local function newBallTurn(src, engine, lastBall, chanceOf, option)
  return require(src .. "BallTurn").new({
    BattleUi = engine.BattleUi, pouch = require(src .. "BallPouch").new(engine, lastBall),
    key = require(src .. "BallKey").new(love.timer.getTime), chip = require(src .. "BallChip"),
    chanceOf = chanceOf, option = option,
  })
end

-- EFFECTIVENESS: what the player knows of the foes, and the moves' marks.
local function newMarks(mod, src, engine, Engine)
  local known = require(src .. "KnownFoes").new(mod.save, function(species)
    local session = engine.Runtime.getSession()
    return session and session.dex and engine.Dex.isCaught(session.dex, species)
  end)
  known:listen(engine.Adapter)
  local BoxFacts = require(src .. "BoxFacts")
  return require(src .. "MoveMarks").new({
    engine = engine, known = known, matchup = require(src .. "Matchup").new(engine), option = mod.exports.option,
    adapter = function() return Engine.module("core.game3.battle.init")._adapter end,
    isVeiled = function(state, id) return BoxFacts.isVeiled(state, id, engine.Anim.present(id)) end,
  })
end

-- BATTLE HUD: the boxes, and the panel with its menus.
local function installHud(src, engine, turn, option, find, marks)
  local function isOn() return option("hud") == "on" end
  local function split()
    local mod = find("adv_split")
    return mod and mod.exports
  end
  require(src .. "Boxes").new({
    engine = engine, facts = require(src .. "BoxFacts").new(engine), isOn = isOn,
    team = require(src .. "FoeTeam").new(engine), state = function() return engine.BattleUi._st end,
  }):install()
  require(src .. "Menus").new({
    BattleUi = engine.BattleUi, Chrome = engine.Chrome, isOn = isOn,
    actions = require(src .. "ActionMenu").new(engine, function() return turn:shown(true) ~= nil end),
    moves = require(src .. "MoveMenu").new(engine, split, marks), marks = marks,
    isPicking = function() return turn.key.picking end,
  }):install()
end

-- IDLE ANIMS: the entrances again while the player chooses.  `row` is its row
-- in OPTIONS, there only in the game that has those animations.
local function installIdle(src, parts, option, row)
  row.shown = function() return parts ~= nil and parts.MonAnim.enabled() end
  if not parts then return nil end
  local BoxFacts = require(src .. "BoxFacts")
  parts.clock = love.timer.getTime
  parts.isOn = function() return option("idle") == "on" end
  parts.isVeiled = function(state, id) return BoxFacts.isVeiled(state, id, parts.Anim.present(id)) end
  parts.statusOf = function(battler)
    return parts.Adapter.normStatus(battler.status or battler.mon and battler.mon.status)
  end
  local idle = require(src .. "IdleAnims").new(parts)
  idle:install()
  return idle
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
  mod.exports = mod.exports or {}
  Settings.export(mod.exports, mod.save)
  local critical = installCritical(mod, src, Engine.parts(CRITICAL), mod.exports.option)
  local function criticalOf(ball, odds) return critical and critical:threshold(ball, odds) or 0 end
  local function chanceOf(ball)
    local state, session = playing(Engine)
    local Catching = state and Engine.module("core.game3.battle.catching")
    return Catching and CatchChance.of(Catching, ball, state, session, criticalOf) or nil
  end

  mod.exports.critical = critical
  mod.exports.lastBall, mod.exports.catchChance = lastBall, chanceOf
  local engine = Engine.parts(ENGINE)
  if not engine then return end
  local turn = newBallTurn(src, engine, lastBall, chanceOf, mod.exports.option)
  local marks = newMarks(mod, src, engine, Engine)
  installHud(src, engine, turn, mod.exports.option, mod.find, marks)
  turn:install()
  mod.exports.idleAnims = installIdle(src, Engine.parts(IDLE), mod.exports.option, Settings.byKey.idle)
  local terrain = Engine.parts(TERRAIN)
  if terrain then require(src .. "WideTerrain").new(terrain):install() end
  local level = Engine.parts(LEVEL)
  if level then
    require(src .. "LevelCard").new(level, function() return mod.exports.option("hud") == "on" end):install()
  end
  mod.exports.ballTurn, mod.exports.moveMarks = turn, marks
end
