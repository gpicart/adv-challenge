-- A fix to the port's AI script command `get_turn_count`
-- (src/core/game3/battle/ai_cmds.lua).
--
-- pret's AI reads gBattleResults.battleTurnCounter, which is 0 while the
-- AI picks its first move and grows at the end of each turn.  The scripts
-- test it against 0: SETUP_FIRST_TURN (set-up moves on the first turn),
-- PREFER_BATON_PASS, and a few CHECK_VIABILITY rules.  In a single battle
-- gen1recomp counts the turn up before it asks the AI
-- (src/core/game3/battle/init.lua, `st.turn = st.turn + 1` ahead of
-- Commands.enemyAction), so the command reads 1 on the first turn and those
-- rules never fire.  Double battles count up after the AI has chosen, so
-- they already read 0 and are left alone.
--
-- The fix applies at every TRAINER AI level, GAME too: it is what the ROM
-- does.  No hook reaches the AI's commands, hence the patch (permission
-- engine_internals); it goes once the engine counts as pret does.
local TurnCount = {}

-- The turn count pret's AI would read in this battle.
function TurnCount.value(st)
  local turn = tonumber(st and st.turn) or 0
  if st and not st.double and turn > 0 then return turn - 1 end
  return turn
end

-- `AiCmds` is the engine's module; its command table is AiCmds.CMD.
function TurnCount.install(AiCmds)
  local CMD = type(AiCmds) == "table" and AiCmds.CMD
  if type(CMD) ~= "table" or type(CMD.get_turn_count) ~= "function" then return false end
  if CMD._advChallengeTurnCount then return true end
  local original = CMD.get_turn_count
  CMD._advChallengeTurnCount = original
  CMD.get_turn_count = function(vm, op)
    original(vm, op)
    if type(vm) == "table" and vm.st then vm.funcResult = TurnCount.value(vm.st) end
  end
  return true
end

return TurnCount
