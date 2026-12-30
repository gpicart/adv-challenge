-- Boss teams for Ruby and Sapphire on HARD and ULTRA
-- (docs/dev/challenge-plan.md, "Difficulty"): the 8 leaders (Wallace 8th),
-- the Elite Four, Steven, May/Brendan, Wally, Maxie or Archie and their
-- admins (PR 9).
-- gpicart approved every team as a table (2026-12-24).
--
-- Rows are written with src/shared/Rows.lua: team(ids, rows) replaces the
-- ROM's team, extras(ids, rows) adds to it.  The comment over a boss says how
-- many badges the player has at that fight: it sets how strong a taught move
-- may be (docs/dev/challenge-plan.md, "Difficulty").
local boss = require((...):gsub("teams%.rs$", "shared.Rows")).new()
local team, extras, mon, H = boss.team, boss.addTo, boss.mon, boss.HARD
local swap, signature = boss.swap, boss.signature

-- ROXANNE (0 badges)
team({265}, {
  mon("CORSOLA", { "WATER_PULSE", "ROCK_TOMB", "CALM_MIND", "TACKLE" }),
  mon("NOSEPASS", { "ROCK_TOMB", "MAGNITUDE", "ROCK_THROW", "HARDEN" }, { item = "ORAN_BERRY", ability = "STURDY" }),
})
extras({265}, {
  mon("ARON", { "METAL_CLAW", "ROCK_TOMB", "HEADBUTT", "HARDEN" }, { ability = "STURDY", hard = true }),
  mon("LILEEP", { "BULLET_SEED", "ASTONISH", "RECOVER", "PROTECT" }),
  mon("ANORITH", { "ROCK_TOMB", "WATER_PULSE", "AERIAL_ACE", "HARDEN" }),
  mon("GEODUDE", { "TACKLE", "ROCK_TOMB", "DEFENSE_CURL", "BLOCK" }),
})

-- BRAWLY (1 badge)
team({266}, {
  mon("SABLEYE", { "ASTONISH", "RECOVER", "TOXIC", "AERIAL_ACE" }),
  mon("MAKUHITA", { "ARM_THRUST", "VITAL_THROW", "ROCK_TOMB", "BULK_UP" },
    { item = "SITRUS_BERRY", ability = "THICK_FAT" }),
})
extras({266}, {
  mon("SHROOMISH", { "STUN_SPORE", "LEECH_SEED", "GIGA_DRAIN", "TACKLE" }, H),
  mon("MACHOP", { "KARATE_CHOP", "LOW_KICK", "FOCUS_ENERGY", "ENCORE" }),
  mon("HERACROSS", { "ROCK_SMASH", "ROCK_TOMB", "ENDURE", "FLAIL" }),
  mon("MEDITITE", { "CONFUSION", "ROCK_TOMB", "LIGHT_SCREEN", "DETECT" }),
})

-- WATTSON (2 badges)
team({267}, {
  mon("MAGNEMITE", { "SHOCK_WAVE", "THUNDER_WAVE", "SUPERSONIC", "SONICBOOM" }),
  mon("VOLTORB", { "SHOCK_WAVE", "ROLLOUT", "SCREECH", "SELFDESTRUCT" }),
  mon("MAGNETON", { "SHOCK_WAVE", "THUNDER_WAVE", "SONICBOOM", "SUPERSONIC" }, { item = "SITRUS_BERRY" }),
})
extras({267}, {
  mon("ELECTRIKE", { "SPARK", "QUICK_ATTACK", "THUNDER_WAVE", "HOWL" }, H),
  mon("PIKACHU", { "SHOCK_WAVE", "THUNDER_WAVE", "DIG", "DOUBLE_TEAM" }, H),
  mon("CHINCHOU", { "WATER_PULSE", "SHOCK_WAVE", "THUNDER_WAVE", "SUPERSONIC" }),
})

-- FLANNERY (3 badges)
team({268}, {
  mon("SOLROCK", { "SUNNY_DAY", "OVERHEAT", "CONFUSION", "ROCK_THROW" }),
  mon("SLUGMA", { "FLAMETHROWER", "ROCK_SLIDE", "YAWN", "SUNNY_DAY" }),
  mon("TORKOAL", { "OVERHEAT", "BODY_SLAM", "SUNNY_DAY", "PROTECT" }, { item = "WHITE_HERB" }),
})
extras({268}, {
  mon("NUMEL", { "OVERHEAT", "MAGNITUDE", "ROCK_TOMB", "SUNNY_DAY" }, H),
  mon("VULPIX", { "OVERHEAT", "WILL_O_WISP", "CONFUSE_RAY", "QUICK_ATTACK" }, H),
  mon("HOUNDOOM", { "EMBER", "BITE", "WILL_O_WISP", "PURSUIT" }, H),
})

-- NORMAN (4 badges)
team({269}, {
  mon("SLAKING", { "FACADE", "FAINT_ATTACK", "ENCORE", "YAWN" }),
  mon("VIGOROTH", { "SLASH", "FACADE", "BULK_UP", "ENCORE" }),
  mon("SLAKING", { "FACADE", "FAINT_ATTACK", "FOCUS_PUNCH", "SLACK_OFF" }, { item = "SILK_SCARF" }),
})
extras({269}, {
  mon("ZANGOOSE", { "SLASH", "FACADE", "QUICK_ATTACK", "FURY_CUTTER" }, H),
  mon("KECLEON", { "PSYBEAM", "FACADE", "SHOCK_WAVE", "THIEF" }, H),
  mon("LINOONE", { "HEADBUTT", "FACADE", "SAND_ATTACK", "TICKLE" }, H),
})

-- WINONA (5 badges)
team({270}, {
  mon("SWELLOW", { "AERIAL_ACE", "QUICK_ATTACK", "FACADE", "STEEL_WING" }, { ability = "GUTS" }),
  mon("PELIPPER", { "WATER_PULSE", "AERIAL_ACE", "PROTECT", "SUPERSONIC" }),
  mon("SKARMORY", { "STEEL_WING", "AERIAL_ACE", "DRILL_PECK", "TOXIC" }),
  mon("ALTARIA", { "DRAGONBREATH", "EARTHQUAKE", "AERIAL_ACE", "DRAGON_DANCE" }, { item = "SITRUS_BERRY" }),
})
extras({270}, {
  mon("TROPIUS", { "RAZOR_LEAF", "AERIAL_ACE", "STOMP", "GROWTH" }, H),
  mon("XATU", { "NIGHT_SHADE", "AERIAL_ACE", "FAINT_ATTACK", "REFLECT" }, H),
})

-- TATE & LIZA (6 badges, double battle)
extras({271}, {
  mon("CLAYDOL", { "PSYBEAM", "ANCIENTPOWER", "REFLECT", "COSMIC_POWER" }, H),
  mon("XATU", { "NIGHT_SHADE", "AERIAL_ACE", "CONFUSE_RAY", "WISH" }, H),
  mon("GRUMPIG", { "PSYBEAM", "SHADOW_BALL", "CONFUSE_RAY", "CALM_MIND" }),
  mon("MEDICHAM", { "HI_JUMP_KICK", "FAKE_OUT", "ROCK_TOMB", "SHADOW_BALL" }),
})

-- WALLACE, SOOTOPOLIS (7 badges)
team({272}, {
  mon("LUDICOLO", { "WATER_PULSE", "GIGA_DRAIN", "LEECH_SEED", "RAIN_DANCE" }),
  mon("WHISCASH", { "EARTHQUAKE", "WATER_PULSE", "AMNESIA", "RAIN_DANCE" }),
  mon("SEALEO", { "AURORA_BEAM", "WATER_PULSE", "BODY_SLAM", "ENCORE" }),
  mon("LANTURN", { "WATER_PULSE", "SHOCK_WAVE", "THUNDER_WAVE", "CONFUSE_RAY" }),
  mon("MILOTIC", { "WATER_PULSE", "ICE_BEAM", "DRAGONBREATH", "RECOVER" }, { item = "SITRUS_BERRY" }),
})
extras({272}, { mon("STARMIE", { "BUBBLEBEAM", "SWIFT", "CONFUSE_RAY", "RECOVER" }, H) })

-- RIVAL, ROUTE 110 (2 badges)
extras({521, 524, 527, 530, 533, 536}, {
  mon("ZIGZAGOON", { "HEADBUTT", "SAND_ATTACK", "TAIL_WHIP", "PURSUIT" }, H),
  mon("TAILLOW", { "WING_ATTACK", "QUICK_ATTACK", "FOCUS_ENERGY", "AERIAL_ACE" }, H),
  mon("WINGULL", { "WATER_GUN", "WING_ATTACK", "SUPERSONIC", "GUST" }),
})
local numel18 = mon("NUMEL", { "EMBER", "ROLLOUT", "DEFENSE_CURL", "ROCK_TOMB" })
local wailmer18 = mon("WAILMER", { "WATER_PULSE", "ROLLOUT", "ROCK_TOMB", "GROWL" })
local shroomish18 = mon("SHROOMISH", { "MEGA_DRAIN", "STUN_SPORE", "LEECH_SEED", "TACKLE" })
local grovyle20 = mon("GROVYLE", { "ABSORB", "QUICK_ATTACK", "FURY_CUTTER", "DRAGONBREATH" }, { item = "ORAN_BERRY" })
local combusken20 = mon("COMBUSKEN", { "EMBER", "DOUBLE_KICK", "PECK", "SAND_ATTACK" }, { item = "ORAN_BERRY" })
local marshtomp20 = mon("MARSHTOMP", { "MUD_SHOT", "WATER_GUN", "ROCK_TOMB", "CURSE" }, { item = "ORAN_BERRY" })
team({521}, { numel18, wailmer18, grovyle20 })
team({530}, { wailmer18, numel18, grovyle20 })
team({524, 533}, { wailmer18, shroomish18, combusken20 })
team({527, 536}, { shroomish18, numel18, marshtomp20 })

-- RIVAL, ROUTE 119 (5 badges)
extras({522, 525, 528, 531, 534, 537}, {
  mon("TROPIUS", { "RAZOR_LEAF", "STOMP", "SUNNY_DAY", "GROWTH" }, H),
  mon("LINOONE", { "HEADBUTT", "FURY_SWIPES", "SHADOW_BALL", "SAND_ATTACK" }, H),
  mon("SWELLOW", { "AERIAL_ACE", "QUICK_ATTACK", "STEEL_WING", "FOCUS_ENERGY" }, H),
})
local numel29 = mon("NUMEL", { "EMBER", "MAGNITUDE", "ROCK_TOMB", "FOCUS_ENERGY" })
local wailmer29 = mon("WAILMER", { "WATER_PULSE", "ROLLOUT", "ROCK_TOMB", "ASTONISH" })
local shroomish29 = mon("SHROOMISH", { "MEGA_DRAIN", "HEADBUTT", "STUN_SPORE", "LEECH_SEED" })
local grovyle31 = mon("GROVYLE", { "LEAF_BLADE", "QUICK_ATTACK", "DRAGONBREATH", "SCREECH" },
  { item = "SITRUS_BERRY" })
local combusken31 = mon("COMBUSKEN", { "EMBER", "DOUBLE_KICK", "BULK_UP", "PECK" }, { item = "SITRUS_BERRY" })
local marshtomp31 = mon("MARSHTOMP", { "MUD_SHOT", "WATER_PULSE", "ROCK_TOMB", "TAKE_DOWN" },
  { item = "SITRUS_BERRY" })
team({522, 531}, { numel29, wailmer29, grovyle31 })
team({525, 534}, { wailmer29, shroomish29, combusken31 })
team({528, 537}, { shroomish29, numel29, marshtomp31 })

-- RIVAL, LILYCOVE (6 badges)
extras({661, 662, 663, 664, 665, 666}, {
  mon("LINOONE", { "HEADBUTT", "FURY_SWIPES", "SHADOW_BALL", "SAND_ATTACK" }, H),
  mon("TROPIUS", { "MAGICAL_LEAF", "STOMP", "AERIAL_ACE", "GROWTH" }, H),
})
local swellow31 = mon("SWELLOW", { "AERIAL_ACE", "QUICK_ATTACK", "FACADE", "STEEL_WING" }, { ability = "GUTS" })
local numel32 = mon("NUMEL", { "EMBER", "MAGNITUDE", "ROCK_TOMB", "AMNESIA" })
local wailmer32 = mon("WAILMER", { "WATER_PULSE", "ROLLOUT", "ROCK_TOMB", "REST" })
local shroomish32 = mon("SHROOMISH", { "GIGA_DRAIN", "HEADBUTT", "STUN_SPORE", "LEECH_SEED" })
local combusken34 = mon("COMBUSKEN", { "EMBER", "BRICK_BREAK", "BULK_UP", "AERIAL_ACE" }, { item = "SITRUS_BERRY" })
team({661, 664}, { swellow31, numel32, wailmer32, grovyle31 })
team({662, 665}, { swellow31, wailmer32, shroomish32, combusken34 })
team({663, 666}, { swellow31, shroomish32, numel32, marshtomp31 })

-- WALLY
team({656}, { mon("RALTS", { "CONFUSION", "DOUBLE_TEAM", "GROWL", "TELEPORT" }) })
extras({519, 657, 658, 659, 660}, {
  mon("AZUMARILL", { "SLAM", "WATERFALL", "ROLLOUT", "DEFENSE_CURL" }, { ability = "HUGE_POWER", hard = true }),
})

-- MT. CHIMNEY (3 badges): Tabitha and Maxie in Ruby, Matt and Archie in Sapphire
local zubat20 = mon("ZUBAT", { "AERIAL_ACE", "ASTONISH", "SUPERSONIC", "FAINT_ATTACK" }, H)
local poochyena20 = mon("POOCHYENA", { "BITE", "HOWL", "POISON_FANG", "SAND_ATTACK" })
local mightyena24 = mon("MIGHTYENA", { "BITE", "SAND_ATTACK", "POISON_FANG", "HOWL" })
local golbat24 = mon("GOLBAT", { "WING_ATTACK", "BITE", "SUPERSONIC", "FAINT_ATTACK" })
team({597}, {
  mon("TORKOAL", { "EMBER", "SUNNY_DAY", "YAWN", "PROTECT" }), poochyena20,
  mon("NUMEL", { "EMBER", "MAGNITUDE", "TACKLE", "GROWL" }),
})
extras({597}, {
  zubat20,
  mon("KOFFING", { "SMOG", "TACKLE", "POISON_GAS", "WILL_O_WISP" }, H),
  mon("SLUGMA", { "EMBER", "ROCK_THROW", "YAWN", "SMOG" }, H),
})
team({31}, {
  mon("CORPHISH", { "BUBBLEBEAM", "HARDEN", "ROCK_SMASH", "AERIAL_ACE" }), poochyena20,
  mon("CARVANHA", { "BITE", "WATER_PULSE", "TAUNT", "RAGE" }),
})
extras({31}, {
  zubat20,
  mon("WAILMER", { "WATER_PULSE", "ROLLOUT", "ROCK_TOMB", "GROWL" }, H),
  mon("TENTACOOL", { "WATER_PULSE", "ACID", "SUPERSONIC", "CONFUSE_RAY" }, H),
})
team({602}, { mightyena24, golbat24,
  mon("CAMERUPT", { "EMBER", "MAGNITUDE", "ROCK_TOMB", "FOCUS_ENERGY" }, { item = "SITRUS_BERRY" }) })
extras({602}, {
  mon("KOFFING", { "SLUDGE", "SMOG", "SCREECH", "WILL_O_WISP" }, H),
  mon("SLUGMA", { "EMBER", "ROCK_THROW", "YAWN", "SMOG" }, H),
  mon("GRIMER", { "SLUDGE", "MINIMIZE", "DISABLE", "POUND" }, H),
})
team({35}, { mightyena24, golbat24,
  mon("SHARPEDO", { "CRUNCH", "WATER_PULSE", "ROCK_TOMB", "SCARY_FACE" }, { item = "SITRUS_BERRY" }) })
extras({35}, {
  mon("WAILMER", { "WATER_PULSE", "ROLLOUT", "ROCK_TOMB", "ASTONISH" }, H),
  mon("TENTACOOL", { "WATER_PULSE", "ACID", "CONFUSE_RAY", "RAPID_SPIN" }, H),
  mon("WINGULL", { "WATER_PULSE", "WING_ATTACK", "SUPERSONIC", "GUST" }, H),
})

-- WEATHER INSTITUTE (5 badges): Courtney / Shelly
local golbat28 = mon("GOLBAT", { "WING_ATTACK", "FAINT_ATTACK", "SUPERSONIC", "TOXIC" }, H)
local mightyena28 = mon("MIGHTYENA", { "BITE", "POISON_FANG", "SWAGGER", "HOWL" })
team({599}, { mon("NUMEL", { "EMBER", "MAGNITUDE", "ROCK_TOMB", "FOCUS_ENERGY" }), mightyena28 })
extras({599}, {
  golbat28,
  mon("HOUNDOOM", { "EMBER", "BITE", "WILL_O_WISP", "PURSUIT" }, H),
  mon("KOFFING", { "SLUDGE", "SMOKESCREEN", "SHOCK_WAVE", "WILL_O_WISP" }, H),
  mon("SLUGMA", { "EMBER", "ROCK_THROW", "YAWN", "LIGHT_SCREEN" }, H),
})
team({32}, { mon("CARVANHA", { "CRUNCH", "WATER_PULSE", "SCREECH", "SCARY_FACE" }), mightyena28 })
extras({32}, {
  golbat28,
  mon("WAILMER", { "WATER_PULSE", "ROLLOUT", "REST", "ASTONISH" }, H),
  mon("TENTACOOL", { "WATER_PULSE", "ACID", "CONFUSE_RAY", "RAPID_SPIN" }, H),
  mon("SPHEAL", { "AURORA_BEAM", "WATER_PULSE", "ROCK_TOMB", "ICE_BALL" }, H),
})

-- TEAM HIDEOUT (6 badges): Tabitha / Matt
local mightyena32 = mon("MIGHTYENA", { "BITE", "SHADOW_BALL", "SWAGGER", "ROAR" })
team({596}, {
  mon("NUMEL", { "EMBER", "MAGNITUDE", "ROCK_TOMB", "AMNESIA" }), mightyena32,
  mon("CAMERUPT", { "EMBER", "MAGNITUDE", "TAKE_DOWN", "AMNESIA" }, { item = "SITRUS_BERRY" }),
})
extras({596}, {
  mon("KOFFING", { "SLUDGE", "SMOKESCREEN", "SHOCK_WAVE", "WILL_O_WISP" }, H),
  mon("HOUNDOOM", { "EMBER", "BITE", "ROAR", "WILL_O_WISP" }, H),
  golbat28,
})
team({30}, {
  mon("GYARADOS", { "WATERFALL", "BITE", "STRENGTH", "TAUNT" }), mightyena32,
  mon("SHARPEDO", { "CRUNCH", "WATERFALL", "SCREECH", "ROCK_TOMB" }, { item = "SITRUS_BERRY" }),
})
extras({30}, {
  mon("WAILMER", { "WATER_PULSE", "ROLLOUT", "REST", "ASTONISH" }, H),
  mon("TENTACRUEL", { "BUBBLEBEAM", "AURORA_BEAM", "CONFUSE_RAY", "TOXIC" }, H),
  mon("CRAWDAUNT", { "KNOCK_OFF", "BUBBLEBEAM", "BRICK_BREAK", "TAUNT" }, H),
})

-- SEAFLOOR CAVERN (7 badges): Courtney and Maxie / Shelly and Archie
local mightyena38 = mon("MIGHTYENA", { "BITE", "SHADOW_BALL", "SWAGGER", "SCARY_FACE" })
local tentacruel = mon("TENTACRUEL", { "BUBBLEBEAM", "AURORA_BEAM", "CONFUSE_RAY", "TOXIC" }, H)
team({600}, { mon("CAMERUPT", { "EARTHQUAKE", "ROCK_SLIDE", "TAKE_DOWN", "AMNESIA" }), mightyena38 })
extras({600}, {
  mon("WEEZING", { "SLUDGE", "WILL_O_WISP", "SELFDESTRUCT", "SMOKESCREEN" }, H),
  mon("HOUNDOOM", { "EMBER", "BITE", "ROAR", "WILL_O_WISP" }, H),
  mon("GOLBAT", { "AIR_CUTTER", "FAINT_ATTACK", "SUPERSONIC", "TOXIC" }, H),
  mon("MAGCARGO", { "EMBER", "ROCK_THROW", "YAWN", "REFLECT" }, H),
})
team({33}, { mon("SHARPEDO", { "CRUNCH", "WATERFALL", "SLASH", "SCREECH" }), mightyena38 })
extras({33}, {
  tentacruel,
  mon("CRAWDAUNT", { "WATERFALL", "KNOCK_OFF", "BRICK_BREAK", "TAUNT" }, H),
  mon("SEALEO", { "AURORA_BEAM", "WATER_PULSE", "ENCORE", "REST" }, H),
  mon("WAILMER", { "WATER_PULSE", "ROLLOUT", "REST", "ASTONISH" }, H),
})
local mightyena41 = mon("MIGHTYENA", { "CRUNCH", "SHADOW_BALL", "SWAGGER", "SCARY_FACE" })
local crobat41 = mon("CROBAT", { "AERIAL_ACE", "POISON_FANG", "SHADOW_BALL", "CONFUSE_RAY" })
team({601}, { mightyena41, crobat41,
  mon("CAMERUPT", { "EARTHQUAKE", "ROCK_SLIDE", "EMBER", "AMNESIA" }, { item = "SITRUS_BERRY" }) })
extras({601}, {
  mon("WEEZING", { "SLUDGE", "WILL_O_WISP", "SELFDESTRUCT", "SMOKESCREEN" }, H),
  mon("HOUNDOOM", { "EMBER", "FAINT_ATTACK", "ROAR", "WILL_O_WISP" }, H),
  mon("TORKOAL", { "FLAMETHROWER", "BODY_SLAM", "CURSE", "PROTECT" }, H),
})
team({34}, { mightyena41, crobat41,
  mon("SHARPEDO", { "CRUNCH", "WATERFALL", "SLASH", "SCREECH" }, { item = "SITRUS_BERRY" }) })
extras({34}, {
  mon("WAILORD", { "WATERFALL", "ROLLOUT", "CURSE", "REST" }, H),
  tentacruel,
  mon("CRAWDAUNT", { "WATERFALL", "KNOCK_OFF", "SWORDS_DANCE", "BRICK_BREAK" }, H),
})

-- ELITE FOUR (8 badges)
extras({261}, { mon("CRAWDAUNT", { "WATERFALL", "KNOCK_OFF", "SWORDS_DANCE", "BRICK_BREAK" }, H) })
extras({262}, {
  mon("SHEDINJA", { "SHADOW_BALL", "AERIAL_ACE", "CONFUSE_RAY", "TOXIC" }, { item = "BRIGHTPOWDER", hard = true }),
})
extras({263}, { mon("LAPRAS", { "ICE_BEAM", "SURF", "THUNDERBOLT", "CONFUSE_RAY" }, H) })
extras({264}, { mon("KINGDRA", { "SURF", "ICE_BEAM", "DRAGONBREATH", "RAIN_DANCE" }, H) })

-- What gpicart changed after (2026-12-24): of the game's own Pokemon and the
-- ones above, those that should have evolved by then, second ones of a kind
-- and very weak ones.
swap({521, 524, 527, 530, 533, 536}, {  -- Rival
  { "ZIGZAGOON", mon("ELECTRIKE", { "SHOCK_WAVE", "QUICK_ATTACK", "THUNDER_WAVE", "HOWL" }) },
})
swap({597, 31}, {  -- Matt, Tabitha
  { "POOCHYENA", mon("MIGHTYENA", { "BITE", "POISON_FANG", "YAWN", "HOWL" }) },
})
swap({522, 531, 661, 664}, {  -- Rival
  { "LINOONE", mon("MANECTRIC", { "SPARK", "CRUNCH", "THUNDER_WAVE", "HOWL" }) },
})
swap({525, 528, 534, 537, 662, 663, 665, 666}, {  -- Rival
  { "SHROOMISH", mon("BRELOOM", { "STUN_SPORE", "LEECH_SEED", "BRICK_BREAK", "GIGA_DRAIN" }) },
  { "LINOONE", mon("MANECTRIC", { "SPARK", "CRUNCH", "THUNDER_WAVE", "HOWL" }) },
})
swap({519}, {  -- Wally
  { "DELCATTY", mon("AGGRON", { "ROCK_TOMB", "EARTHQUAKE", "HEADBUTT", "IRON_TAIL" }) },
})
swap({263}, {  -- Glacia
  { "SEALEO", mon("STARMIE", { "SURF", "THUNDERBOLT", "ICE_BEAM", "RECOVER" }) },
  { "SEALEO", mon("MILOTIC", { "SURF", "ICE_BEAM", "RECOVER", "CONFUSE_RAY" }) },
})
swap({264}, {  -- Drake
  { "SHELGON", mon("GYARADOS", { "DRAGON_DANCE", "EARTHQUAKE", "WATERFALL", "STRENGTH" }) },
  { "FLYGON", mon("DRAGONITE", { "DRAGON_DANCE", "EARTHQUAKE", "AERIAL_ACE", "DRAGON_CLAW" }) },
})
swap({657, 658, 659, 660}, {  -- Wally
  { "DELCATTY", mon("AGGRON", { "ROCK_TOMB", "EARTHQUAKE", "DOUBLE_EDGE", "IRON_TAIL" }) },
})

-- Who has an ability of the later games first (src/abilities/Worth.lua), as
-- gpicart approved them (2026-12-30).  ROXANNE, WATTSON, WALLACE,
-- WALLY, PHOEBE, GLACIA and MATT at Mt. Chimney have nobody who gains by one.
signature({597}, "TORKOAL")                               -- Tabitha, Mt. Chimney
signature({602}, "GOLBAT")                                -- Maxie, Mt. Chimney
signature({35}, "SHARPEDO")                               -- Archie, Mt. Chimney
signature({268}, "TORKOAL")                               -- Flannery
signature({269}, "KECLEON")                               -- Norman
signature({32}, "GOLBAT")                                 -- Shelly, Weather Institute
signature({599, 600}, "GOLBAT")                           -- Courtney
signature({525, 534, 662, 665}, "COMBUSKEN")              -- Rival, Route 119 and Lilycove
signature({528, 537, 663, 666}, "BRELOOM")                -- the same
signature({270}, "XATU")                                  -- Winona
signature({596}, "GOLBAT")                                -- Tabitha, hideout
signature({30}, "SHARPEDO")                               -- Matt
signature({271}, "XATU")                                  -- Tate&Liza
signature({601}, "TORKOAL")                               -- Maxie, Seafloor Cavern
signature({33}, "CRAWDAUNT")                              -- Shelly
signature({34}, "SHARPEDO")                               -- Archie
signature({261}, "CRAWDAUNT")                             -- Sidney
signature({264}, "SALAMENCE")                             -- Drake
signature({335}, "CRADILY")                               -- Steven

return boss
