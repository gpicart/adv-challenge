-- The balls that can be thrown now: when there are any, which one is ready,
-- and throwing it the way the bag does.
local BallPouch = {}
BallPouch.__index = BallPouch

local SAFARI = 5
local BOX_FULL = "STRINGID_BOXISFULL"

-- `engine`: BattleUi, Bag, BagMenu, Commands, BattleText, Runtime.
function BallPouch.new(engine, lastBall)
  return setmetatable({ engine = engine, lastBall = lastBall }, BallPouch)
end

-- A wild battle where the player may throw a ball.  Not the lessons, which
-- play by themselves, nor a ghost, which dodges it; the Battle Pyramid has a
-- bag of its own.
local function isOpen(state)
  if not (state and state.wild) or state.double or state.link or state.spectate then return false end
  if state.oldManTutorial or state.pokedude or state.ghostBattle or state.pyramid then return false end
  return not (state.kinds and state.kinds.tutorial)
end

function BallPouch:session()
  return self.engine.BattleUi._session or self.engine.Runtime.getSession()
end

-- { { id, qty }, ... }: the bag's, or the Safari Zone's own.
function BallPouch:rows()
  local state = self.engine.BattleUi._st
  if state and state.safari then
    return { { id = SAFARI, qty = state.safariState and state.safariState.balls or 0 } }
  end
  local session = self:session()
  return session and session.bag and self.engine.Bag.listPocket(session.bag, "POKE_BALLS") or {}
end

-- The one SELECT throws, on the battle's menu only; nil for none.  While the
-- HUD draws, the menu is there and Ui._mode does not say so: `onMenu`.
function BallPouch:ready(onMenu)
  local Ui = self.engine.BattleUi
  if not (onMenu or Ui._mode == "menu") or not isOpen(Ui._st) then return nil end
  local rows = self:rows()
  if Ui._st.safari then return rows[1].qty > 0 and rows[1] or nil end
  return self.lastBall:current(rows)
end

-- The row `steps` away from the one ready, going round.
function BallPouch:beside(steps)
  local rows, ready = self:rows(), self:ready()
  for i, row in ipairs(rows) do
    if ready and row.id == ready.id then return rows[(i - 1 + steps) % #rows + 1] end
  end
  return nil
end

function BallPouch:move(dir)
  local row = self:beside(dir)
  if row then self.lastBall:pick(tonumber(row.id)) end
end

local function refuse(engine)
  local Ui = engine.BattleUi
  Ui._selCmd, Ui._selReturn, Ui._mode = nil, "menu", "selmsg"
  Ui.push(engine.BattleText.get(BOX_FULL))
end

-- Throws the one ready.  Says the boxes are full instead when they are.
function BallPouch:throw()
  local engine, row = self.engine, self:ready()
  if not row then return false end
  if engine.BagMenu.partyAndStorageFull(self:session()) then
    refuse(engine)
    return false
  end
  local Ui = engine.BattleUi
  if Ui._st.safari then
    Ui._pendingCommand = engine.Commands.playerAction(Ui._st, 1, nil)
  else
    Ui._pendingCommand = { kind = "bag", user = "player", itemId = row.id }
  end
  Ui._mode = "none"
  return true
end

return BallPouch
