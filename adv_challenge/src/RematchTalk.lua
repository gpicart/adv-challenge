-- REMATCH in the game: talking to a beaten trainer asks for another battle
-- (who and which team: src/Rematch.lua).
--
-- The `world.talk` hook marks a talk to a trainer REMATCH covers and lets
-- the game's own script run whole: their usual line, or the game's own
-- rematch when one is ready.  When that script ends with no battle fought,
-- the next frame starts the mod's script: "Battle again?", YES or NO, and a
-- `trainerbattle` that does not look at the beaten flag (type 3).  The engine
-- builds the team as for any battle, so the scaling and the difficulty work
-- on it in main.lua's buildTeam; `RematchTalk.fighting(id)` tells it that the
-- team is a rematch's.
--
-- The scripts go in the running script machine's own tables, which hold
-- them until the game is closed; nothing is saved.
local RematchTalk = {}

RematchTalk.ASK = "adv_challenge:rematch"
RematchTalk.NO = "adv_challenge:rematch_no"
RematchTalk.TEXT = "adv_challenge:rematch_text"
RematchTalk.QUESTION = "Battle again?"

local NO_INTRO = 3
local VAR_RESULT = 0x800D
local EQUAL = 1

-- What is going on: `pending` the trainer talked to ({ id, eo, map, over }),
-- `current` the number of the team a rematch fights.
local pending, current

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
  return current ~= nil and tonumber(id) == current
end

local function beaten(id)
  return engine("scripting.flags").isTrainerDefeated(engine("scripting.space").getStore(), nil, id) == true
end

-- The numbers of all the teams of the trainer whose first is `id`, in the
-- game's order, or nil when there is only that one.
local function teamsOf(id)
  local session = engine("runtime").getSession()
  if engine("profile").family(session) ~= "rse" then
    local data = engine("vs_seeker_data")
    return data.REMATCHES[data.byBase[id]]
  end
  for _, row in pairs(engine("scripting.trainers").pack().rematches or {}) do
    if row.trainers[1] == id then return row.trainers end
  end
  return nil
end

-- The beaten trainer REMATCH covers behind a person, or nil.
local function trainerOf(eo, env)
  local Sight = engine("trainer_sight")
  local id = Sight.getTrainerId(eo)
  local row = id and engine("scripting.trainers").get(id)
  if not row or not beaten(id) then return nil end
  local map = engine("map").current
  local trainer = { id = id, class = row.class, type = Sight.battleType(eo), map = map }
  if not env.Rematch.covers(trainer, env.bosses()) then return nil end
  return { id = id, eo = eo, map = map }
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
  local teamId = env.Rematch.lastBeaten(talk.id, teamsOf(talk.id), beaten)
  if not partyFits(teamId) then return end
  local vm = Space.getVm()
  vm.scripts[RematchTalk.ASK] = RematchTalk.script(teamId)
  vm.scripts[RematchTalk.NO] = { { op = "releaseall" }, { op = "end" } }
  vm.text[RematchTalk.TEXT] = engine("scripting.text_ir").fromAscii(RematchTalk.QUESTION)
  current = teamId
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

local function listen(events)
  events:on("script.ended", function(event)
    if event.key == RematchTalk.ASK or event.key == RematchTalk.NO then current = nil end
    if pending and event.completed then pending.over = true else pending = nil end
  end)
  events:on("battle.started", function() pending = nil end)
end

local function wrapUpdate(Game3, env)
  local update = Game3._advChallengeUpdate or Game3.update
  Game3._advChallengeUpdate = update
  Game3.update = function(...)
    local out = update(...)
    tick(env)
    return out
  end
end

-- env = { on() (is REMATCH on), bosses() (the game's resolver), Rematch }
function RematchTalk.install(mod, Game3, env)
  mod.hooks:wrap("world.talk", function(next, game, eo)
    pending = nil
    if env.on() then
      local ok, talk = pcall(trainerOf, eo, env)
      if ok then pending = talk else print("[adv_challenge] no rematch asked: " .. tostring(talk)) end
    end
    return next(game, eo)
  end)
  listen(mod.events)
  wrapUpdate(Game3, env)
end

return RematchTalk
