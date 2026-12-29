-- How each Pokemon of the foe's team is, for the balls over its box: the ones
-- in battle as their boxes show them, so a ball goes grey when the bar is
-- empty and not before.
local FoeTeam = {}
FoeTeam.__index = FoeTeam

-- `engine`: Anim, Healthbox.
function FoeTeam.new(engine) return setmetatable({ engine = engine }, FoeTeam) end

local function look(hp, ailing) return hp <= 0 and "faint" or ailing and "status" or "ok" end

local function benched(mon)
  local status = mon.status
  return look(tonumber(mon.hp) or 0, status ~= nil and status ~= 0 and status ~= "")
end

function FoeTeam:inBattle(id, battler)
  local engine = self.engine
  local _, hp = engine.Anim.displayHpRatio(id, battler)
  return look(hp, engine.Healthbox.shownAilment(engine.Anim.present(id), battler) > 0)
end

-- The foes in battle, by their place in the team.
local function active(state)
  local foes = {}
  for _, id in ipairs(state.double and { 1, 3 } or { 1 }) do
    local battler = id == 1 and state.enemy or state.battlers and state.battlers[id]
    if battler and battler.partyIndex and not (state.absent and state.absent[id]) then
      foes[battler.partyIndex] = { id = id, battler = battler }
    end
  end
  return foes
end

-- "ok", "status" or "faint" of each one, in the team's order; nil against a
-- wild Pokemon.  `half`: how many are the first trainer's, when they are two.
function FoeTeam:of(state)
  if state.wild or state.safari or #(state.foeParty or {}) == 0 then return nil end
  local foes, team = active(state), { half = state.trainerB and state.foeHalf or nil }
  for i, mon in ipairs(state.foeParty) do
    local foe = foes[i]
    team[i] = foe and self:inBattle(foe.id, foe.battler) or benched(mon)
  end
  return team
end

return FoeTeam
