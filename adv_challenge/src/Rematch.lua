-- REMATCH: which beaten trainers fight again, and with which of their teams
-- (docs/dev/challenge-plan.md, "Rematches").  The talk itself is
-- src/RematchTalk.lua.
--
-- Pure Lua: no engine module.
local Rematch = {}

-- pret's TRAINER_BATTLE_* types a person's own battle has when it is an
-- ordinary one: SINGLE, the two CONTINUE_SCRIPT ones, DOUBLE and its two.
-- Left out: NO_INTRO_TEXT (3, the battles inside a scene), the games' own
-- rematches (5, 7) and the Battle Pyramid's (9).
Rematch.TYPES = { [0] = true, [1] = true, [2] = true, [4] = true, [6] = true, [8] = true }

-- FireRed and LeafGreen's gap in a trainer's teams.
Rematch.GAP = 0xFFFF

-- Maps with their own rules, by name.
Rematch.FACILITIES = {
  "BATTLE_FRONTIER", "BATTLE_PYRAMID", "BATTLE_TOWER", "BATTLE_TENT", "TRAINER_HILL", "TRAINER_TOWER",
}

function Rematch.isFacility(map)
  for _, name in ipairs(Rematch.FACILITIES) do
    if tostring(map):find(name, 1, true) then return true end
  end
  return false
end

-- Does TRAINERS cover this person?  `trainer` = { id, class, type, map };
-- `bosses` is the game's resolver (src/Bosses.lua).
function Rematch.covers(trainer, bosses)
  if not trainer.id or not Rematch.TYPES[trainer.type] then return false end
  if Rematch.isFacility(trainer.map) or bosses:untouched(trainer.id) then return false end
  return not bosses:isBoss(trainer.id, trainer.class)
end

-- The team a rematch brings: the last of the trainer's teams (`teams`, ids
-- in the game's order; 0 and numbers no trainer has are gaps) that
-- `beaten(id)` says the player has won against, else the first one's `id`.
function Rematch.lastBeaten(id, teams, beaten)
  local last = id
  for _, team in ipairs(teams or {}) do
    if team ~= 0 and team ~= Rematch.GAP and beaten(team) then last = team end
  end
  return last
end

return Rematch
