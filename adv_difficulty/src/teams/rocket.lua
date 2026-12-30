-- TEAM ROCKET of the anime on HARD and ULTRA (docs/dev/challenge-plan.md,
-- "Difficulty"), with A Tale Across the Sea: JESSIE and JAMES wherever they are
-- met in the three regions, BUTCH and CASSIDY.
--
-- They always battle two at a time, which takes three POKeMON from each, so
-- nobody ever has more; and both bring as many.  They are that mod's own
-- trainers, of no game: the rows go by the name, the POKeMON they have there and the level of the best
-- (src/Teams.lua's ownKey).  Rows are written with src/shared/Rows.lua.  The
-- comment over a meeting says how many BADGES of its region the player has.
-- Those that JESSIE and JAMES are given are the ones that they have had in the
-- anime.
local boss = require((...):gsub("teams%.rocket$", "shared.Rows")).new()
local team, extras, mon, H = boss.team, boss.addTo, boss.mon, boss.HARD

-- KANTO, MT. MOON (1 badge)
team({ "JESSIE EKANS MEOWTH 12" }, {
  mon("EKANS", { "POISON_FANG", "THIEF", "WRAP", "LEER" }),
  mon("MEOWTH", { "SCRATCH", "SHOCK_WAVE", "WATER_PULSE", "GROWL" }),
})
extras({ "JESSIE EKANS MEOWTH 12" }, { mon("LICKITUNG", { "LICK", "SUPERSONIC", "WATER_PULSE", "DEFENSE_CURL" }) })
team({ "JAMES KOFFING 13" }, { mon("KOFFING", { "SMOG", "SHOCK_WAVE", "THIEF", "TACKLE" }) })
extras({ "JAMES KOFFING 13" }, {
  mon("BELLSPROUT", { "VINE_WHIP", "WRAP", "GROWTH", "THIEF" }, H),
  mon("GROWLITHE", { "EMBER", "SWIFT", "THIEF", "ROAR" }),
})

-- KANTO, ROCKET HIDEOUT (4 badges)
team({ "JESSIE EKANS MEOWTH 23" }, {
  mon("EKANS", { "BITE", "POISON_FANG", "WRAP", "GLARE" }),
  mon("MEOWTH", { "BITE", "SHOCK_WAVE", "WATER_PULSE", "HYPNOSIS" }),
})
extras({ "JESSIE EKANS MEOWTH 23" }, { mon("LICKITUNG", { "LICK", "MAGNITUDE", "WATER_PULSE", "SHOCK_WAVE" }, H) })
team({ "JAMES KOFFING WEEPINBELL 23" }, {
  mon("KOFFING", { "SLUDGE", "SHOCK_WAVE", "THIEF", "WILL_O_WISP" }),
  mon("WEEPINBELL", { "BULLET_SEED", "ACID", "SLEEP_POWDER", "STUN_SPORE" }),
})
extras({ "JAMES KOFFING WEEPINBELL 23" }, { mon("GROWLITHE", { "EMBER", "BITE", "AERIAL_ACE", "SUNNY_DAY" }, H) })

-- KANTO, POKeMON TOWER (4 badges)
team({ "JESSIE ARBOK MEOWTH 26" }, {
  mon("ARBOK", { "BITE", "POISON_FANG", "WRAP", "GLARE" }),
  mon("MEOWTH", { "BITE", "SHOCK_WAVE", "WATER_PULSE", "HYPNOSIS" }),
})
extras({ "JESSIE ARBOK MEOWTH 26" }, { mon("LICKITUNG", { "STOMP", "LICK", "WATER_PULSE", "SHOCK_WAVE" }, H) })
team({ "JAMES WEEZING WEEPINBELL 26" }, {
  mon("WEEZING", { "SLUDGE", "SHOCK_WAVE", "THIEF", "WILL_O_WISP" }),
  mon("WEEPINBELL", { "MAGICAL_LEAF", "ACID", "SLEEP_POWDER", "STUN_SPORE" }),
})
extras({ "JAMES WEEZING WEEPINBELL 26" }, { mon("GROWLITHE", { "EMBER", "BITE", "AERIAL_ACE", "SUNNY_DAY" }, H) })

-- KANTO, SILPH CO. (5 badges)
team({ "JESSIE ARBOK LICKITUNG MEOWTH 32" }, {
  mon("ARBOK", { "POISON_FANG", "DIG", "ROCK_SLIDE", "GLARE" }),
  mon("LICKITUNG", { "STOMP", "KNOCK_OFF", "FIRE_PUNCH", "ICE_PUNCH" }),
  mon("MEOWTH", { "FAINT_ATTACK", "SHOCK_WAVE", "WATER_PULSE", "HYPNOSIS" }),
})
team({ "JAMES WEEZING WEEPINBELL 32" }, {
  mon("WEEZING", { "SLUDGE", "SHADOW_BALL", "PSYBEAM", "WILL_O_WISP" }),
  mon("WEEPINBELL", { "GIGA_DRAIN", "ACID", "SLEEP_POWDER", "STUN_SPORE" }),
})
extras({ "JAMES WEEZING WEEPINBELL 32" }, { mon("GROWLITHE", { "FLAME_WHEEL", "BITE", "DIG", "AERIAL_ACE" }, H) })

-- HOENN, ROUTE 116 (1 badge)
team({ "JESSIE SEVIPER MEOWTH 14" }, {
  mon("SEVIPER", { "BITE", "LICK", "WRAP", "SWAGGER" }),
  mon("MEOWTH", { "SCRATCH", "SHOCK_WAVE", "WATER_PULSE", "HYPNOSIS" }),
})
extras({ "JESSIE SEVIPER MEOWTH 14" }, { mon("DUSTOX", { "CONFUSION", "GUST", "POISON_STING", "STRING_SHOT" }) })
team({ "JAMES CACNEA 14" }, { mon("CACNEA", { "BULLET_SEED", "POISON_STING", "LEECH_SEED", "GROWTH" }) })
extras({ "JAMES CACNEA 14" }, {
  mon("CHIMECHO", { "CONFUSION", "ASTONISH", "WRAP", "GROWL" }, H),
  mon("GROWLITHE", { "EMBER", "SWIFT", "THIEF", "ROAR" }),
})

-- HOENN, MT. CHIMNEY (3 badges).  JAMES's GYARADOS was a MAGIKARP of the
-- salesman's.
team({ "JESSIE SEVIPER DUSTOX MEOWTH 23" }, {
  mon("SEVIPER", { "POISON_TAIL", "BITE", "SWIFT", "SCREECH" }),
  mon("DUSTOX", { "CONFUSION", "AERIAL_ACE", "MOONLIGHT", "TOXIC" }),
  mon("MEOWTH", { "BITE", "SHOCK_WAVE", "WATER_PULSE", "HYPNOSIS" }),
})
team({ "JAMES CACNEA 23" }, { mon("CACNEA", { "BULLET_SEED", "ACID", "LEECH_SEED", "GRASSWHISTLE" }) })
extras({ "JAMES CACNEA 23" }, {
  mon("CHIMECHO", { "CONFUSION", "SHOCK_WAVE", "HYPNOSIS", "ASTONISH" }, H),
  mon("GYARADOS", { "WATER_PULSE", "BITE", "TACKLE", "THUNDER_WAVE" }, H),
})

-- HOENN, ROUTE 121 (6 badges)
team({ "JESSIE SEVIPER DUSTOX MEOWTH 32" }, {
  mon("SEVIPER", { "POISON_TAIL", "BITE", "DIG", "GLARE" }),
  mon("DUSTOX", { "PSYBEAM", "GIGA_DRAIN", "AERIAL_ACE", "MOONLIGHT" }),
  mon("MEOWTH", { "FAINT_ATTACK", "SHOCK_WAVE", "WATER_PULSE", "HYPNOSIS" }),
})
team({ "JAMES CACNEA CHIMECHO 32" }, {
  mon("CACNEA", { "FAINT_ATTACK", "GIGA_DRAIN", "THUNDERPUNCH", "GRASSWHISTLE" }),
  mon("CHIMECHO", { "CONFUSION", "SHADOW_BALL", "SHOCK_WAVE", "YAWN" }),
})
extras({ "JAMES CACNEA CHIMECHO 32" }, { mon("GYARADOS", { "WATERFALL", "BITE", "STRENGTH", "THUNDER_WAVE" }, H) })

-- JOHTO, ROUTE 32 (1 badge)
team({ "JESSIE EKANS MEOWTH 14" }, {
  mon("EKANS", { "POISON_STING", "THIEF", "WRAP", "LEER" }),
  mon("MEOWTH", { "SWIFT", "THIEF", "WATER_PULSE", "GROWL" }),
})
extras({ "JESSIE EKANS MEOWTH 14" }, { mon("LICKITUNG", { "LICK", "ICY_WIND", "WATER_PULSE", "DEFENSE_CURL" }) })
team({ "JAMES KOFFING 14" }, { mon("KOFFING", { "SMOG", "TACKLE", "THIEF", "POISON_GAS" }) })
extras({ "JAMES KOFFING 14" }, {
  mon("BELLSPROUT", { "VINE_WHIP", "THIEF", "GROWTH", "SYNTHESIS" }, H),
  mon("GROWLITHE", { "EMBER", "THIEF", "ROCK_SMASH", "ROAR" }),
})

-- JOHTO, LAKE OF RAGE (6 badges)
team({ "JESSIE ARBOK MEOWTH WOBBUFFET 34" }, {
  mon("ARBOK", { "BITE", "POISON_FANG", "DIG", "GLARE" }),
  mon("MEOWTH", { "BITE", "SHOCK_WAVE", "WATER_PULSE", "HYPNOSIS" }),
  mon("WOBBUFFET", { "COUNTER", "MIRROR_COAT", "SAFEGUARD", "DESTINY_BOND" }),
})
team({ "JAMES WEEZING WEEPINBELL 34" }, {
  mon("WEEZING", { "SLUDGE", "SHOCK_WAVE", "PSYBEAM", "WILL_O_WISP" }),
  mon("WEEPINBELL", { "GIGA_DRAIN", "ACID", "SLEEP_POWDER", "STUN_SPORE" }),
})
extras({ "JAMES WEEZING WEEPINBELL 34" }, { mon("GROWLITHE", { "EMBER", "BITE", "DIG", "AERIAL_ACE" }, H) })

-- JOHTO, GOLDENROD CITY (7 badges)
team({ "JESSIE ARBOK MEOWTH WOBBUFFET 38" }, {
  mon("ARBOK", { "POISON_FANG", "DIG", "ROCK_SLIDE", "GLARE" }),
  mon("MEOWTH", { "FAINT_ATTACK", "SHOCK_WAVE", "WATER_PULSE", "HYPNOSIS" }),
  mon("WOBBUFFET", { "COUNTER", "MIRROR_COAT", "SAFEGUARD", "DESTINY_BOND" }),
})
team({ "JAMES WEEZING VICTREEBEL 38" }, {
  mon("WEEZING", { "SLUDGE", "SHADOW_BALL", "PSYBEAM", "WILL_O_WISP" }),
  mon("VICTREEBEL", { "GIGA_DRAIN", "ACID", "SLEEP_POWDER", "STUN_SPORE" }),
})
extras({ "JAMES WEEZING VICTREEBEL 38" }, { mon("GROWLITHE", { "FLAME_WHEEL", "BITE", "DIG", "AERIAL_ACE" }, H) })

-- The SEA MAP, after the three LEAGUES: BUTCH and CASSIDY against the player
-- and JESSIE
team({ "BUTCH MIGHTYENA HITMONTOP PRIMEAPE 68" }, {
  mon("MIGHTYENA", { "CRUNCH", "SHADOW_BALL", "IRON_TAIL", "TAUNT" }),
  mon("HITMONTOP", { "HI_JUMP_KICK", "MACH_PUNCH", "ROCK_SLIDE", "BULK_UP" }),
  mon("PRIMEAPE", { "CROSS_CHOP", "ROCK_SLIDE", "EARTHQUAKE", "BULK_UP" }),
})
team({ "CASSIDY RATICATE GRANBULL HOUNDOOM 68" }, {
  mon("RATICATE", { "HYPER_FANG", "SUPER_FANG", "SHADOW_BALL", "QUICK_ATTACK" }),
  mon("GRANBULL", { "BODY_SLAM", "CRUNCH", "BRICK_BREAK", "THUNDER_WAVE" }),
  mon("HOUNDOOM", { "FLAMETHROWER", "CRUNCH", "SLUDGE_BOMB", "WILL_O_WISP" }),
})

-- The battle of each week in VIRIDIAN CITY
team({ "JESSIE WOBBUFFET SEVIPER ARBOK 72" }, {
  mon("WOBBUFFET", { "COUNTER", "MIRROR_COAT", "SAFEGUARD", "DESTINY_BOND" }),
  mon("SEVIPER", { "SLUDGE_BOMB", "CRUNCH", "FLAMETHROWER", "GIGA_DRAIN" }),
  mon("ARBOK", { "SLUDGE_BOMB", "EARTHQUAKE", "ROCK_SLIDE", "GLARE" }),
})
team({ "JAMES WEEZING CACTURNE VICTREEBEL 72" }, {
  mon("WEEZING", { "SLUDGE_BOMB", "FLAMETHROWER", "THUNDERBOLT", "WILL_O_WISP" }),
  mon("CACTURNE", { "NEEDLE_ARM", "FAINT_ATTACK", "THUNDERPUNCH", "GRASSWHISTLE" }),
  mon("VICTREEBEL", { "SLUDGE_BOMB", "GIGA_DRAIN", "SLEEP_POWDER", "STUN_SPORE" }),
})

return boss
