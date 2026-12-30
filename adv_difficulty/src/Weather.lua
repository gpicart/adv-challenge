-- SHARP's weather (docs/dev/challenge-plan.md, "AI").
--
-- The game's scripts judge Sunny Day, Rain Dance, Sandstorm and Hail by the
-- user alone (its HP, the weather there is, Swift Swim, Chlorophyll), never
-- by its team, so a sun team hardly ever sets the sun.  On SHARP (and so on
-- HARD and ULTRA) the move goes first when all of this holds:
--
--   * another weather, or none, is on;
--   * two or more of the enemy's Pokemon still standing gain from it
--     (Weather.gains);
--   * the user has half its HP or more;
--   * it has no sure knock-out to take, and no Pokemon of the player's that
--     is faster has one on it.
--
-- What the AI knows of the player is what the switches read
-- (src/Switches.lua).
local Weather = {}

-- The weather each move effect brings, as Rules.weather.kind names it.
Weather.OF_EFFECT = { [115] = "SAND", [136] = "RAIN", [137] = "SUN", [164] = "HAIL" }
Weather.TEAM = 2

-- Type numbers (src/core/game3/battle/types.lua).
local GROUND, ROCK, STEEL, FIRE, WATER, ICE = 4, 5, 8, 10, 11, 15
local GAINS = {
  SUN = { attack = FIRE, moves = { SOLARBEAM = true },
    abilities = { CHLOROPHYLL = true, SOLAR_POWER = true, HARVEST = true } },
  RAIN = { attack = WATER, moves = { THUNDER = true },
    abilities = { SWIFT_SWIM = true, DRY_SKIN = true, HYDRATION = true } },
  SAND = { types = { [GROUND] = true, [ROCK] = true, [STEEL] = true },
    abilities = { SAND_RUSH = true, SAND_FORCE = true } },
  HAIL = { types = { [ICE] = true }, abilities = {} },
}

Weather.stats = { first = 0 }

function Weather.resetStats() Weather.stats = { first = 0 } end

local function hp(b) return tonumber(b and b.mon and b.mon.hp) or 0 end
local function maxHp(b) return tonumber(b and b.mon and b.mon.maxHp) or 0 end

-- Does this battler gain from the weather?  Sun and rain: an attack they
-- raise or make better; sandstorm and hail: a type they do not hurt.  In any,
-- an ability that is good for it there.
function Weather.gains(env, kind, b)
  local gain = GAINS[kind]
  if gain.abilities[env.ability(b)] then return true end
  if gain.types then return gain.types[b.type1] or gain.types[b.type2] or false end
  for _, num in ipairs(env.ownAttacks(b)) do
    local name, kindOf, power = env.move(num)
    if power ~= 0 and (kindOf == gain.attack or gain.moves[name]) then return true end
  end
  return false
end

local function teamGains(env, st, user, kind)
  local count = 0
  for _, b in ipairs(env.team(st, user)) do
    if hp(b) > 0 and Weather.gains(env, kind, b) then count = count + 1 end
  end
  return count >= Weather.TEAM
end

local function knocksOut(env, st, attacker, defender, moves)
  for _, move in ipairs(moves) do
    if env.damage(st, attacker, defender, move) >= hp(defender) then return true end
  end
  return false
end

-- Has the user a turn to spend?
local function hasTime(env, st, b, p)
  if hp(b) * 2 < maxHp(b) then return false end
  for _, foe in ipairs(env.foes(st, b, p)) do
    if knocksOut(env, st, b, foe, env.ownAttacks(b)) then return false end
    if env.speed(st, b) < env.speed(st, foe) and knocksOut(env, st, foe, b, env.threatMoves(st, foe)) then
      return false
    end
  end
  return true
end

-- Is the move worth the turn now?
function Weather.worth(env, st, b, p, kind)
  if not p or hp(p) <= 0 or hp(b) <= 0 then return false end
  return env.weather(st) ~= kind and teamGains(env, st, b, kind) and hasTime(env, st, b, p)
end

-- Puts the weather move over the others in the engine's `scores`.
function Weather.apply(env, st, b, p, scores, bad)
  for slot = 1, 4 do
    local num = tonumber(b.mon and b.mon.moves and b.mon.moves[slot]) or 0
    local kind = num ~= 0 and not (bad and bad[slot]) and Weather.OF_EFFECT[env.effect(num)]
    if kind and Weather.worth(env, st, b, p, kind) then
      local top = 0
      for other = 1, 4 do top = math.max(top, tonumber(scores[other]) or 0) end
      scores[slot] = top + 1
      Weather.stats.first = Weather.stats.first + 1
      return
    end
  end
end

-- What the rule reads, on the engine: `Switches` is src/Switches.lua, `Sides`
-- src/Sides.lua.
function Weather.env(Switches, Sides)
  local eng = Switches.env()
  local env = Switches.healEnv(eng)
  local Rules = require("src.core.game3.battle.rules")
  local G3 = require("src.mods.Gen3Compat")
  local Pokemon = require("src.core.game3.pokemon")
  env.threatMoves, env.foes, env.partner = Switches.threatMoves, Sides.foes, Sides.partner
  function env.weather(st) return Rules.weather.kind(st.weather) end
  function env.effect(num)
    local ok, row = pcall(eng.Moves.get, num)
    return ok and row and tonumber(row.effect) or 0
  end
  function env.move(num)
    local ok, row = pcall(eng.Moves.get, num)
    return G3.moveName(num), ok and row and row.type, ok and row and tonumber(row.power) or 0
  end
  function env.ability(b)
    local name = tonumber(b.ability) and Pokemon.abilityName(b.ability) or b.ability
    return (tostring(name or ""):upper():gsub(" ", "_"))
  end
  function env.team(st, user)
    local out, side = {}, Sides.isPlayers(user) and "player" or "enemy"
    for i, mon in ipairs(Sides.party(st, user)) do
      out[i] = eng.State.makeBattler(mon, side, { id = user.id, partyIndex = i, st = st })
    end
    return out
  end
  return env
end

-- Wraps the engine's layer step, as src/Screens.lua does.
function Weather.install(ModBattle, sharpFor, env)
  if type(ModBattle) ~= "table" or type(ModBattle.applyLayers) ~= "function" then return false end
  if ModBattle._advChallengeWeather then return true end
  local original = ModBattle.applyLayers
  ModBattle._advChallengeWeather = true
  ModBattle.applyLayers = function(st, b, target, rng, scores, bad)
    original(st, b, target, rng, scores, bad)
    if type(st) ~= "table" or type(scores) ~= "table" or not sharpFor(st) then return end
    local ok, why = pcall(Weather.apply, env, st, b, target, scores, bad)
    if not ok then Weather.lastError = why end
  end
  return true
end

return Weather
