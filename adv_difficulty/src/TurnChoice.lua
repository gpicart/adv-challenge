-- A fix to when the port's trainers choose (src/core/game3/battle/init.lua).
--
-- pret asks every Pokemon for its action as the turn opens
-- (HandleTurnActionSelectionState, src/battle_main.c): the foe's AI picks
-- while the player's menu is still up, so it never knows of the item the
-- player goes on to use.  gen1recomp asks the foe once the player has chosen,
-- and a medicine or an X item works inside the bag: the AI saw the HP, the
-- status and the stats after it, and put a Pokemon that had just been woken
-- back to sleep in the same turn.
--
-- Here the foe chooses right before the item works, and that choice is the
-- one it plays.  Only once a turn: a choice draws random numbers and can take
-- an item from the trainer's bag.  Without such an item the engine's own
-- moment stays; it tells the AI nothing of a move, a switch or a ball.
--
-- At every TRAINER AI level, GAME too: it is what the ROM does.  No hook
-- comes before the item, hence the patch (permission engine_internals).
local TurnChoice = {}

-- The battle keeps its foes' early choices here:
-- { turn = the turn they are for, acts = { [battler] = action } }.
local KEY = "_advTurnChoice"

-- The turn being chosen.  In a single battle the engine counts it up before
-- it asks the foe, in a double one after.
local function chosenTurn(st)
  local turn = tonumber(st.turn) or 0
  return st.double and turn or turn + 1
end

-- Is this item used from the bag, while the player chooses?  A link
-- battle's foe is a person, and the lessons' battles are written.
function TurnChoice.choosing(Battle, st)
  return type(st) == "table" and Battle._st == st and Battle._phase == "command"
    and not (st.over or st.link or st.pokedude or st.oldManTutorial)
end

local function chooseSingle(st, enemyAction)
  local before = st.turn
  st.turn = chosenTurn(st)
  local ok, act = pcall(enemyAction, st)
  st.turn = before
  return { [1] = ok and act or nil }
end

local function chooseDouble(st, enemyAction, State)
  local acts = {}
  for _, id in ipairs({ 1, 3 }) do
    if State.battler(st, id) and not State.isAbsent(st, id) then
      local ok, act = pcall(enemyAction, st, id)
      acts[id] = ok and act or nil
    end
  end
  return acts
end

-- The foes choose now, unless they already did this turn.
function TurnChoice.choose(st, enemyAction, State)
  local turn, kept = chosenTurn(st), st[KEY]
  if kept and kept.turn == turn then return end
  local acts = st.double and chooseDouble(st, enemyAction, State) or chooseSingle(st, enemyAction)
  st[KEY] = { turn = turn, acts = acts }
end

-- The choice a foe made early this turn, handed out once.
function TurnChoice.take(st, battler)
  local kept = type(st) == "table" and st[KEY]
  if not kept or kept.turn ~= st.turn then return nil end
  local id = battler or 1
  local act = kept.acts[id]
  kept.acts[id] = nil
  return act
end

-- `parts`: the engine's Battle, BattleItems, Commands and State
-- (src/core/game3/battle/).  All are called by field.
function TurnChoice.install(parts)
  if not parts then return false end
  local Battle, Items, Commands, State = parts.Battle, parts.BattleItems, parts.Commands, parts.State
  if type(Items.use) ~= "function" or type(Commands.enemyAction) ~= "function" then return false end
  if Commands._advTurnChoice then return true end
  local use, enemyAction = Items.use, Commands.enemyAction
  Commands._advTurnChoice = true
  Items.use = function(st, ...)
    if TurnChoice.choosing(Battle, st) then TurnChoice.choose(st, enemyAction, State) end
    return use(st, ...)
  end
  Commands.enemyAction = function(st, battler, ...)
    return TurnChoice.take(st, battler) or enemyAction(st, battler, ...)
  end
  return true
end

return TurnChoice
