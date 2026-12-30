-- IDLE ANIMS: while the player chooses, each Pokemon does the animation of its
-- entrance again, one at a time, without its cry.
--
-- The engine plays that animation itself (MonAnimBattle), moving what it draws
-- of the Pokemon.  Only Emerald has them: without its data none starts.  The
-- moves' animations move the same things, so whatever is still playing when
-- the menu closes is put back in its place at once.
local IdleAnims = {}
IdleAnims.__index = IdleAnims

-- Seconds between two times of the same Pokemon, whatever the game's speed.
IdleAnims.EVERY = 6

-- Where the player is choosing, and where one may start: a target blinks, and
-- a message is read in no time.
local CHOOSING = { menu = true, moves = true, target = true, selmsg = true }
local STARTS = { menu = true, moves = true }
local STILL = { SLP = true, FRZ = true }

-- `parts`: Anim, BattleUi, MonAnim, MonAnimBattle, State, statusOf(battler),
-- isVeiled(state, id), clock(), isOn().
function IdleAnims.new(parts)
  parts.playing, parts.last = {}, 0
  return setmetatable(parts, IdleAnims)
end

-- Whether this one is on the screen, awake, and as it is.
function IdleAnims:canMove(state, id)
  local battler, present = self.State.battler(state, id), self.Anim.present(id)
  if not (battler and present) or state.absent and state.absent[id] then return false end
  if present.visible == false or present.battlerInvisible or present.invisible then return false end
  if present.substitute then return false end
  if (tonumber(battler.mon and battler.mon.hp) or 0) <= 0 then return false end
  return not STILL[self.statusOf(battler)] and not self.isVeiled(state, id)
end

-- The next one after the last that moved, and how many can.
function IdleAnims:nextOne(state)
  local first, count = nil, 0
  for step = 1, 4 do
    local id = (self.last + step) % 4
    if self:canMove(state, id) then first, count = first or id, count + 1 end
  end
  return first, count
end

function IdleAnims:start(state, id)
  local kind = id % 2 == 0 and "back" or "front"
  local sprite = self.MonAnimBattle.start(id, kind, { st = state, noCry = true })
  self.playing[id] = sprite and { sprite = sprite, present = self.Anim.present(id) } or nil
  self.last = id
end

-- Every one still moving, back in its place.
function IdleAnims:settle()
  local active = self.MonAnimBattle._active
  for id, one in pairs(self.playing) do
    if active[one.present] == one.sprite then
      self.MonAnim.stop(one.sprite)
      active[one.present] = nil
      self.MonAnimBattle.apply(one.present, self.MonAnim.newSprite(one.sprite.species))
    end
    self.playing[id] = nil
  end
end

-- After each frame of the battle's menus.
function IdleAnims:update()
  local state, mode = self.BattleUi._st, self.BattleUi._mode
  if not (state and CHOOSING[mode] and self.isOn()) then
    self.due = nil
    return self:settle()
  end
  local now = self.clock()
  local id, count = self:nextOne(state)
  if not id then return end
  self.due = self.due or now + IdleAnims.EVERY / count
  if now < self.due or not STARTS[mode] then return end
  self:start(state, id)
  self.due = now + IdleAnims.EVERY / count
end

function IdleAnims:install()
  local Ui = self.BattleUi
  local own = Ui.handleInput
  Ui.handleInput = function(...)
    local taken = own(...)
    self:update()
    return taken
  end
end

return IdleAnims
