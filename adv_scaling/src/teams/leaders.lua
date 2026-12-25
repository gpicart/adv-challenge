-- The gym leaders' rematch teams (REMATCH on ALL) where the ROM has none:
-- Ruby and Sapphire (`rs`), FireRed and LeafGreen (`frlg`).  Emerald brings
-- its own.  Written with src/shared/Rows.lua, by the leader's trainer id, in
-- slot order; each slot's level is `levels`'.
-- gpicart approved every team as a table (2026-12-25).
local mon = require((...):gsub("teams%.leaders$", "shared.Rows")).mon

local rs = {
  levels = { 55, 55, 56, 56, 57, 58 },
  [265] = { -- ROXANNE
    mon("NOSEPASS", { "EARTHQUAKE", "ROCK_SLIDE", "THUNDER_WAVE", "THUNDERBOLT" }),
    mon("GOLEM", { "EARTHQUAKE", "ROCK_SLIDE", "DOUBLE_EDGE", "EXPLOSION" }),
    mon("RELICANTH", { "SURF", "ANCIENTPOWER", "EARTHQUAKE", "YAWN" }),
    mon("CRADILY", { "GIGA_DRAIN", "ANCIENTPOWER", "RECOVER", "TOXIC" }),
    mon("ARMALDO", { "SWORDS_DANCE", "ROCK_SLIDE", "EARTHQUAKE", "AERIAL_ACE" }),
    mon("AGGRON", { "ROCK_TOMB", "EARTHQUAKE", "DOUBLE_EDGE", "IRON_TAIL" }),
  },
  [266] = { -- BRAWLY
    mon("MACHAMP", { "BRICK_BREAK", "EARTHQUAKE", "ROCK_SLIDE", "BULK_UP" }, { ability = "GUTS" }),
    mon("MEDICHAM", { "HI_JUMP_KICK", "PSYCHIC", "SHADOW_BALL", "FAKE_OUT" }, { ability = "PURE_POWER" }),
    mon("BRELOOM", { "SPORE", "SKY_UPPERCUT", "GIGA_DRAIN", "LEECH_SEED" }),
    mon("HERACROSS", { "BRICK_BREAK", "EARTHQUAKE", "ROCK_TOMB", "BULK_UP" }, { ability = "GUTS" }),
    mon("BLAZIKEN", { "FLAMETHROWER", "SKY_UPPERCUT", "ROCK_SLIDE", "EARTHQUAKE" }),
    mon("HARIYAMA", { "CROSS_CHOP", "EARTHQUAKE", "KNOCK_OFF", "BULK_UP" }, { ability = "THICK_FAT" }),
  },
  [267] = { -- WATTSON
    mon("ELECTRODE", { "THUNDERBOLT", "EXPLOSION", "LIGHT_SCREEN", "TAUNT" }),
    mon("RAICHU", { "THUNDERBOLT", "THUNDER_WAVE", "BRICK_BREAK", "DIG" }),
    mon("LANTURN", { "SURF", "THUNDERBOLT", "ICE_BEAM", "CONFUSE_RAY" }, { ability = "VOLT_ABSORB" }),
    mon("AMPHAROS", { "THUNDERBOLT", "THUNDER_WAVE", "BRICK_BREAK", "LIGHT_SCREEN" }),
    mon("MAGNETON", { "THUNDERBOLT", "TRI_ATTACK", "THUNDER_WAVE", "SCREECH" }, { ability = "MAGNET_PULL" }),
    mon("MANECTRIC", { "THUNDERBOLT", "CRUNCH", "THUNDER_WAVE", "IRON_TAIL" }),
  },
  [268] = { -- FLANNERY
    mon("NINETALES", { "SUNNY_DAY", "FLAMETHROWER", "WILL_O_WISP", "CONFUSE_RAY" }),
    mon("MAGCARGO", { "FLAMETHROWER", "EARTHQUAKE", "ROCK_SLIDE", "YAWN" }),
    mon("CAMERUPT", { "EARTHQUAKE", "FIRE_BLAST", "ROCK_SLIDE", "AMNESIA" }),
    mon("BLAZIKEN", { "OVERHEAT", "SKY_UPPERCUT", "ROCK_SLIDE", "EARTHQUAKE" }),
    mon("HOUNDOOM", { "FLAMETHROWER", "FAINT_ATTACK", "SOLARBEAM", "SUNNY_DAY" }),
    mon("TORKOAL", { "OVERHEAT", "BODY_SLAM", "YAWN", "SUNNY_DAY" }),
  },
  [269] = { -- NORMAN
    mon("LINOONE", { "BELLY_DRUM", "SLASH", "SHADOW_BALL", "IRON_TAIL" }),
    mon("EXPLOUD", { "HYPER_VOICE", "EARTHQUAKE", "ICE_BEAM", "FLAMETHROWER" }),
    mon("KECLEON", { "SLASH", "SHADOW_BALL", "BRICK_BREAK", "THUNDERBOLT" }),
    mon("SWELLOW", { "AERIAL_ACE", "FACADE", "QUICK_ATTACK", "STEEL_WING" }, { ability = "GUTS" }),
    mon("ZANGOOSE", { "CRUSH_CLAW", "SHADOW_BALL", "BRICK_BREAK", "QUICK_ATTACK" }),
    mon("SLAKING", { "BODY_SLAM", "EARTHQUAKE", "SHADOW_BALL", "SLACK_OFF" }),
  },
  [270] = { -- WINONA
    mon("SKARMORY", { "SPIKES", "DRILL_PECK", "STEEL_WING", "TOXIC" }),
    mon("SWELLOW", { "AERIAL_ACE", "FACADE", "QUICK_ATTACK", "STEEL_WING" }, { ability = "GUTS" }),
    mon("CROBAT", { "SLUDGE_BOMB", "AERIAL_ACE", "SHADOW_BALL", "HAZE" }),
    mon("XATU", { "PSYCHIC", "AERIAL_ACE", "CONFUSE_RAY", "WISH" }),
    mon("GYARADOS", { "DRAGON_DANCE", "WATERFALL", "EARTHQUAKE", "STRENGTH" }),
    mon("ALTARIA", { "DRAGON_CLAW", "EARTHQUAKE", "AERIAL_ACE", "FLAMETHROWER" }),
  },
  [271] = { -- TATE AND LIZA
    mon("CLAYDOL", { "EARTHQUAKE", "PSYCHIC", "ICE_BEAM", "REFLECT" }),
    mon("XATU", { "PSYCHIC", "AERIAL_ACE", "CONFUSE_RAY", "LIGHT_SCREEN" }),
    mon("ALAKAZAM", { "PSYCHIC", "FIRE_PUNCH", "THUNDERPUNCH", "ENCORE" }),
    mon("GARDEVOIR", { "PSYCHIC", "THUNDERBOLT", "WILL_O_WISP", "PROTECT" }),
    mon("LUNATONE", { "PSYCHIC", "ICE_BEAM", "HYPNOSIS", "CALM_MIND" }),
    mon("SOLROCK", { "EARTHQUAKE", "ROCK_SLIDE", "PSYCHIC", "FLAMETHROWER" }),
  },
  [272] = { -- WALLACE
    mon("LUDICOLO", { "RAIN_DANCE", "SURF", "GIGA_DRAIN", "ICE_BEAM" }, { ability = "SWIFT_SWIM" }),
    mon("WHISCASH", { "EARTHQUAKE", "SURF", "ICE_BEAM", "AMNESIA" }),
    mon("WALREIN", { "ICE_BEAM", "SURF", "EARTHQUAKE", "YAWN" }),
    mon("LANTURN", { "SURF", "THUNDERBOLT", "CONFUSE_RAY", "THUNDER_WAVE" }, { ability = "VOLT_ABSORB" }),
    mon("STARMIE", { "SURF", "PSYCHIC", "THUNDERBOLT", "RECOVER" }),
    mon("MILOTIC", { "SURF", "ICE_BEAM", "RECOVER", "TOXIC" }),
  },
}

local frlg = {
  levels = { 58, 59, 59, 60, 60, 62 },
  [414] = { -- BROCK
    mon("OMASTAR", { "SPIKES", "SURF", "ICE_BEAM", "ROCK_SLIDE" }),
    mon("GOLEM", { "EARTHQUAKE", "ROCK_SLIDE", "DOUBLE_EDGE", "EXPLOSION" }),
    mon("KABUTOPS", { "SWORDS_DANCE", "ROCK_SLIDE", "WATERFALL", "BRICK_BREAK" }),
    mon("RHYDON", { "EARTHQUAKE", "ROCK_SLIDE", "MEGAHORN", "DOUBLE_EDGE" }, { ability = "LIGHTNINGROD" }),
    mon("AERODACTYL", { "ROCK_SLIDE", "EARTHQUAKE", "AERIAL_ACE", "DOUBLE_EDGE" }),
    mon("STEELIX", { "EARTHQUAKE", "IRON_TAIL", "ROCK_SLIDE", "EXPLOSION" }),
  },
  [415] = { -- MISTY
    mon("GOLDUCK", { "SURF", "PSYCHIC", "ICE_BEAM", "CROSS_CHOP" }),
    mon("POLIWRATH", { "HYPNOSIS", "SURF", "BRICK_BREAK", "EARTHQUAKE" }),
    mon("VAPOREON", { "SURF", "ICE_BEAM", "WISH", "PROTECT" }),
    mon("LAPRAS", { "ICE_BEAM", "THUNDERBOLT", "SURF", "CONFUSE_RAY" }),
    mon("GYARADOS", { "DRAGON_DANCE", "WATERFALL", "EARTHQUAKE", "DOUBLE_EDGE" }),
    mon("STARMIE", { "SURF", "THUNDERBOLT", "PSYCHIC", "RECOVER" }),
  },
  [416] = { -- LT SURGE
    mon("ELECTRODE", { "THUNDERBOLT", "THUNDER_WAVE", "EXPLOSION", "LIGHT_SCREEN" }),
    mon("ELECTABUZZ", { "THUNDERBOLT", "ICE_PUNCH", "CROSS_CHOP", "PSYCHIC" }),
    mon("AMPHAROS", { "THUNDERBOLT", "BRICK_BREAK", "THUNDER_WAVE", "BODY_SLAM" }),
    mon("MAGNETON", { "THUNDERBOLT", "TRI_ATTACK", "THUNDER_WAVE", "METAL_SOUND" }, { ability = "MAGNET_PULL" }),
    mon("JOLTEON", { "THUNDERBOLT", "SHADOW_BALL", "PIN_MISSILE", "THUNDER_WAVE" }),
    mon("RAICHU", { "THUNDERBOLT", "BRICK_BREAK", "BODY_SLAM", "THUNDER_WAVE" }),
  },
  [417] = { -- ERIKA
    mon("VICTREEBEL", { "SWORDS_DANCE", "SLUDGE_BOMB", "BODY_SLAM", "SLEEP_POWDER" }),
    mon("TANGELA", { "GIGA_DRAIN", "LEECH_SEED", "STUN_SPORE", "SLUDGE_BOMB" }),
    mon("BELLOSSOM", { "SUNNY_DAY", "SOLARBEAM", "SLUDGE_BOMB", "MOONLIGHT" }),
    mon("EXEGGUTOR", { "PSYCHIC", "GIGA_DRAIN", "SLEEP_POWDER", "EXPLOSION" }),
    mon("VENUSAUR", { "GIGA_DRAIN", "SLUDGE_BOMB", "EARTHQUAKE", "LEECH_SEED" }),
    mon("VILEPLUME", { "GIGA_DRAIN", "SLUDGE_BOMB", "SLEEP_POWDER", "MOONLIGHT" }),
  },
  [418] = { -- KOGA
    mon("CROBAT", { "SLUDGE_BOMB", "AERIAL_ACE", "SHADOW_BALL", "HAZE" }),
    mon("VENOMOTH", { "SLEEP_POWDER", "PSYCHIC", "SLUDGE_BOMB", "SIGNAL_BEAM" }),
    mon("ARBOK", { "SLUDGE_BOMB", "EARTHQUAKE", "ROCK_SLIDE", "GLARE" }, { ability = "INTIMIDATE" }),
    mon("TENTACRUEL", { "SURF", "ICE_BEAM", "SLUDGE_BOMB", "TOXIC" }),
    mon("MUK", { "SLUDGE_BOMB", "BRICK_BREAK", "FIRE_BLAST", "MINIMIZE" }),
    mon("WEEZING", { "SLUDGE_BOMB", "FLAMETHROWER", "WILL_O_WISP", "EXPLOSION" }),
  },
  [420] = { -- SABRINA
    mon("MR_MIME", { "REFLECT", "LIGHT_SCREEN", "PSYCHIC", "THUNDERBOLT" }),
    mon("JYNX", { "LOVELY_KISS", "ICE_BEAM", "PSYCHIC", "CALM_MIND" }),
    mon("SLOWBRO", { "SURF", "PSYCHIC", "FLAMETHROWER", "THUNDER_WAVE" }),
    mon("EXEGGUTOR", { "PSYCHIC", "GIGA_DRAIN", "LEECH_SEED", "EXPLOSION" }),
    mon("ESPEON", { "PSYCHIC", "SHADOW_BALL", "CALM_MIND", "MORNING_SUN" }),
    mon("ALAKAZAM", { "PSYCHIC", "FIRE_PUNCH", "THUNDERPUNCH", "RECOVER" }),
  },
  [419] = { -- BLAINE
    mon("NINETALES", { "SUNNY_DAY", "FLAMETHROWER", "WILL_O_WISP", "CONFUSE_RAY" }),
    mon("RAPIDASH", { "FIRE_BLAST", "SOLARBEAM", "BODY_SLAM", "SUNNY_DAY" }),
    mon("MAGMAR", { "FLAMETHROWER", "THUNDERPUNCH", "CROSS_CHOP", "PSYCHIC" }),
    mon("FLAREON", { "OVERHEAT", "DOUBLE_EDGE", "SHADOW_BALL", "QUICK_ATTACK" }),
    mon("CHARIZARD", { "FLAMETHROWER", "DRAGON_CLAW", "EARTHQUAKE", "AERIAL_ACE" }),
    mon("ARCANINE", { "FLAMETHROWER", "EXTREMESPEED", "CRUNCH", "IRON_TAIL" }),
  },
}

return { rs = rs, frlg = frlg }
