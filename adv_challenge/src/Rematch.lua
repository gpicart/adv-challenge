-- REMATCH: which beaten trainers fight again, and with which of their teams
-- (docs/dev/challenge-plan.md, "Rematches").  The talk itself is
-- src/RematchTalk.lua, and what is the gym leaders' own src/LeaderRematch.lua.
--
-- Pure Lua: no engine module.
local Rematch = {}

-- pret's TRAINER_BATTLE_* types a person's own battle has when it is an
-- ordinary one: SINGLE, the two CONTINUE_SCRIPT ones, DOUBLE and its two.
-- Left out: NO_INTRO_TEXT (3, the battles inside a scene, but a leader's), the games' own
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

-- What kind of rematch this person has: "trainer", "leader" or nil for none.
-- `trainer` = { id, class, type, map }; `bosses` is the game's resolver
-- (src/Bosses.lua).
function Rematch.kind(trainer, bosses)
  if not trainer.id or Rematch.isFacility(trainer.map) or bosses:untouched(trainer.id) then return nil end
  if bosses:isLeader(trainer.class) then return "leader" end
  if not Rematch.TYPES[trainer.type] then return nil end
  return not bosses:isBoss(trainer.id, trainer.class) and "trainer" or nil
end

-- The number and type of the leader's battle in the script `key` or in one it
-- jumps to, the nearest first, or nil.  `scripts`: { [key] = rows }, a jump
-- being a row with a `target`; `isLeader(number)`.
function Rematch.leaderBattle(scripts, key, isLeader)
  local queue, seen = { key }, { [key or false] = true }
  for _, script in ipairs(queue) do
    for _, row in ipairs(scripts[script] or {}) do
      local id = row.op == "trainerbattle" and tonumber(row.trainer or row[1])
      if id and isLeader(id) then return id, tonumber(row.type) end
      if row.target and not seen[row.target] then
        seen[row.target] = true
        queue[#queue + 1] = row.target
      end
    end
  end
  return nil
end

-- Does REMATCH's value ("off", "trainers", "all") cover that kind?
function Rematch.covers(value, kind)
  return kind ~= nil and (value == "all" or (value == "trainers" and kind == "trainer"))
end

-- Is this number of a trainer's list a team, not a gap?
function Rematch.isTeam(team) return team ~= 0 and team ~= Rematch.GAP end

-- The team a rematch brings: the last of the trainer's teams (`teams`, ids
-- in the game's order; 0 and numbers no trainer has are gaps) that
-- `beaten(id)` says the player has won against, else the first one's `id`.
function Rematch.lastBeaten(id, teams, beaten)
  local last = id
  for _, team in ipairs(teams or {}) do
    if Rematch.isTeam(team) and beaten(team) then last = team end
  end
  return last
end

return Rematch
