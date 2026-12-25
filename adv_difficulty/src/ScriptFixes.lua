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
--   * if_target_taunted always answers no (Taunt on a taunted foe);
--   * get_gender answers male for everyone, so Attract was never used;
--   * the status commands never see infatuation, Nightmare or Imprison, and
--     the side commands never see Spikes, so those moves were used again on
--     top of themselves;
--   * get_hold_effect and get_used_held_item answer "nothing", so Trick and
--     Recycle were never used;
--   * if_would_go_first reads the bare Speed: not paralysis, Swift Swim and
--     Chlorophyll, a badge or an item (Engine.speedOf, which orders the turn,
--     has them).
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

-- MON_MALE, MON_FEMALE, MON_GENDERLESS.
ScriptFixes.GENDER = { M = 0, F = 254, U = 255 }

function FIX.get_gender(_, vm, op)
  local of = require("src.core.game3.battle.abilities").genderOf
  vm.funcResult = ScriptFixes.GENDER[of(battler(vm, op.battler))] or ScriptFixes.GENDER.U
  step(vm)
end

-- The user's own item.  pret knows the foe's only once the battle has shown
-- it, which the port does not keep: that stays unknown.
function FIX.get_hold_effect(original, vm, op)
  local b = battler(vm, op.battler)
  if b ~= vm.user then return original(vm, op) end
  vm.funcResult = (require("src.core.game3.battle.held_items").effectOf(b.item, vm.st and vm.st.session))
  step(vm)
end

-- What Recycle would bring back (its rule: the side's, else the battler's).
function FIX.get_used_held_item(_, vm, op)
  local b = battler(vm, op.battler)
  local side = b == vm.user and vm.userSide or vm.targetSide
  vm.funcResult = tonumber(side and side.expUsedHeldItem) or tonumber(b.expUsedHeldItem) or 0
  step(vm)
end

-- Status bits the port never sets: pret's bit (infatuation has four, always
-- asked together: its lowest), and whether it is on.
local STATUS2 = {
  { mask = 0x10000, on = function(b) return b.expInfatuated end },
  { mask = 0x8000000, on = function(b) return b.expNightmare end },
}
local STATUS3 = { { mask = 0x2000, on = function(b) return b.expImprison end } }
local function hasSpikes(side)
  for _, h in ipairs(side and side.hazards or {}) do
    if type(h) == "table" and h.id == "SPIKES" then return true end
  end
  return false
end
local SIDE = { { mask = 0x10, on = hasSpikes } }

-- Is one of the unread bits of `mask` on?
local function unread(bits, mask, subject)
  for _, bit in ipairs(bits) do
    local asked = math.floor((tonumber(mask) or 0) / bit.mask) % 2 == 1
    if asked and subject and bit.on(subject) then return true end
  end
  return false
end

-- Answers "yes" for the unread bits, else asks the port's command.
local function readBits(name, bits, subjectOf)
  FIX["if_" .. name] = function(original, vm, op)
    if unread(bits, op.status, subjectOf(vm, op)) then return jump(vm, op.target) end
    return original(vm, op)
  end
  FIX["if_not_" .. name] = function(original, vm, op)
    if unread(bits, op.status, subjectOf(vm, op)) then return step(vm) end
    return original(vm, op)
  end
end

local function battlerOf(vm, op) return battler(vm, op.battler) end
local function sideOf(vm, op)
  if battlerOf(vm, op) == vm.user then return vm.userSide end
  return vm.targetSide
end
readBits("status2", STATUS2, battlerOf)
readBits("status3", STATUS3, battlerOf)
readBits("side_affecting", SIDE, sideOf)

-- 0 = the user strikes first, 1 = the target does.
local function strikesFirst(vm)
  local Engine = require("src.core.game3.battle.engine")
  local Battle = package.loaded["src.core.game3.battle.init"]
  local adapter = Battle and Battle._adapter
  local user, target = Engine.speedOf(vm.user, vm.st, adapter), Engine.speedOf(vm.target, vm.st, adapter)
  if (tonumber(vm.st and vm.st.advTrickRoom) or 0) > 0 then user, target = target, user end -- adv_moves
  return user >= target and 0 or 1
end

function FIX.if_would_go_first(_, vm, op)
  if strikesFirst(vm) == (op.battler or 0) then jump(vm, op.target) else step(vm) end
end

function FIX.if_would_not_go_first(_, vm, op)
  if strikesFirst(vm) ~= (op.battler or 0) then jump(vm, op.target) else step(vm) end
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
