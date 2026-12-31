-- Boss teams for Johto on HARD and ULTRA (docs/dev/challenge-plan.md,
-- "Difficulty"), with A Tale Across the Sea, whose Johto comes from no game: its
-- 8 leaders, SILVER, TEAM ROCKET's EXECUTIVES and the League.  gpicart approved
-- every team as a table (2026-12-27).
--
-- Rows are written with src/shared/Rows.lua: team(names, rows) replaces the
-- leader's team, extras(names, rows) adds to it.  Their numbers are that mod's,
-- so the rows go by the trainer's name, and by the level of their best Pokemon
-- too for who is fought more than once ("SILVER 20", src/Teams.lua's keyOf).  The comment over a leader says how many
-- of Johto's badges the player has at that fight: it sets how strong a taught
-- move may be.  The TM a leader gives and the moves that mod gives the Pokemon
-- are always fine.  Advance Moves' lists lack nine of the approved moves: those
-- rows have one that is legal with it and without it, and the approved one as
-- `better`.
local boss = require((...):gsub("teams%.johto$", "shared.Rows")).new()
local team, extras, mon, oneOf, H = boss.team, boss.addTo, boss.mon, boss.oneOf, boss.HARD
local signature = boss.signature

-- FALKNER (0 badges)
team({ "FALKNER" }, {
  mon("PIDGEY", { "TACKLE", "SAND_ATTACK", "MUD_SLAP", "PURSUIT" }),
  mon("PIDGEOTTO", { "AERIAL_ACE", "GUST", "MUD_SLAP", "SAND_ATTACK" }),
})
extras({ "FALKNER" }, {
  mon("HOOTHOOT", { "WING_ATTACK", "TACKLE", "SUPERSONIC", "MUD_SLAP" }, H),
  mon("SPEAROW", { "PECK", "QUICK_ATTACK", "FAINT_ATTACK", "LEER" }),
  mon("NATU", { "PECK", "QUICK_ATTACK", "THUNDER_WAVE", "LEER" }),
  mon("DODUO", { "PECK", "QUICK_ATTACK", "FAINT_ATTACK", "GROWL" }),
})

-- BUGSY (1 badge)
team({ "BUGSY" }, {
  mon("BUTTERFREE", { "CONFUSION", "GIGA_DRAIN", "TOXIC", "SWIFT" }, { better = { TOXIC = "STUN_SPORE" } }),
  mon("BEEDRILL", { "POISON_STING", "AERIAL_ACE", "FURY_CUTTER", "SWORDS_DANCE" }),
  mon("SCYTHER", { "SILVER_WIND", "AERIAL_ACE", "QUICK_ATTACK", "LEER" }),
})
extras({ "BUGSY" }, {
  mon("HERACROSS", { "CUT", "FURY_CUTTER", "ROCK_SMASH", "ROCK_TOMB" },
    { hard = true, better = { CUT = "HORN_ATTACK" } }),
  mon("YANMA", { "SILVER_WIND", "AERIAL_ACE", "QUICK_ATTACK", "GIGA_DRAIN" }),
  mon("SPINARAK", { "POISON_STING", "DIG", "GIGA_DRAIN", "PURSUIT" },
    { better = { PURSUIT = "SCARY_FACE" } }),
})

-- WHITNEY (2 badges)
team({ "WHITNEY" }, {
  mon("CLEFAIRY", { "DOUBLESLAP", "WATER_PULSE", "ENCORE", "SING" }),
  mon("MILTANK", { "STOMP", "ROLLOUT", "MILK_DRINK", "ATTRACT" }),
})
extras({ "WHITNEY" }, {
  mon("SNUBBULL", { "BITE", "SMELLINGSALT", "THUNDER_WAVE", "CHARM" }, H),
  mon("TAUROS", { "HORN_ATTACK", "ROCK_TOMB", "ICY_WIND", "TAIL_WHIP" }, H),
  mon("TEDDIURSA", { "FURY_SWIPES", "AERIAL_ACE", "DIG", "YAWN" }, { better = { YAWN = "LEER" } }),
  mon("STANTLER", { "SWIFT", "BITE", "DISABLE", "REFLECT" }),
})

-- MORTY (3 badges)
team({ "MORTY" }, {
  mon("GASTLY", { "NIGHT_SHADE", "GIGA_DRAIN", "WILL_O_WISP", "SPITE" }),
  mon("HAUNTER", { "NIGHT_SHADE", "GIGA_DRAIN", "HYPNOSIS", "TAUNT" }),
  mon("GENGAR", { "SHADOW_BALL", "GIGA_DRAIN", "HYPNOSIS", "NIGHT_SHADE" }),
  mon("HAUNTER", { "SHADOW_BALL", "WILL_O_WISP", "CURSE", "NIGHT_SHADE" }),
})
extras({ "MORTY" }, {
  mon("MISDREAVUS", { "SHADOW_BALL", "SHOCK_WAVE", "CONFUSE_RAY", "THUNDER_WAVE" }, H),
  mon("NOCTOWL", { "WING_ATTACK", "FAINT_ATTACK", "SUPERSONIC", "REFLECT" },
    { hard = true, better = { SUPERSONIC = "HYPNOSIS" } }),
})

-- CHUCK (4 badges)
team({ "CHUCK" }, {
  mon("PRIMEAPE", { "KARATE_CHOP", "AERIAL_ACE", "ROCK_TOMB", "BULK_UP" }),
  mon("POLIWRATH", { "SURF", "DYNAMICPUNCH", "BODY_SLAM", "HYPNOSIS" }),
})
extras({ "CHUCK" }, {
  mon("FARFETCHD", { "AERIAL_ACE", "CUT", "QUICK_ATTACK", "SWORDS_DANCE" },
    { hard = true, better = { CUT = "KNOCK_OFF" } }),
  mon("HITMONTOP", { "ROLLING_KICK", "DIG", "BULK_UP", "MACH_PUNCH" },
    { hard = true, better = { BULK_UP = "PURSUIT" } }),
  mon("MACHOKE", { "KARATE_CHOP", "ROCK_TOMB", "DIG", "BULK_UP" }, H),
  mon("HITMONLEE", { "HI_JUMP_KICK", "MACH_PUNCH", "ROCK_TOMB", "BULK_UP" },
    { hard = true, better = { BULK_UP = "MEDITATE" } }),
})

-- JASMINE (5 badges)
team({ "JASMINE" }, {
  mon("MAGNETON", { "THUNDERBOLT", "THUNDER_WAVE", "SUPERSONIC", "SWIFT" }),
  mon("SKARMORY", { "STEEL_WING", "DRILL_PECK", "SAND_ATTACK", "TOXIC" }),
  mon("STEELIX", { "IRON_TAIL", "ROCK_SLIDE", "DIG", "SCREECH" }),
})
extras({ "JASMINE" }, {
  mon("FORRETRESS", { "PIN_MISSILE", "DIG", "REFLECT", "TOXIC" }, H),
  mon("SCIZOR", { "STEEL_WING", "SILVER_WIND", "QUICK_ATTACK", "SWORDS_DANCE" }, H),
  mon("MAGNETON", { "SHOCK_WAVE", "SUPERSONIC", "REFLECT", "SWIFT" },
    { hard = true, better = { SUPERSONIC = "METAL_SOUND" } }),
})

-- PRYCE (6 badges)
team({ "PRYCE" }, {
  mon("SEEL", { "AURORA_BEAM", "WATERFALL", "FAKE_OUT", "ENCORE" }),
  mon("DEWGONG", { "AURORA_BEAM", "WATERFALL", "ENCORE", "HAIL" }),
  mon("PILOSWINE", { "BLIZZARD", "DIG", "ROCK_SLIDE", "ICY_WIND" }),
})
extras({ "PRYCE" }, {
  mon("SNEASEL", { "ICE_PUNCH", "BRICK_BREAK", "SHADOW_BALL", "QUICK_ATTACK" }, H),
  mon("CLOYSTER", { "AURORA_BEAM", "BUBBLEBEAM", "SUPERSONIC", "TOXIC" }, H),
  mon("LAPRAS", { "WATERFALL", "ICY_WIND", "SHOCK_WAVE", "CONFUSE_RAY" }, H),
})

-- CLAIR (7 badges)
team({ "CLAIR" }, {
  mon("DRAGONAIR", { "DRAGONBREATH", "SURF", "SLAM", "THUNDER_WAVE" }),
  mon("DRAGONAIR", { "DRAGONBREATH", "THUNDERBOLT", "SLAM", "THUNDER_WAVE" }),
  mon("DRAGONAIR", { "DRAGONBREATH", "ICE_BEAM", "SLAM", "THUNDER_WAVE" }),
  -- Swift Swim is worth more than Sniper with her Rain Dance.
  mon("KINGDRA", { "SURF", "DRAGONBREATH", "AURORA_BEAM", "RAIN_DANCE" }, { later = false }),
})
extras({ "CLAIR" }, {
  mon("GYARADOS", { "WATERFALL", "STRENGTH", "TWISTER", "THUNDER_WAVE" }, H),
  mon("AMPHAROS", { "THUNDERPUNCH", "FIRE_PUNCH", "BRICK_BREAK", "LIGHT_SCREEN" }, H),
})

-- PROTON, SLOWPOKE WELL (1 badge)
team({ "PROTON 17" }, {
  mon("ZUBAT", { "AERIAL_ACE", "FAINT_ATTACK", "QUICK_ATTACK", "SUPERSONIC" }),
  mon("KOFFING", { "SMOG", "SHOCK_WAVE", "THIEF", "TACKLE" }),
})
extras({ "PROTON 17" }, {
  mon("EKANS", { "POISON_STING", "THIEF", "WRAP", "SPITE" }, H),
  mon("RATTATA", { "QUICK_ATTACK", "THIEF", "SHOCK_WAVE", "TAIL_WHIP" }),
  mon("GRIMER", { "POUND", "ROCK_TOMB", "THIEF", "DISABLE" }),
  mon("QWILFISH", { "WATER_PULSE", "POISON_STING", "SHOCK_WAVE", "THUNDER_WAVE" }),
})

-- SILVER, AZALEA (2 badges)
team({ "SILVER 20" }, {
  mon("GASTLY", { "LICK", "HYPNOSIS", "THIEF", "TOXIC" }),
  mon("ZUBAT", { "AERIAL_ACE", "FAINT_ATTACK", "QUICK_ATTACK", "SUPERSONIC" }),
  oneOf({
    mon("BAYLEEF", { "RAZOR_LEAF", "ANCIENTPOWER", "LEECH_SEED", "REFLECT" }),
    mon("QUILAVA", { "EMBER", "AERIAL_ACE", "QUICK_ATTACK", "HOWL" }),
    mon("CROCONAW", { "WATER_PULSE", "ICY_WIND", "ANCIENTPOWER", "AERIAL_ACE" }),
  }),
})
extras({ "SILVER 20" }, {
  mon("MAGNEMITE", { "SHOCK_WAVE", "THUNDER_WAVE", "SWIFT", "SUPERSONIC" }, H),
  mon("SNEASEL", { "BITE", "ICY_WIND", "AERIAL_ACE", "QUICK_ATTACK" }),
  mon("GEODUDE", { "ROCK_TOMB", "ROCK_SMASH", "MUD_SLAP", "TACKLE" }),
})

-- SILVER, BURNED TOWER (3 badges)
team({ "SILVER 26" }, {
  mon("HAUNTER", { "LICK", "HYPNOSIS", "THIEF", "CURSE" }),
  mon("MAGNEMITE", { "SHOCK_WAVE", "THUNDER_WAVE", "SWIFT", "SUPERSONIC" }),
  mon("GOLBAT", { "AERIAL_ACE", "FAINT_ATTACK", "QUICK_ATTACK", "TOXIC" }),
  oneOf({
    mon("BAYLEEF", { "RAZOR_LEAF", "ANCIENTPOWER", "LEECH_SEED", "SYNTHESIS" }),
    mon("QUILAVA", { "EMBER", "AERIAL_ACE", "QUICK_ATTACK", "ROLLOUT" }),
    mon("CROCONAW", { "WATER_PULSE", "BITE", "ICY_WIND", "ROCK_SMASH" }),
  }),
})
extras({ "SILVER 26" }, {
  mon("KADABRA", { "CONFUSION", "SHOCK_WAVE", "CALM_MIND", "REFLECT" }, H),
  mon("SNEASEL", { "BITE", "ICY_WIND", "AERIAL_ACE", "FAKE_OUT" }, H),
})

-- PETREL, MAHOGANY'S HIDEOUT (4 badges)
team({ "PETREL 34" }, {
  mon("GOLBAT", { "WING_ATTACK", "FAINT_ATTACK", "QUICK_ATTACK", "TOXIC" }),
  mon("RATICATE", { "HYPER_FANG", "BITE", "QUICK_ATTACK", "SCARY_FACE" }),
  mon("KOFFING", { "SLUDGE", "SHOCK_WAVE", "WILL_O_WISP", "SCREECH" }),
})
extras({ "PETREL 34" }, {
  mon("GRIMER", { "SLUDGE", "SHADOW_PUNCH", "ROCK_TOMB", "DISABLE" }, H),
  mon("QWILFISH", { "WATER_PULSE", "POISON_STING", "SHOCK_WAVE", "THUNDER_WAVE" }, H),
  mon("ELECTRODE", { "SHOCK_WAVE", "SWIFT", "THUNDER_WAVE", "ROLLOUT" }),
})

-- ARIANA, MAHOGANY'S HIDEOUT (4 badges)
team({ "ARIANA 35" }, {
  mon("ARBOK", { "POISON_FANG", "BITE", "GLARE", "PURSUIT" }),
  mon("GLOOM", { "SLEEP_POWDER", "RAZOR_LEAF", "ACID", "SYNTHESIS" }),
  mon("MURKROW", { "WING_ATTACK", "PURSUIT", "ICY_WIND", "CONFUSE_RAY" }),
})
-- The GRUNT beside her: the two bring three each against the player and LANCE.
team({ "GRUNT 33" }, {
  mon("HOUNDOOM", { "EMBER", "PURSUIT", "SWIFT", "TAUNT" }),
  mon("SNEASEL", { "BITE", "ICY_WIND", "AERIAL_ACE", "QUICK_ATTACK" }),
  mon("WEEPINBELL", { "BULLET_SEED", "SLEEP_POWDER", "STUN_SPORE", "WRAP" }),
})

-- SILVER, GOLDENROD'S TUNNEL (7 badges)
team({ "SILVER 40" }, {
  mon("GOLBAT", { "WING_ATTACK", "FAINT_ATTACK", "STEEL_WING", "TOXIC" }),
  mon("MAGNETON", { "SHOCK_WAVE", "THUNDER_WAVE", "SWIFT", "SUPERSONIC" }),
  mon("HAUNTER", { "SHADOW_BALL", "HYPNOSIS", "NIGHT_SHADE", "CONFUSE_RAY" }),
  mon("SNEASEL", { "ICE_PUNCH", "BRICK_BREAK", "SHADOW_BALL", "QUICK_ATTACK" }),
  oneOf({
    mon("MEGANIUM", { "RAZOR_LEAF", "ANCIENTPOWER", "LEECH_SEED", "SYNTHESIS" }),
    mon("TYPHLOSION", { "FLAME_WHEEL", "BRICK_BREAK", "AERIAL_ACE", "DIG" }),
    mon("FERALIGATR", { "WATERFALL", "ICE_PUNCH", "ROCK_SLIDE", "CRUNCH" }),
  }),
})
extras({ "SILVER 40" }, {
  mon("KADABRA", { "PSYBEAM", "FIRE_PUNCH", "SHADOW_BALL", "RECOVER" }, H),
})

-- PROTON, RADIO TOWER (7 badges)
team({ "PROTON 40" }, {
  mon("GOLBAT", { "WING_ATTACK", "SHADOW_BALL", "STEEL_WING", "TOXIC" }),
})
extras({ "PROTON 40" }, {
  mon("QWILFISH", { "WATERFALL", "POISON_STING", "SHADOW_BALL", "THUNDER_WAVE" }, H),
  mon("OCTILLERY", { "OCTAZOOKA", "AURORA_BEAM", "PSYBEAM", "THUNDER_WAVE" }, H),
  mon("RATICATE", { "HYPER_FANG", "DIG", "SHADOW_BALL", "QUICK_ATTACK" }, H),
  mon("MUK", { "SLUDGE", "FIRE_PUNCH", "THUNDERPUNCH", "ICE_PUNCH" }, H),
  mon("MACHOKE", { "BRICK_BREAK", "ROCK_SLIDE", "DIG", "BULK_UP" }),
})

-- PETREL, RADIO TOWER (7 badges).  He plays GIOVANNI there
team({ "PETREL 39" }, {
  mon("PERSIAN", { "SWIFT", "BITE", "SHADOW_BALL", "SHOCK_WAVE" }),
  mon("NIDOKING", { "DIG", "ROCK_SLIDE", "BRICK_BREAK", "THUNDERPUNCH" }),
  mon("WEEZING", { "SLUDGE", "SHOCK_WAVE", "WILL_O_WISP", "SELFDESTRUCT" }),
  mon("WEEZING", { "SLUDGE", "SHADOW_BALL", "PSYBEAM", "WILL_O_WISP" }),
  mon("WEEZING", { "SLUDGE", "PSYBEAM", "PAIN_SPLIT", "SELFDESTRUCT" }),
  mon("WEEZING", { "SLUDGE", "SHADOW_BALL", "TOXIC", "DESTINY_BOND" }),
})

-- ARIANA, RADIO TOWER (7 badges).  She and ARCHER fight together, three each.
team({ "ARIANA 39" }, {
  mon("ARBOK", { "POISON_FANG", "DIG", "ROCK_SLIDE", "GLARE" }),
  mon("VILEPLUME", { "SLEEP_POWDER", "GIGA_DRAIN", "ACID", "MOONLIGHT" }),
  mon("MURKROW", { "DRILL_PECK", "SHADOW_BALL", "CONFUSE_RAY", "THUNDER_WAVE" }),
})

-- ARCHER, RADIO TOWER (7 badges)
team({ "ARCHER" }, {
  mon("GENGAR", { "SHADOW_BALL", "THUNDERPUNCH", "ICE_PUNCH", "HYPNOSIS" }),
  mon("GYARADOS", { "WATERFALL", "BITE", "STRENGTH", "THUNDER_WAVE" }),
  mon("HOUNDOOM", { "EMBER", "BITE", "SHADOW_BALL", "WILL_O_WISP" }),
})

-- SILVER, VICTORY ROAD (8 badges)
team({ "SILVER 48" }, {
  mon("SNEASEL", { "ICE_BEAM", "BRICK_BREAK", "SHADOW_BALL", "QUICK_ATTACK" }),
  mon("GOLBAT", { "SLUDGE_BOMB", "WING_ATTACK", "STEEL_WING", "SHADOW_BALL" }),
  mon("MAGNETON", { "THUNDERBOLT", "THUNDER_WAVE", "SWIFT", "SUPERSONIC" }),
  mon("HAUNTER", { "SHADOW_BALL", "THUNDERBOLT", "PSYCHIC", "HYPNOSIS" }),
  mon("KADABRA", { "PSYCHIC", "FIRE_PUNCH", "CALM_MIND", "RECOVER" }),
  oneOf({
    mon("MEGANIUM", { "GIGA_DRAIN", "EARTHQUAKE", "LEECH_SEED", "SYNTHESIS" }),
    mon("TYPHLOSION", { "FLAMETHROWER", "THUNDERPUNCH", "EARTHQUAKE", "BRICK_BREAK" }),
    mon("FERALIGATR", { "SURF", "ICE_BEAM", "EARTHQUAKE", "CRUNCH" }),
  }),
})

-- SILVER, after the League: MT. MOON (8 badges)
team({ "SILVER 58" }, {
  mon("SNEASEL", { "ICE_BEAM", "BRICK_BREAK", "SHADOW_BALL", "QUICK_ATTACK" }),
  mon("GOLBAT", { "SLUDGE_BOMB", "WING_ATTACK", "STEEL_WING", "SHADOW_BALL" }),
  mon("MAGNETON", { "THUNDERBOLT", "THUNDER_WAVE", "SWIFT", "SUPERSONIC" }),
  mon("GENGAR", { "THUNDERBOLT", "PSYCHIC", "ICE_PUNCH", "HYPNOSIS" }),
  mon("ALAKAZAM", { "PSYCHIC", "FIRE_PUNCH", "CALM_MIND", "RECOVER" }),
  oneOf({
    mon("MEGANIUM", { "GIGA_DRAIN", "EARTHQUAKE", "LEECH_SEED", "SYNTHESIS" }),
    mon("TYPHLOSION", { "FIRE_BLAST", "THUNDERPUNCH", "EARTHQUAKE", "BRICK_BREAK" }),
    mon("FERALIGATR", { "SURF", "ICE_BEAM", "EARTHQUAKE", "CRUNCH" }),
  }),
})

-- SILVER, after the League, again (8 badges)
team({ "SILVER 62" }, {
  mon("SNEASEL", { "ICE_BEAM", "BRICK_BREAK", "SHADOW_BALL", "QUICK_ATTACK" }),
  mon("CROBAT", { "SLUDGE_BOMB", "AERIAL_ACE", "STEEL_WING", "SHADOW_BALL" }),
  mon("MAGNETON", { "THUNDERBOLT", "THUNDER_WAVE", "SWIFT", "SUPERSONIC" }),
  mon("GENGAR", { "THUNDERBOLT", "PSYCHIC", "ICE_PUNCH", "HYPNOSIS" }),
  mon("ALAKAZAM", { "PSYCHIC", "FIRE_PUNCH", "CALM_MIND", "RECOVER" }),
  oneOf({
    mon("MEGANIUM", { "GIGA_DRAIN", "EARTHQUAKE", "LEECH_SEED", "SYNTHESIS" }),
    mon("TYPHLOSION", { "FIRE_BLAST", "THUNDERPUNCH", "EARTHQUAKE", "BRICK_BREAK" }),
    mon("FERALIGATR", { "SURF", "ICE_BEAM", "EARTHQUAKE", "CRUNCH" }),
  }),
})

-- WILL (8 badges)
team({ "WILL" }, {
  mon("ALAKAZAM", { "PSYCHIC", "FIRE_PUNCH", "ICE_PUNCH", "RECOVER" }),
  mon("JYNX", { "LOVELY_KISS", "ICE_BEAM", "PSYCHIC", "CALM_MIND" }),
  mon("EXEGGUTOR", { "PSYCHIC", "GIGA_DRAIN", "LEECH_SEED", "STUN_SPORE" }),
  mon("SLOWBRO", { "SURF", "PSYCHIC", "FLAMETHROWER", "THUNDER_WAVE" }),
  mon("XATU", { "PSYCHIC", "GIGA_DRAIN", "CALM_MIND", "CONFUSE_RAY" }),
})
extras({ "WILL" }, {
  mon("ESPEON", { "PSYCHIC", "SHADOW_BALL", "BITE", "REFLECT" }, H),
})

-- KOGA (8 badges)
team({ "KOGA" }, {
  mon("TENTACRUEL", { "SURF", "ICE_BEAM", "SLUDGE_BOMB", "TOXIC" }),
  mon("VENOMOTH", { "SLEEP_POWDER", "PSYCHIC", "GIGA_DRAIN", "SLUDGE_BOMB" }),
  mon("FORRETRESS", { "EARTHQUAKE", "TOXIC", "REFLECT", "EXPLOSION" }),
  mon("MUK", { "SLUDGE_BOMB", "THUNDERBOLT", "BRICK_BREAK", "SCREECH" }),
  mon("CROBAT", { "SLUDGE_BOMB", "AERIAL_ACE", "SHADOW_BALL", "STEEL_WING" }),
})
extras({ "KOGA" }, {
  mon("WEEZING", { "SLUDGE_BOMB", "FLAMETHROWER", "THUNDERBOLT", "WILL_O_WISP" }, H),
})

-- BRUNO (8 badges)
team({ "BRUNO" }, {
  mon("HITMONTOP", { "HI_JUMP_KICK", "MACH_PUNCH", "ROCK_SLIDE", "BULK_UP" }),
  mon("HITMONLEE", { "HI_JUMP_KICK", "EARTHQUAKE", "ROCK_SLIDE", "MACH_PUNCH" }),
  mon("HITMONCHAN", { "SKY_UPPERCUT", "THUNDERPUNCH", "ICE_PUNCH", "ROCK_SLIDE" }),
  mon("STEELIX", { "EARTHQUAKE", "ROCK_SLIDE", "IRON_TAIL", "EXPLOSION" }),
  mon("MACHAMP", { "CROSS_CHOP", "ROCK_SLIDE", "EARTHQUAKE", "BULK_UP" }),
})
extras({ "BRUNO" }, {
  mon("HERACROSS", { "BRICK_BREAK", "EARTHQUAKE", "ROCK_SLIDE", "SWORDS_DANCE" }, H),
})

-- KAREN (8 badges)
team({ "KAREN" }, {
  mon("UMBREON", { "FAINT_ATTACK", "TOXIC", "CONFUSE_RAY", "WISH" }),
  mon("VILEPLUME", { "SLEEP_POWDER", "GIGA_DRAIN", "SLUDGE_BOMB", "MOONLIGHT" }),
  mon("GENGAR", { "THUNDERBOLT", "PSYCHIC", "ICE_PUNCH", "DESTINY_BOND" }),
  mon("MURKROW", { "DRILL_PECK", "SHADOW_BALL", "STEEL_WING", "THUNDER_WAVE" }),
  mon("HOUNDOOM", { "FLAMETHROWER", "CRUNCH", "SLUDGE_BOMB", "WILL_O_WISP" }),
})
extras({ "KAREN" }, {
  mon("SNEASEL", { "ICE_BEAM", "BRICK_BREAK", "SHADOW_BALL", "FAKE_OUT" }, H),
})

-- LANCE (8 badges)
team({ "LANCE" }, {
  mon("GYARADOS", { "SURF", "EARTHQUAKE", "ICE_BEAM", "THUNDER_WAVE" }),
  mon("DRAGONITE", { "THUNDERBOLT", "ICE_BEAM", "DRAGON_CLAW", "THUNDER_WAVE" }),
  mon("KINGDRA", { "SURF", "ICE_BEAM", "DRAGONBREATH", "RAIN_DANCE" }),
  mon("AERODACTYL", { "ROCK_SLIDE", "EARTHQUAKE", "AERIAL_ACE", "DOUBLE_EDGE" }),
  mon("CHARIZARD", { "FLAMETHROWER", "DRAGON_CLAW", "EARTHQUAKE", "AERIAL_ACE" }),
  mon("DRAGONITE", { "DRAGON_DANCE", "EARTHQUAKE", "AERIAL_ACE", "DRAGON_CLAW" }),
})

-- Who has an ability of the later games first (src/abilities/Worth.lua and
-- WorthJohto.lua), as gpicart approved them (2026-12-31).  The other bosses
-- have nobody who gains by one.
signature({ "SILVER 26", "SILVER 40", "SILVER 48" }, "KADABRA")
signature({ "SILVER 58", "SILVER 62" }, "ALAKAZAM")
signature({ "PETREL 34", "PROTON 40" }, "RATICATE")
signature({ "PETREL 39" }, "PERSIAN")
signature({ "PRYCE" }, "CLOYSTER")
signature({ "WILL" }, "XATU")
signature({ "KOGA" }, "VENOMOTH")
signature({ "BRUNO" }, "HERACROSS")
signature({ "LANCE" }, "DRAGONITE")
signature({ "RED", "LEAF" }, "ESPEON")

return boss
