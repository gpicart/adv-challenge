-- What adv_difficulty has to know of adv_moves' new moves, by the engine's
-- names.  The engine gives all of them battle effect 0, so whatever
-- src/Sets.lua reads from an effect's number is written here instead.
-- Without adv_moves (or with its NEW MOVES off) no Pokemon knows any of
-- them, and none of this is read.
local NewMoves = {}

local function set(words)
  local out = {}
  for word in words:gmatch("%S+") do out[word] = true end
  return out
end

NewMoves.IS = set([[
  PIXIE_SLAP SPIRIT_BREAK PLAY_ROUGH DISARM_VOICE DRAININGKISS DAZZLINGLEAM MOONBLAST
  NIGHT_SLASH SUCKER_PUNCH SNARL DARK_PULSE NASTY_PLOT FOUL_PLAY HONE_CLAWS
  DRAIN_PUNCH CLOSE_COMBAT VACUUM_WAVE AURA_SPHERE FOCUS_BLAST
  PSYCHO_CUT ZEN_HEADBUTT PSYSTRIKE TRICK_ROOM
  BULLET_PUNCH IRON_HEAD MIRROR_SHOT FLASH_CANNON GYRO_BALL
  SOUL_WISP SHADOW_SNEAK SHADOW_CLAW PHANTOMFORCE HEX
  BRAVE_BIRD AIR_SLASH HURRICANE ROOST ACROBATICS
  BUG_BITE X_SCISSOR BUG_BUZZ U_TURN STRUGGLE_BUG
  POISON_JAB GUNK_SHOT VENOSHOCK TOXIC_SPIKES
  BULLDOZE EARTH_POWER STONE_EDGE POWER_GEM
  DUAL_CHOP DRAGON_PULSE DRACO_METEOR
  ICE_SHARD ICE_FANG ICICLE_CRASH TRIPLE_AXEL
  FLAME_CHARGE FIRE_FANG FLARE_BLITZ LAVA_PLUME
  AQUA_JET LIQUIDATION AQUA_TAIL WAVE_CRASH SCALD
  THUNDER_FANG WILD_CHARGE DISCHARGE VOLT_SWITCH
  SEED_BOMB POWER_WHIP ENERGY_BALL GIGA_IMPACT SHELL_SMASH
]])

-- What a move is worth against its power, as Sets.FACTOR.
NewMoves.FACTOR = {
  CLOSE_COMBAT = 0.85, FLARE_BLITZ = 0.85, BRAVE_BIRD = 0.85, WAVE_CRASH = 0.85, WILD_CHARGE = 0.9,
  DRACO_METEOR = 0.65,                                   -- halves its own Sp. Atk
  DUAL_CHOP = 2, TRIPLE_AXEL = 5,                        -- several hits
  DRAIN_PUNCH = 1.15, DRAININGKISS = 1.2, SNARL = 1.1,
  AQUA_JET = 1.15, ICE_SHARD = 1.15, BULLET_PUNCH = 1.15, SHADOW_SNEAK = 1.15, VACUUM_WAVE = 1.15,
  SUCKER_PUNCH = 0.6, FOUL_PLAY = 0.9, PHANTOMFORCE = 0.5, U_TURN = 0.8, VOLT_SWITCH = 0.8,
}
-- As Sets.NEVER: a turn lost to recharge.
NewMoves.NEVER = set("GIGA_IMPACT")
-- As Sets.WEAK: they need a plan the AI does not have.
NewMoves.WEAK = set("HONE_CLAWS TRICK_ROOM TOXIC_SPIKES")

-- The power the badges' cap sees, for a move that hits harder than its
-- number says (docs/dev/challenge-plan.md, "Difficulty").
NewMoves.CAP_POWER = { DUAL_CHOP = 80, TRIPLE_AXEL = 120, ACROBATICS = 110 }

-- Badges from which a new move may come from a TM or a tutor: the shops
-- sell the first ones after the first leader.
NewMoves.TAUGHT_BADGES = 1

function NewMoves.capPower(move, power)
  return NewMoves.CAP_POWER[move] or power
end

return NewMoves
