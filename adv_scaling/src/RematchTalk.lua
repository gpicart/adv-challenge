-- REMATCH in the game: talking to a beaten trainer asks for another battle
-- (who and which team: src/Rematch.lua).
--
-- The `world.talk` hook marks a talk to someone REMATCH covers and lets
-- the game's own script run whole: their usual line, or the game's own
-- rematch when one is ready.  When that script ends with no battle fought,
-- the next frame starts the mod's script: "Battle again?", YES or NO, and a
-- `trainerbattle` that does not look at the beaten flag (type 3).  The engine
-- builds the team as for any battle, so the scaling and the difficulty work
-- on it in main.lua's buildTeam; `RematchTalk.fighting(id)` tells it that the
-- team is a rematch's, and `RematchTalk.leader(id)` that it is a leader's
-- (src/LeaderRematch.lua).  A leader the player beats has fought for the day.
--
-- The scripts go in the running script machine's own tables, which hold
-- them until the game is closed; nothing is saved.
local RematchTalk = {}

RematchTalk.ASK = "adv_scaling:rematch"
RematchTalk.NO = "adv_scaling:rematch_no"
RematchTalk.TEXT = "adv_scaling:rematch_text"
RematchTalk.QUESTION = "Battle again?"

local NO_INTRO = 3
local VAR_RESULT = 0x800D
local EQUAL = 1

-- What is going on: `pending` the trainer talked to ({ id, kind, eo, map,
-- over }), `current` the rematch being fought ({ team, id, kind }), `opening`
-- whether the engine is starting the talk's own script.
local pending, current, opening

local function engine(name) return require("src.core.game3." .. name) end

function RematchTalk.script(teamId)
  return {
    { op = "lock" },
    { op = "faceplayer" },
    { op = "message", ptr = RematchTalk.TEXT },
    { op = "waitmessage" },
    { op = "yesnobox", 20, 8 },
    { op = "closemessage" },
    { op = "compare_var_to_value", VAR_RESULT, 0 },
    { op = "goto_if", EQUAL, RematchTalk.NO },
    { op = "trainerbattle", trainer = teamId, type = NO_INTRO, localId = 0 },
    { op = "releaseall" },
    { op = "end" },
  }
end

-- Is the team the engine builds now, trainer `id`'s, a rematch's?
function RematchTalk.fighting(id)
  return current ~= nil and tonumber(id) == current.team
end

function RematchTalk.leader(id)
  return RematchTalk.fighting(id) and current.kind == "leader"
end

local function beaten(id)
  return engine("scripting.flags").isTrainerDefeated(engine("scripting.space").getStore(), nil, id) == true
end

-- The numbers of all the teams of the trainer whose first is `id`, in the
-- game's order, or nil when there is only that one.
local function teamsOf(id, env)
  if env.familyOf(id) ~= "rse" then
    local data = engine("vs_seeker_data")
    return data.REMATCHES[data.byBase[id]]
  end
  for _, row in pairs(engine("scripting.trainers").pack().rematches or {}) do
    if row.trainers[1] == id then return row.trainers end
  end
  return nil
end

-- The trainer number and battle type of a person: their script's own
-- battle, or a leader's anywhere it jumps to (Norman's is behind the story).
local function battleOf(eo, env)
  local Sight, Trainers = engine("trainer_sight"), engine("scripting.trainers")
  local id = Sight.getTrainerId(eo)
  if id then return id, Sight.battleType(eo) end
  local scripts = engine("scripting.space").getVm().scripts
  return env.Rematch.leaderBattle(scripts, eo.def.scriptKey, function(number)
    local row = Trainers.get(number)
    return row ~= nil and env.bosses():isLeader(row.class)
  end)
end

-- The beaten trainer REMATCH covers behind a person, or nil.
local function trainerOf(eo, env)
  local id, battleType = battleOf(eo, env)
  local row = id and engine("scripting.trainers").get(id)
  if not row or not beaten(id) then return nil end
  local map = engine("map").current
  local trainer = { id = id, class = row.class, type = battleType, map = map }
  local kind = env.Rematch.kind(trainer, env.bosses())
  if not env.Rematch.covers(env.value(), kind) then return nil end
  if kind == "leader" and not env.leaderReady(id) then return nil end
  return { id = id, kind = kind, eo = eo, map = map }
end

-- The number of the team they bring, or nil.
local function teamFor(talk, env)
  local teams = teamsOf(talk.id, env)
  if talk.kind == "leader" then return env.leaderTeam(talk.id, teams, beaten) end
  return env.Rematch.lastBeaten(talk.id, teams, beaten)
end

-- A double battle needs two Pokemon that can fight.
local function partyFits(teamId)
  local row = engine("scripting.trainers").get(teamId)
  if not (row and row.doubleBattle) then return true end
  local Party = engine("party")
  return Party.monsStateToDoubles(engine("runtime").getSession().party) == Party.PLAYER_HAS_TWO_USABLE_MONS
end

local function start(talk, env)
  local Space = engine("scripting.space")
  local teamId = teamFor(talk, env)
  if not teamId or not partyFits(teamId) then return end
  local vm = Space.getVm()
  vm.scripts[RematchTalk.ASK] = RematchTalk.script(teamId)
  vm.scripts[RematchTalk.NO] = { { op = "releaseall" }, { op = "end" } }
  vm.text[RematchTalk.TEXT] = engine("scripting.text_ir").fromAscii(RematchTalk.QUESTION)
  current = { team = teamId, id = talk.id, kind = talk.kind }
  if not Space.startScript(RematchTalk.ASK, talk.eo.localId) then current = nil end
end

-- Can the question be asked now?  Not in another map, a battle, a script or
-- with the field held by something else.
local function free(talk)
  local vm = engine("scripting.space").getVm()
  return vm and not vm:isRunning() and not engine("battle").isActive()
    and not engine("field").isLocked() and engine("map").current == talk.map
end

-- Every frame: the question, once the trainer's own script is over.
local function tick(env)
  if not (pending and pending.over) then return end
  local talk = pending
  pending = nil
  if free(talk) then start(talk, env) end
end

local function listen(events, env)
  events:on("script.ended", function(event)
    if event.key == RematchTalk.ASK or event.key == RematchTalk.NO then current = nil end
    -- Opening their talk drops what an earlier battle left halfway.
    if opening and not event.completed then return end
    if pending and event.completed then pending.over = true else pending = nil end
  end)
  events:on("battle.started", function() pending = nil end)
  events:on("battle.ended", function(event)
    if current and current.kind == "leader" and event.result == "win" then env.leaderBeaten(current.id) end
  end)
end

local function wrapUpdate(Game3, env)
  local update = Game3._advScalingUpdate or Game3.update
  Game3._advScalingUpdate = update
  Game3.update = function(...)
    local out = update(...)
    tick(env)
    return out
  end
end

-- The talk's own script has started.
local function opened(...)
  opening = false
  return ...
end

-- env = { value() (REMATCH's), familyOf(id) (whose tables the trainer's
--   rematches are in: "rse" or "frlg"), bosses() (the game's resolver), Rematch,
--   leaderReady(id) (does the leader fight now), leaderTeam(id, teams,
--   beaten) (the number of the team they bring), leaderBeaten(id) }
function RematchTalk.install(mod, Game3, env)
  mod.hooks:wrap("world.talk", function(next, game, eo)
    pending = nil
    if env.value() ~= "off" then
      local ok, talk = pcall(trainerOf, eo, env)
      if ok then pending = talk else print("[adv_scaling] no rematch asked: " .. tostring(talk)) end
    end
    opening = true
    return opened(next(game, eo))
  end)
  listen(mod.events, env)
  wrapUpdate(Game3, env)
end

return RematchTalk
