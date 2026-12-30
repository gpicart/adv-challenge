-- What the engine's damage number leaves out (docs/dev/challenge-plan.md,
-- "AI").  Damage.calc takes the weather and the screens from its caller, and
-- the abilities that stop an attack are checked in the battle, not in it.
-- Every rule of the AI that counts damage goes through Switches.damage,
-- which asks here.
local Field = {}

-- The attack type an ability stops, by number (battle/types.lua).
local STOPS = { VOLT_ABSORB = 13, WATER_ABSORB = 11, FLASH_FIRE = 10, LEVITATE = 4 }
local STRUGGLE = 165

-- The modules it reads, on the engine.
function Field.env()
  return {
    Rules = require("src.core.game3.battle.rules"),
    Types = require("src.core.game3.battle.types"),
    sounds = require("src.core.game3.battle.abilities").SOUND_MOVES or {},
    pair = function(st, b) return require("src.core.game3.battle.state").countPresentOnSide(st, b.side) == 2 end,
  }
end

-- Does the defender's ability stop an attack of this type?  `num` is nil
-- for an attack the AI only assumes.
function Field.stopped(env, adapter, defender, num, moveType)
  local ability = adapter:abilityOf(defender)
  if not ability or num == STRUGGLE then return false end
  if STOPS[ability] then return STOPS[ability] == moveType end
  if ability == "SOUNDPROOF" then return num ~= nil and env.sounds[num] or false end
  if ability ~= "WONDER_GUARD" then return false end
  local _, flags = env.Types.typeCalc(moveType, defender.type1, defender.type2, nil, defender.expIdentified)
  return not (flags and flags.super)
end

-- Telepathy: the attacks of its own partner do not reach it.
function Field.outOfTheWay(adapter, attacker, defender)
  return attacker ~= defender and attacker.side ~= nil and attacker.side == defender.side
    and adapter:abilityOf(defender) == "TELEPATHY"
end

-- The move target that reaches both Pokemon of the other side.
local BOTH = 8

-- Adds the weather, the defender's screens and, in a double battle, what two
-- on its side change (a screen stops a third, a move at both does half) to
-- Damage.calc's options.  `row` is the move's.
function Field.fill(env, st, adapter, defender, opts, row)
  local side = adapter:ownSide(defender) or {}
  opts.weather = env.Rules.weather.effective(st, adapter)
  opts.reflect = (tonumber(side.expReflectTurns) or 0) > 0
  opts.lightScreen = (tonumber(side.expLightScreenTurns) or 0) > 0
  if st.double and env.pair(st, defender) then
    opts.doubleScreens = true
    opts.spread = tonumber(row and row.target) == BOTH
  end
  return opts
end

return Field
