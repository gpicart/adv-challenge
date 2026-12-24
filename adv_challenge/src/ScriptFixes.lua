-- Fixes to the port's AI script commands (src/core/game3/battle/ai_cmds.lua)
-- that read the battle wrong, so the ROM's own rules never fire:
--
--   * is_first_turn_for answers 1 on every turn (the port tests the number
--     for truth, and 0 is true in Lua), so CHECK_BAD_MOVE never drops Fake
--     Out after the first turn.  The port also counts isFirstTurn down when
--     the turn starts (Engine.planTurnActions), after the AI has chosen,
--     where pret counts it down when the turn ends: the AI reads one more
--     than the move will see, so the fix answers one less;
--   * get_weather reads the battle's "RAINY" / "SUNNY" as sun or nothing,
--     so the scripts use Rain Dance in rain and count rain as sun; and it
--     answers 0 with no weather, which is the sun's number, so they never
--     used Sunny Day (as if it were sunny already);
--   * if_any_move_disabled_or_encored and if_curr_move_disabled_or_encored
--     always answer no (Disable on a disabled foe, Encore on an encored one);
--   * if_target_taunted always answers no (Taunt on a taunted foe).
--
-- Each command does what pret's does (battle_ai_script_commands.c).  Like
-- the turn count (src/TurnCount.lua) they apply at every TRAINER AI level,
-- GAME too, because it is what the ROM does.  No hook reaches the AI's
-- commands, hence the patch (permission engine_internals); a fix goes once
-- the engine does the same.
local ScriptFixes = {}

-- AI_WEATHER_SUN, RAIN, SANDSTORM, HAIL.
ScriptFixes.WEATHER = { SUN = 0, RAIN = 1, SAND = 2, HAIL = 3 }
-- No weather: a number no script compares with.
ScriptFixes.NO_WEATHER = 255

local function jump(vm, target)
  if type(target) == "string" then vm:jump(target) else vm.ip = vm.ip + 1 end
end

local function step(vm) vm.ip = vm.ip + 1 end

-- AI_USER = 1 is the battler thinking, anything else its target.
local function battler(vm, id)
  if id == 1 or id == "AI_USER" then return vm.user end
  return vm.target
end

local function moveNum(ref)
  local n = tonumber(ref)
  if n then return n end
  if ref == nil or ref == "" then return 0 end
  local ok, Moves = pcall(require, "src.core.game3.battle.moves")
  return ok and Moves.numForName and Moves.numForName(ref) or 0
end

-- gDisableStructs[b].disabledMove / encoredMove.
function ScriptFixes.disabledMove(b)
  return b and moveNum(b.expDisabledMove) or 0
end

function ScriptFixes.encoredMove(b)
  if not b or (tonumber(b.expEncoreTurns) or 0) <= 0 then return 0 end
  return moveNum(b.expEncoreMove)
end

-- The number the scripts read for the battle's weather.
function ScriptFixes.weather(st)
  local ok, Rules = pcall(require, "src.core.game3.battle.rules")
  local kind = ok and Rules.weather and Rules.weather.kind(st and st.weather) or nil
  return kind and ScriptFixes.WEATHER[kind] or ScriptFixes.NO_WEATHER
end

ScriptFixes.CMD = {}
local FIX = ScriptFixes.CMD

-- pret: funcResult = gDisableStructs[battler].isFirstTurn, the value the
-- battler's move will see this turn.
function ScriptFixes.firstTurn(b)
  local n = b and tonumber(b.isFirstTurn)
  if n == nil then return nil end
  return math.max(n - 1, 0)
end

function FIX.is_first_turn_for(original, vm, op)
  local n = ScriptFixes.firstTurn(battler(vm, op.battler))
  if n == nil then return original(vm, op) end
  vm.funcResult = n
  step(vm)
end

function FIX.get_weather(_, vm)
  vm.funcResult = ScriptFixes.weather(vm.st)
  step(vm)
end

-- op.which: 0 = disabled, 1 = encored.
function FIX.if_any_move_disabled_or_encored(_, vm, op)
  local b = battler(vm, op.battler)
  local move = 0
  if op.which == 0 then move = ScriptFixes.disabledMove(b)
  elseif op.which == 1 then move = ScriptFixes.encoredMove(b) end
  if move ~= 0 then jump(vm, op.target) else step(vm) end
end

function FIX.if_curr_move_disabled_or_encored(_, vm, op)
  local move = 0
  if op.which == 0 then move = ScriptFixes.disabledMove(vm.user)
  elseif op.which == 1 then move = ScriptFixes.encoredMove(vm.user) end
  local considered = moveNum(vm.moveConsidered)
  if move ~= 0 and move == considered then jump(vm, op.target) else step(vm) end
end

local function taunted(vm)
  return (tonumber(vm.target and vm.target.expTauntedTurns) or 0) > 0
end

function FIX.if_target_taunted(_, vm, op)
  if taunted(vm) then jump(vm, op.target) else step(vm) end
end

function FIX.if_target_not_taunted(_, vm, op)
  if taunted(vm) then step(vm) else jump(vm, op.target) end
end

-- `AiCmds` is the engine's module; its command table is AiCmds.CMD.
function ScriptFixes.install(AiCmds)
  local CMD = type(AiCmds) == "table" and AiCmds.CMD
  if type(CMD) ~= "table" then return false end
  if CMD._advChallengeFixes then return true end
  CMD._advChallengeFixes = {}
  for name, fix in pairs(FIX) do
    local original = CMD[name]
    if type(original) == "function" then
      CMD._advChallengeFixes[name] = original
      CMD[name] = function(vm, op) return fix(original, vm, op) end
    end
  end
  return true
end

return ScriptFixes
