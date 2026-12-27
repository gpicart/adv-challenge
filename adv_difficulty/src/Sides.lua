-- Whose side a battler is on, for the AI's rules: they are written for "the
-- user" and "its target", so that they serve either of two foes in a double
-- battle as well as the enemy of a single one.
--
-- Pure Lua, over the engine's battle state (src/core/game3/battle/state.lua):
-- a battler's `side` is "enemy" or "player".
local Sides = {}

local NONE = {}

function Sides.isPlayers(b) return b ~= nil and b.side == "player" end

local function pick(b, players, foes)
  if Sides.isPlayers(b) then return players or NONE end
  return foes or NONE
end

-- The field of a battler's own side (screens, Wish...), and of the other's.
function Sides.own(st, b) return pick(b, st.playerSide, st.enemySide) end
function Sides.other(st, b) return pick(b, st.enemySide, st.playerSide) end

-- The party a battler comes from.
function Sides.party(st, b) return pick(b, st.playerParty, st.foeParty) end

-- The Pokemon a battler has in front, still standing: `target` alone in a
-- single battle, up to two in a double one.
function Sides.foes(st, b, target)
  if not st.double then return { target } end
  local out = {}
  for id = Sides.isPlayers(b) and 1 or 0, 3, 2 do
    local foe = st.battlers and st.battlers[id]
    local absent = st.absent and st.absent[id]
    if foe and not absent and (tonumber(foe.mon and foe.mon.hp) or 0) > 0 then out[#out + 1] = foe end
  end
  return out
end

-- The Pokemon that fights beside a battler, while it stands.
function Sides.partner(st, b)
  for _, mate in ipairs(st.double and Sides.foes(st, { side = Sides.isPlayers(b) and "enemy" or "player" }) or {}) do
    if mate ~= b then return mate end
  end
end

return Sides
