-- A move at several Pokemon after the first one's ability absorbs it.
--
-- gen1recomp v0.4.20 notes that Volt Absorb, Water Absorb or Flash Fire took
-- the hit in the move's own record (`absorbed` and `absorbChecked`,
-- battle/abilities.lua) and does not clear it before the next target
-- (Engine.resetTargetValues).  That flag hides the method of the same name
-- the accuracy check calls, so the battle stops with an error: Surf at a
-- Water Absorb with another Pokemon beside it.  pret looks at each target's
-- ability by itself.  No hook reaches it, hence the patch (permission
-- engine_internals); it goes once the engine does the same.
local SpreadAbsorb = {}

function SpreadAbsorb.install(Engine)
  if type(Engine) ~= "table" or type(Engine.resetTargetValues) ~= "function" then return false end
  if Engine._advChallengeAbsorb then return true end
  local original = Engine.resetTargetValues
  Engine._advChallengeAbsorb = true
  Engine.resetTargetValues = function(M)
    original(M)
    M.absorbed, M.absorbChecked = nil, nil
  end
  return true
end

return SpreadAbsorb
