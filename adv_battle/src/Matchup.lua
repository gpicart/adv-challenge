-- How a move fares against a foe, by the types the battle has now.
--
-- Pure Lua: the engine's parts come in.  `foe` is { type1, type2, identified
-- (Foresight), floats, ability (nil until it is known) }.
local Matchup = {}
Matchup.__index = Matchup

-- What an ability takes with no harm.
local ABSORBS = { VOLT_ABSORB = "ELECTRIC", WATER_ABSORB = "WATER", FLASH_FIRE = "FIRE", LEVITATE = "GROUND" }
local BY_WEATHER = { RAIN = "WATER", SAND = "ROCK", SUN = "FIRE", HAIL = "ICE" }

local function effects(ids, ...)
  local set = {}
  for _, name in ipairs({ ... }) do set[ids[name]] = true end
  return set
end

-- `engine`: Types, EffectIds.
function Matchup.new(engine)
  local ids = engine.EffectIds
  return setmetatable({
    Types = engine.Types, weatherBall = ids.WEATHER_BALL,
    -- Their damage has no type, or, Hidden Power's, one the game does not tell.
    silent = effects(ids, "HIDDEN_POWER", "FUTURE_SIGHT", "BEAT_UP", "BIDE"),
    -- Their damage is the same against every type that they can hurt.
    fixed = effects(ids, "OHKO", "SUPER_FANG", "DRAGON_RAGE", "LEVEL_DAMAGE", "PSYWAVE", "SONICBOOM", "COUNTER",
      "MIRROR_COAT", "ENDEAVOR"),
  }, Matchup)
end

function Matchup:typeOf(move, weather)
  local own = BY_WEATHER[weather]
  if own and tonumber(move.effect) == self.weatherBall then return self.Types.ID[own] end
  return tonumber(move.type) or 0
end

local function isImmune(self, kind, foe)
  local ID = self.Types.ID
  return foe.floats and kind == ID.GROUND or foe.ability ~= nil and ABSORBS[foe.ability] ~= nil
    and ID[ABSORBS[foe.ability]] == kind
end

local function named(product)
  if product >= 4 then return "super2" elseif product > 1 then return "super" end
  if product <= 0.25 then return "weak2" elseif product < 1 then return "weak" end
  return "same"
end

-- "super2" (x4), "super", "same" (normal damage), "weak", "weak2" (x1/4),
-- "none"; nil for a move there is nothing to say of.
function Matchup:of(move, foe, weather)
  local effect = tonumber(move.effect)
  if (tonumber(move.power) or 0) == 0 or self.silent[effect] then return nil end
  local kind = self:typeOf(move, weather)
  local _, flags, product = self.Types.typeCalc(kind, foe.type1, foe.type2, nil, foe.identified)
  if flags.immune or isImmune(self, kind, foe) then return "none" end
  if self.fixed[effect] then return "same" end
  if foe.ability == "WONDER_GUARD" and product <= 1 then return "none" end
  return named(product)
end

return Matchup
