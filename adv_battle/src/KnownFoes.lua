-- What the player knows of a foe: its species, once caught or once one of
-- them has fainted in front of them, and its ability, once the battle names it.
--
-- Pure Lua.  `store` is mod.save; `isCaught(species)` asks the Pokedex.
local KnownFoes = {}
KnownFoes.__index = KnownFoes

KnownFoes.PREFIX = "fainted."

function KnownFoes.new(store, isCaught)
  return setmetatable({ store = store, isCaught = isCaught, named = setmetatable({}, { __mode = "k" }) }, KnownFoes)
end

local function speciesOf(battler)
  return tonumber(battler.mon and battler.mon.species or battler.species)
end

function KnownFoes:fainted(battler)
  local species = battler.side == "enemy" and speciesOf(battler)
  if species then self.store:set(KnownFoes.PREFIX .. species, true) end
end

-- One transformed is as the player's own.
function KnownFoes:isKnown(battler)
  if battler.expTransform then return true end
  local species = speciesOf(battler)
  if not species then return false end
  return self.store:get(KnownFoes.PREFIX .. species, false) == true or self.isCaught(species) or false
end

-- The battle's text said this battler's ability, `ability` by its name.
function KnownFoes:name(battler, ability)
  if battler and battler.mon then self.named[battler.mon] = ability end
end

-- `ability` if that is the one that was named: it can have changed since.
function KnownFoes:abilityOf(battler, ability)
  return ability and self.named[battler.mon] == ability and ability or nil
end

-- Listens to each battle's adapter: its text, which carries the ability it
-- tells of, and who faints (the event battle.fainted has no species number).
function KnownFoes:listen(Adapter)
  local own = Adapter.new
  Adapter.new = function(...)
    local adapter = own(...)
    local say, faint = adapter.sayText, adapter.emitFaint
    adapter.emitFaint = function(this, battler, ...)
      if battler then self:fainted(battler) end
      return faint(this, battler, ...)
    end
    adapter.sayText = function(this, id, fill, ...)
      local holder = type(fill) == "table" and fill.defAbility and fill.def
      if type(holder) == "table" then self:name(holder, this:abilityOf(holder)) end
      return say(this, id, fill, ...)
    end
    return adapter
  end
end

return KnownFoes
