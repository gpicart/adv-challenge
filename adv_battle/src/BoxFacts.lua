-- What a box says about its Pokemon, read from the engine as its own boxes
-- read it: the numbers being animated, not the final ones.
local BoxFacts = {}
BoxFacts.__index = BoxFacts

-- `engine`: Anim, Healthbox, State, Pokemon, ModBattle, LevelDisplay,
-- RomText, Runtime.
function BoxFacts.new(engine)
  return setmetatable({ engine = engine, caught = setmetatable({}, { __mode = "k" }) }, BoxFacts)
end

-- Whether any stat is up, and any down.
function BoxFacts.stages(battler)
  local up, down = false, false
  for _, stage in pairs(battler.stages or {}) do
    stage = tonumber(stage) or 0
    up, down = up or stage > 0, down or stage < 0
  end
  return up, down
end

-- A Nidoran's name says it already, as the game has it.
local NIDORAN = { [29] = true, [32] = true }

function BoxFacts:gender(mon)
  local species = tonumber(mon.species or mon.speciesId)
  local gender = mon.gender or species and self.engine.Pokemon.gender(species, mon.personality)
  if gender ~= "M" and gender ~= "F" then return nil end
  local own = mon.nickname == nil or mon.nickname == "" or mon.nickname == mon.name
  return not (NIDORAN[species] and own) and gender or nil
end

-- The Pokemon Tower's ghost says nothing but GHOST until it is unveiled.
function BoxFacts.isVeiled(state, id, present)
  return id == 1 and state.ghostBattle and not state.ghostUnveiled and not (present and present.ghostUnveiled)
end

function BoxFacts:isCaught(state, battler)
  local seen, species = self.caught[battler], battler.species
  if not seen or seen.species ~= species or seen.mon ~= battler.mon then
    seen = { species = species, mon = battler.mon,
      is = self.engine.Healthbox.shouldShowCaughtMarker(state, battler) }
    self.caught[battler] = seen
  end
  return seen.is
end

function BoxFacts:showsLevel(mon, id)
  local side = id % 2 == 0 and "player" or "enemy"
  return self.engine.LevelDisplay.visible(mon, "battle." .. side, self.engine.Runtime._game)
end

-- `id` 0 to 3, even ones the player's side.
function BoxFacts:of(state, id, battler)
  local engine, mon = self.engine, battler.mon or {}
  local present = engine.Anim.present(id)
  local veiled = BoxFacts.isVeiled(state, id, present)
  local _, hp, max = engine.Anim.displayHpRatio(id, battler)
  local up, down = BoxFacts.stages(battler)
  return {
    name = engine.State.displayName(battler),
    level = self:showsLevel(mon, id) and (present and present.displayLevel or mon.level) or nil,
    hp = math.floor(tonumber(hp) or 0), max = math.max(1, math.floor(tonumber(max) or 1)),
    ailment = engine.Healthbox.shownAilment(present, battler),
    label = battler.modStatus and engine.ModBattle.label(battler) or nil,
    gender = not veiled and self:gender(mon) or nil,
    shiny = not veiled and engine.Pokemon.isShiny(mon) or false,
    caught = id == 1 and self:isCaught(state, battler),
    up = up, down = down,
    exp = id == 0 and engine.Anim.displayExpRatio(id, battler) or nil,
    asText = engine.Healthbox.hpTextShown(state, id),
  }
end

return BoxFacts
