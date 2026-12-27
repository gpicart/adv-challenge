-- SHARP's rule for healing items (docs/dev/challenge-plan.md, "AI", PR 4).
--
-- The game's item code (src/core/game3/battle/ai_items.lua, pret's
-- ShouldUseItem) heals under a quarter of HP, or as soon as a Potion fits,
-- whatever the player's Pokemon can do next.  On SHARP (and so on HARD and
-- ULTRA) the AI keeps the item when the heal is wasted:
--
--   * FINISH: the enemy is at least as fast and one of its attacks knocks
--     the player's Pokemon out at the lowest roll: it attacks instead;
--   * WASTED: a move the player's Pokemon has used this battle still knocks
--     the healed enemy out at the lowest roll.
--
-- The item stays in the trainer's bag for a later turn.  What the AI knows
-- of the player is what the switches read (src/Switches.lua), but only the
-- moves it saw, never one it assumes.
local Heals = {}

-- AiItems.TYPE: FULL_RESTORE = 1, HEAL_HP = 2.
Heals.FULL_RESTORE, Heals.HEAL_HP = 1, 2
-- pret's HP params: full, half, level-up amount (Rare Candy, not a heal).
Heals.FULL, Heals.HALF = 0xFF, 0xFE

Heals.stats = { finish = 0, wasted = 0 }

function Heals.resetStats() Heals.stats = { finish = 0, wasted = 0 } end

local function hp(b) return tonumber(b and b.mon and b.mon.hp) or 0 end
local function maxHp(b) return tonumber(b and b.mon and b.mon.maxHp) or 0 end

-- The trainer's bag before the game's code spends an item, to put it back.
function Heals.snapshot(st)
  local h = st and st._aiHistory
  if not h or type(h.items) ~= "table" then return nil end
  local items = {}
  for i = 1, 4 do items[i] = h.items[i] end
  return items
end

function Heals.restore(st, items)
  local h = st and st._aiHistory
  if not h or not items then return end
  for i = 1, 4 do h.items[i] = items[i] end
end

-- The enemy's HP once the item is used, or nil for anything but a heal.
-- `param(item)` is the item's HP param (AiItems.hpParam of its effect).
function Heals.healedHp(act, b, param)
  local top = maxHp(b)
  if act.aiItemType == Heals.FULL_RESTORE then return top end
  if act.aiItemType ~= Heals.HEAL_HP then return nil end
  local p = tonumber(param(act.item)) or 0
  local amount
  if p == Heals.FULL then amount = top
  elseif p == Heals.HALF then amount = math.floor(top / 2)
  elseif p > 0 and p < 0xFD then amount = p
  else return nil end
  return math.min(top, hp(b) + amount)
end

-- Does it have a knock-out to take first on one of `foes`?
local function finishes(env, st, e, foes)
  for _, p in ipairs(foes) do
    for _, mv in ipairs(env.speed(st, e) >= env.speed(st, p) and env.ownAttacks(e) or {}) do
      if env.damage(st, e, p, mv) >= hp(p) then return true end
    end
  end
  return false
end

-- Why the heal of `e`, facing `foes`, is wasted ("finish" or "wasted"), or nil.
--   env  { damage(st, attacker, defender, move) at the lowest roll,
--          speed(st, b), ownAttacks(b), shownMoves(st, p), param(item) }
function Heals.why(env, st, act, e, foes)
  if type(act) ~= "table" or act.kind ~= "item" then return nil end
  local healed = Heals.healedHp(act, e, env.param)
  if not healed then return nil end
  if finishes(env, st, e, foes) then return "finish" end
  for _, p in ipairs(foes) do
    for _, mv in ipairs(env.shownMoves(st, p)) do
      if env.damage(st, p, e, mv) >= healed then return "wasted" end
    end
  end
  return nil
end

return Heals
