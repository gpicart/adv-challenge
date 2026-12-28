-- CATCH EXP: a caught Pokemon pays the EXP it pays when it faints, as in
-- the games from X and Y on.
--
-- The engine has the award ready behind the hook `battle.catch_exp`
-- (src/core/game3/battle/init.lua `award_catch_exp`): it is made after
-- "Gotcha!", by Experience.awardFoe, so EXP SHARE, EXP RATE and LEVEL CAP
-- hold for it.  It never asks in the catching lessons.  In the Safari Zone,
-- where none of your Pokemon fight, the game's answer stays.
--
-- The engine evolves the party only after a win.  Whoever grows with a catch
-- evolves once the caught one has its name and its place, before the battle
-- closes: `Battle.update` is wrapped once (permission engine_internals).
local CatchExp = {}

-- Whether a catch in battle `st` pays.
function CatchExp.pays(on, st)
  if not on or type(st) ~= "table" then return false end
  return not (st.safari or st.safariState)
end

-- Whether a battle is closing on a catch with somebody grown.
function CatchExp.isClosing(battle)
  return battle._phase == "ending" and battle._pendingEnd == "catch" and not battle._headless
    and next(battle._leveledUp or {}) ~= nil
end

-- ------------------------------------------------------------ the engine

-- Starts the evolutions of those that grew; the battle's own "evolving"
-- phase plays them and closes the battle.
local function evolve(Battle, Evolution, EvoSeq)
  local st = Battle._st
  local session = require("src.core.game3.runtime").getSession() or st.session
  local pending = Evolution.pending(st.playerParty, Battle._leveledUp, session)
  Battle._leveledUp = {}
  local hooks = Battle._choiceHooksForTests()
  hooks.session = session
  if EvoSeq.begin(pending, hooks) then Battle._phase = "evolving" end
end

-- Wraps the engine once.
function CatchExp.install()
  local Battle = require("src.core.game3.battle")
  if Battle._advCatchExp then return false end
  Battle._advCatchExp = true
  local Evolution = require("src.core.game3.evolution")
  local EvoSeq = require("src.core.game3.battle.evo_seq")
  local update = Battle.update
  Battle.update = function(...)
    if Battle._active and Battle._st and CatchExp.isClosing(Battle) then evolve(Battle, Evolution, EvoSeq) end
    return update(...)
  end
  return true
end

return CatchExp
