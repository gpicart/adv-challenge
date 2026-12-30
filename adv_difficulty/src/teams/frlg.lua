-- Boss teams for FireRed and LeafGreen on HARD and ULTRA
-- (docs/dev/challenge-plan.md, "Difficulty"): the 8 leaders, the Elite Four
-- (both rounds), the rival and Giovanni (PR 10).
-- gpicart approved every team as a table (2026-12-24).
--
-- Rows are written with src/shared/Rows.lua: team(ids, rows) replaces the
-- ROM's team, extras(ids, rows) adds to it.  The comment over a boss says how
-- many badges the player has at that fight: it sets how strong a taught move
-- may be (docs/dev/challenge-plan.md, "Difficulty").
local boss = require((...):gsub("teams%.frlg$", "shared.Rows")).new()
local team, extras, mon, H = boss.team, boss.addTo, boss.mon, boss.HARD
local swap, signature = boss.swap, boss.signature
local ORAN, SITRUS = { item = "ORAN_BERRY" }, { item = "SITRUS_BERRY" }

-- BROCK (0 badges)
team({414}, {
  mon("GEODUDE", { "TACKLE", "ROCK_TOMB", "DEFENSE_CURL", "BLOCK" }),
  mon("ONIX", { "ROCK_TOMB", "ROCK_THROW", "BIND", "TACKLE" }, ORAN),
})
extras({414}, {
  mon("OMANYTE", { "WATER_PULSE", "ROCK_TOMB", "WITHDRAW", "SUPERSONIC" }, H),
  mon("KABUTO", { "SCRATCH", "ROCK_TOMB", "HARDEN", "CONFUSE_RAY" }),
  mon("RHYHORN", { "ROCK_TOMB", "MAGNITUDE", "TAIL_WHIP", "CURSE" }),
  mon("SANDSHREW", { "SCRATCH", "ROCK_TOMB", "DEFENSE_CURL", "SAND_ATTACK" }),
})

-- MISTY (1 badge)
team({415}, {
  mon("STARYU", { "WATER_PULSE", "RAPID_SPIN", "RECOVER", "THUNDER_WAVE" }),
  mon("STARMIE", { "WATER_PULSE", "SWIFT", "RECOVER", "THUNDER_WAVE" }, ORAN),
})
extras({415}, {
  mon("PSYDUCK", { "WATER_PULSE", "CONFUSION", "DISABLE", "TAIL_WHIP" }, H),
  mon("TENTACOOL", { "WATER_PULSE", "CONFUSE_RAY", "RAPID_SPIN", "TOXIC" }),
  mon("POLIWAG", { "WATER_PULSE", "BUBBLE", "HYPNOSIS", "RAIN_DANCE" }),
  mon("HORSEA", { "WATER_PULSE", "BUBBLE", "SMOKESCREEN", "DRAGONBREATH" }),
})

-- LT. SURGE (2 badges): something for the Ground types his attacks do not
-- touch (gpicart, 2026-12-27).
team({416}, {
  mon("VOLTORB", { "SHOCK_WAVE", "SPARK", "SCREECH", "THUNDER_WAVE" }),
  mon("PIKACHU", { "SHOCK_WAVE", "SEISMIC_TOSS", "THUNDER_WAVE", "QUICK_ATTACK" },
    { better = { SEISMIC_TOSS = "SURF" } }),
  mon("RAICHU", { "THUNDERBOLT", "DIG", "THUNDER_WAVE", "QUICK_ATTACK" }, SITRUS),
})
extras({416}, {
  mon("MAGNEMITE", { "SHOCK_WAVE", "THUNDER_WAVE", "SUPERSONIC", "TACKLE" }, H),
  mon("ELECTABUZZ", { "SHOCK_WAVE", "ICE_PUNCH", "THUNDER_WAVE", "BRICK_BREAK" }, H),
  mon("JOLTEON", { "SHOCK_WAVE", "THUNDER_WAVE", "SAND_ATTACK", "CHARM" }),
})

-- ERIKA (3 badges)
team({417}, {
  mon("VICTREEBEL", { "GIGA_DRAIN", "RAZOR_LEAF", "ACID", "SLEEP_POWDER" }),
  mon("TANGELA", { "GIGA_DRAIN", "CONFUSION", "LEECH_SEED", "POISONPOWDER" }),
  mon("VILEPLUME", { "GIGA_DRAIN", "ACID", "SLEEP_POWDER", "STUN_SPORE" }, SITRUS),
})
extras({417}, {
  mon("PARASECT", { "GIGA_DRAIN", "LEECH_LIFE", "AERIAL_ACE", "STUN_SPORE" }, H),
  mon("BELLOSSOM", { "GIGA_DRAIN", "MAGICAL_LEAF", "SLEEP_POWDER", "STUN_SPORE" }, H),
  mon("EXEGGCUTE", { "GIGA_DRAIN", "CONFUSION", "HYPNOSIS", "LEECH_SEED" }, H),
})

-- KOGA (4 badges)
team({418}, {
  mon("ARBOK", { "POISON_STING", "DIG", "BITE", "GLARE" }),
  mon("MUK", { "SLUDGE", "TOXIC", "MINIMIZE", "SCREECH" }),
  mon("TENTACRUEL", { "BUBBLEBEAM", "ACID", "CONFUSE_RAY", "TOXIC" }),
  mon("WEEZING", { "SLUDGE", "TOXIC", "SHOCK_WAVE", "PROTECT" }, SITRUS),
})
extras({418}, {
  mon("VENOMOTH", { "PSYBEAM", "SILVER_WIND", "STUN_SPORE", "SUPERSONIC" }, H),
  mon("GOLBAT", { "WING_ATTACK", "FAINT_ATTACK", "TOXIC", "SUPERSONIC" }, H),
})

-- SABRINA (5 badges)
team({420}, {
  mon("SLOWBRO", { "WATER_PULSE", "CONFUSION", "THUNDER_WAVE", "CALM_MIND" }),
  mon("MR_MIME", { "PSYBEAM", "BARRIER", "CALM_MIND", "BATON_PASS" }),
  mon("VENOMOTH", { "PSYBEAM", "SILVER_WIND", "STUN_SPORE", "SUPERSONIC" }),
  mon("ALAKAZAM", { "PSYCHIC", "SHADOW_BALL", "CALM_MIND", "RECOVER" }, SITRUS),
})
extras({420}, {
  mon("HYPNO", { "CONFUSION", "SHADOW_BALL", "HYPNOSIS", "CALM_MIND" }, H),
  mon("JYNX", { "ICE_PUNCH", "CONFUSION", "SING", "FAKE_TEARS" }, H),
})

-- BLAINE (6 badges)
team({419}, {
  mon("CHARIZARD", { "FLAMETHROWER", "DRAGON_CLAW", "SMOKESCREEN", "BRICK_BREAK" }),
  mon("FLAREON", { "FIRE_BLAST", "SHADOW_BALL", "QUICK_ATTACK", "SUNNY_DAY" }),
  mon("RAPIDASH", { "FIRE_BLAST", "BOUNCE", "STOMP", "SUNNY_DAY" }),
  mon("ARCANINE", { "FIRE_BLAST", "CRUNCH", "AERIAL_ACE", "ROAR" }, SITRUS),
})
extras({419}, {
  mon("MAGMAR", { "FLAMETHROWER", "THUNDERPUNCH", "BRICK_BREAK", "SMOKESCREEN" }, H),
  mon("NINETALES", { "FLAMETHROWER", "QUICK_ATTACK", "WILL_O_WISP", "CONFUSE_RAY" }, H),
})

-- GIOVANNI: Celadon hideout (3 badges), Silph Co. (5), the gym (7)
team({348}, {
  mon("ONIX", { "ROCK_THROW", "ROCK_TOMB", "BIND", "SCREECH" }),
  mon("RHYHORN", { "STOMP", "MAGNITUDE", "ROCK_TOMB", "SCARY_FACE" }),
  mon("KANGASKHAN", { "FAKE_OUT", "MEGA_PUNCH", "BITE", "TAIL_WHIP" }, SITRUS),
})
extras({348}, {
  mon("NIDORINO", { "HORN_ATTACK", "DOUBLE_KICK", "WATER_PULSE", "FOCUS_ENERGY" }, H),
  mon("NIDORINA", { "BITE", "DOUBLE_KICK", "SHOCK_WAVE", "TAIL_WHIP" }, H),
  mon("MEOWTH", { "BITE", "PAY_DAY", "SHOCK_WAVE", "HYPNOSIS" }, H),
})
team({349}, {
  mon("NIDOKING", { "HORN_ATTACK", "POISON_STING", "SHOCK_WAVE", "THRASH" }),
  mon("KANGASKHAN", { "FAKE_OUT", "MEGA_PUNCH", "ROCK_SLIDE", "BITE" }),
  mon("RHYHORN", { "STOMP", "MAGNITUDE", "ROCK_SLIDE", "SCARY_FACE" }),
  mon("NIDOQUEEN", { "BODY_SLAM", "DOUBLE_KICK", "BITE", "SHOCK_WAVE" }, SITRUS),
})
extras({349}, {
  mon("PERSIAN", { "BITE", "SHADOW_BALL", "PAY_DAY", "HYPNOSIS" }, H),
  mon("DUGTRIO", { "MAGNITUDE", "SLASH", "ROCK_SLIDE", "SAND_ATTACK" }, H),
})
team({350}, {
  mon("MAROWAK", { "EARTHQUAKE", "ROCK_SLIDE", "DOUBLE_EDGE", "SWORDS_DANCE" }),
  mon("DUGTRIO", { "EARTHQUAKE", "ROCK_SLIDE", "SLASH", "SAND_ATTACK" }),
  mon("NIDOQUEEN", { "EARTHQUAKE", "BODY_SLAM", "SHADOW_BALL", "DOUBLE_KICK" }),
  mon("NIDOKING", { "EARTHQUAKE", "MEGAHORN", "THRASH", "SHOCK_WAVE" }),
  mon("RHYDON", { "EARTHQUAKE", "ROCK_SLIDE", "STOMP", "BRICK_BREAK" }, { item = "SOFT_SAND" }),
})
extras({350}, { mon("GOLEM", { "EARTHQUAKE", "ROCK_SLIDE", "EXPLOSION", "DEFENSE_CURL" }, H) })

-- RIVAL, ROUTE 22 EARLY (0 badges)
local pidgey9 = mon("PIDGEY", { "TACKLE", "GUST", "SAND_ATTACK", "PURSUIT" })
team({329}, { pidgey9, mon("SQUIRTLE", { "BUBBLE", "TACKLE", "TAIL_WHIP", "YAWN" }, ORAN) })
-- Vine Whip comes at level 10 in the ROM's list, and he is at 9 (gpicart, 2026-12-26).
team({330}, { pidgey9,
  mon("BULBASAUR", { "TACKLE", "VINE_WHIP", "GROWL", "CHARM" }, { item = "ORAN_BERRY", early = "VINE_WHIP" }) })
team({331}, { pidgey9, mon("CHARMANDER", { "EMBER", "SCRATCH", "BITE", "GROWL" }, ORAN) })
extras({329, 330, 331}, {
  mon("RATTATA", { "TACKLE", "QUICK_ATTACK", "BITE", "TAIL_WHIP" }),
  mon("SPEAROW", { "PECK", "QUICK_ATTACK", "LEER", "GROWL" }),
  mon("NIDORAN_M", { "PECK", "LEER", "FOCUS_ENERGY", "DISABLE" }),
  mon("MANKEY", { "SCRATCH", "ROCK_TOMB", "LEER", "MEDITATE" }),
})

-- RIVAL, CERULEAN (1 badge)
local pidgeotto17 = mon("PIDGEOTTO", { "AERIAL_ACE", "GUST", "QUICK_ATTACK", "SAND_ATTACK" })
local abra16 = mon("ABRA", { "SEISMIC_TOSS", "THUNDER_WAVE", "REFLECT", "LIGHT_SCREEN" })
local rattata15 = mon("RATTATA", { "HYPER_FANG", "QUICK_ATTACK", "BITE", "TAIL_WHIP" })
team({332}, {
  pidgeotto17,
  abra16,
  rattata15,
  mon("WARTORTLE", { "WATER_PULSE", "DIG", "YAWN", "TACKLE" }, ORAN),
})
team({333}, {
  pidgeotto17,
  abra16,
  rattata15,
  mon("IVYSAUR", { "SLEEP_POWDER", "LEECH_SEED", "GIGA_DRAIN", "POISONPOWDER" }, ORAN),
})
team({334}, { pidgeotto17, abra16, rattata15, mon("CHARMANDER", { "EMBER", "METAL_CLAW", "BITE", "GROWL" }, ORAN) })
local spearow = { "AERIAL_ACE", "PECK", "QUICK_ATTACK", "LEER" }
local exeggcute = { "BULLET_SEED", "HYPNOSIS", "LEECH_SEED", "REFLECT" }
local growlithe15 = { "EMBER", "ROAR", "LEER", "HOWL" }
extras({332}, { mon("GROWLITHE", growlithe15, H), mon("EXEGGCUTE", exeggcute) })
extras({333}, { mon("GROWLITHE", growlithe15, H), mon("SPEAROW", spearow) })
extras({334}, { mon("EXEGGCUTE", exeggcute, H), mon("SPEAROW", spearow) })

-- RIVAL, S.S. ANNE (2 badges)
local raticate16 = mon("RATICATE", { "HYPER_FANG", "QUICK_ATTACK", "BITE", "TAIL_WHIP" })
local kadabra18 = mon("KADABRA", { "CONFUSION", "DISABLE", "KINESIS", "THUNDER_WAVE" })
local wartortle = mon("WARTORTLE", { "WATER_PULSE", "BITE", "WITHDRAW", "YAWN" }, ORAN)
local ivysaur = mon("IVYSAUR", { "RAZOR_LEAF", "LEECH_SEED", "SLEEP_POWDER", "TACKLE" }, ORAN)
local charmeleon = mon("CHARMELEON", { "EMBER", "METAL_CLAW", "BITE", "SMOKESCREEN" }, ORAN)
team({426}, { pidgeotto17, raticate16, kadabra18, wartortle })
team({427}, { pidgeotto17, raticate16, kadabra18, ivysaur })
team({428}, { pidgeotto17, raticate16, kadabra18, charmeleon })
local growlithe16 = { "EMBER", "BITE", "LEER", "ROAR" }
extras({426}, { mon("GROWLITHE", growlithe16, H), mon("EXEGGCUTE", exeggcute, H) })
extras({427}, { mon("GROWLITHE", growlithe16, H), mon("SPEAROW", spearow, H) })
extras({428}, { mon("EXEGGCUTE", exeggcute, H), mon("SPEAROW", spearow, H) })

-- RIVAL, POKEMON TOWER (3 badges)
local growlithe22 = mon("GROWLITHE", { "EMBER", "BITE", "HOWL", "ROAR" })
local exeggcute22 = mon("EXEGGCUTE", { "CONFUSION", "HYPNOSIS", "LEECH_SEED", "REFLECT" })
local gyarados22 = mon("GYARADOS", { "THRASH", "WATER_PULSE", "BITE", "THUNDER_WAVE" })
team({429}, { pidgeotto17, growlithe22, exeggcute22, kadabra18, wartortle })
team({430}, { pidgeotto17, gyarados22, growlithe22, kadabra18, ivysaur })
team({431}, { pidgeotto17, exeggcute22, gyarados22, kadabra18, charmeleon })
extras({429, 430, 431}, { mon("RATICATE", { "HYPER_FANG", "QUICK_ATTACK", "BITE", "SCARY_FACE" }, H) })

-- RIVAL, SILPH CO. (5 badges)
local pidgeot37 = mon("PIDGEOT", { "AERIAL_ACE", "QUICK_ATTACK", "STEEL_WING", "FEATHERDANCE" })
local growlithe35 = mon("GROWLITHE", { "FLAME_WHEEL", "BITE", "AERIAL_ACE", "ROAR" })
local exeggcute35 = mon("EXEGGCUTE", { "GIGA_DRAIN", "CONFUSION", "LEECH_SEED", "STUN_SPORE" })
local gyarados35 = mon("GYARADOS", { "WATERFALL", "BITE", "TAUNT", "THUNDER_WAVE" })
local alakazam35 = mon("ALAKAZAM", { "PSYBEAM", "CALM_MIND", "RECOVER", "REFLECT" })
team({432}, { pidgeot37, growlithe35, exeggcute35, alakazam35,
  mon("BLASTOISE", { "WATERFALL", "BITE", "RAPID_SPIN", "YAWN" }, SITRUS) })
team({433}, { pidgeot37, gyarados35, growlithe35, alakazam35,
  mon("VENUSAUR", { "RAZOR_LEAF", "LEECH_SEED", "SLEEP_POWDER", "SYNTHESIS" }, SITRUS) })
team({434}, { pidgeot37, exeggcute35, gyarados35, alakazam35,
  mon("CHARIZARD", { "FLAMETHROWER", "WING_ATTACK", "DRAGON_CLAW", "SMOKESCREEN" }, SITRUS) })
extras({432, 433, 434}, { mon("RHYHORN", { "STOMP", "MAGNITUDE", "ROCK_SLIDE", "SCARY_FACE" }, H) })

-- RIVAL, ROUTE 22 LATE (8 badges)
local rhyhorn45 = mon("RHYHORN", { "EARTHQUAKE", "ROCK_SLIDE", "TAKE_DOWN", "SCARY_FACE" })
local growlithe45 = mon("GROWLITHE", { "FLAMETHROWER", "CRUNCH", "AERIAL_ACE", "ROAR" })
local exeggcute45 = mon("EXEGGCUTE", { "PSYCHIC", "GIGA_DRAIN", "SLEEP_POWDER", "LEECH_SEED" })
local gyarados45 = mon("GYARADOS", { "WATERFALL", "EARTHQUAKE", "BITE", "THUNDER_WAVE" })
local alakazam47 = mon("ALAKAZAM", { "PSYCHIC", "SHADOW_BALL", "CALM_MIND", "RECOVER" })
team({435}, { pidgeot37, rhyhorn45, growlithe45, exeggcute45, alakazam47,
  mon("BLASTOISE", { "SURF", "ICE_BEAM", "EARTHQUAKE", "BITE" }, SITRUS) })
team({436}, { pidgeot37, rhyhorn45, gyarados45, growlithe45, alakazam47,
  mon("VENUSAUR", { "GIGA_DRAIN", "SLUDGE_BOMB", "EARTHQUAKE", "SLEEP_POWDER" }, SITRUS) })
team({437}, { pidgeot37, rhyhorn45, exeggcute45, gyarados45, alakazam47,
  mon("CHARIZARD", { "FLAMETHROWER", "DRAGON_CLAW", "AERIAL_ACE", "EARTHQUAKE" }, SITRUS) })

-- ELITE FOUR (8 badges), first time and rematch
extras({410, 735}, { mon("STARMIE", { "SURF", "ICE_BEAM", "PSYCHIC", "RECOVER" }, H) })
extras({411, 736}, { mon("POLIWRATH", { "SURF", "BRICK_BREAK", "BODY_SLAM", "HYPNOSIS" }, H) })
extras({412, 737}, { mon("WEEZING", { "SLUDGE_BOMB", "THUNDERBOLT", "WILL_O_WISP", "EXPLOSION" }, H) })
extras({413, 738}, { mon("CHARIZARD", { "FLAMETHROWER", "DRAGON_CLAW", "AERIAL_ACE", "EARTHQUAKE" }, H) })

-- CHAMPION (8 badges); the rematch stays as in the game
local pidgeot59 = mon("PIDGEOT", { "AERIAL_ACE", "QUICK_ATTACK", "STEEL_WING", "FEATHERDANCE" })
local rhydon59 = mon("RHYDON", { "EARTHQUAKE", "ROCK_SLIDE", "BRICK_BREAK", "SCARY_FACE" })
local arcanine59 = mon("ARCANINE", { "EXTREMESPEED", "FLAMETHROWER", "CRUNCH", "ROAR" })
local exeggutor59 = mon("EXEGGUTOR", { "PSYCHIC", "GIGA_DRAIN", "SLEEP_POWDER", "LIGHT_SCREEN" })
local gyarados59 = mon("GYARADOS", { "HYDRO_PUMP", "EARTHQUAKE", "BITE", "THUNDER_WAVE" })
team({438}, { pidgeot59, alakazam47, rhydon59, arcanine59, exeggutor59,
  mon("BLASTOISE", { "HYDRO_PUMP", "ICE_BEAM", "EARTHQUAKE", "BITE" }, SITRUS) })
team({439}, { pidgeot59, alakazam47, rhydon59, gyarados59, arcanine59,
  mon("VENUSAUR", { "SOLARBEAM", "SUNNY_DAY", "SLUDGE_BOMB", "SYNTHESIS" }, SITRUS) })
team({440}, { pidgeot59, alakazam47, rhydon59, exeggutor59, gyarados59,
  mon("CHARIZARD", { "FIRE_BLAST", "AERIAL_ACE", "DRAGON_CLAW", "EARTHQUAKE" }, SITRUS) })

-- What gpicart changed after (2026-12-24): of the game's own Pokemon and the
-- ones above, those that should have evolved by then, second ones of a kind
-- and very weak ones.
swap({332}, {  -- Rival
  { "ABRA", mon("KADABRA", { "CONFUSION", "SHOCK_WAVE", "CALM_MIND", "THIEF" }) },
})
swap({333}, {  -- Rival
  { "ABRA", mon("KADABRA", { "CONFUSION", "SHOCK_WAVE", "CALM_MIND", "THIEF" }) },
  { "SPEAROW", mon("RHYHORN", { "MAGNITUDE", "ROCK_TOMB", "TAIL_WHIP", "CURSE" }) },
})
swap({334}, {  -- Rival
  { "ABRA", mon("KADABRA", { "CONFUSION", "SHOCK_WAVE", "CALM_MIND", "THIEF" }) },
  { "SPEAROW", mon("RHYHORN", { "MAGNITUDE", "ROCK_TOMB", "TAIL_WHIP", "CURSE" }) },
  { "CHARMANDER", mon("CHARMELEON", { "EMBER", "METAL_CLAW", "AERIAL_ACE", "BITE" }) },
})
swap({427, 428}, {  -- Rival
  { "SPEAROW", mon("RHYHORN", { "MAGNITUDE", "ROCK_TOMB", "TAIL_WHIP", "CURSE" }) },
})
swap({432}, {  -- Rival
  { "GROWLITHE", mon("ARCANINE", { "FLAME_WHEEL", "TAKE_DOWN", "CRUNCH", "DIG" }) },
  { "EXEGGCUTE", mon("EXEGGUTOR", { "HYPNOSIS", "CONFUSION", "GIGA_DRAIN", "LEECH_SEED" }) },
})
swap({433}, {  -- Rival
  { "GROWLITHE", mon("ARCANINE", { "FLAME_WHEEL", "TAKE_DOWN", "CRUNCH", "DIG" }) },
})
swap({434}, {  -- Rival
  { "EXEGGCUTE", mon("EXEGGUTOR", { "SLEEP_POWDER", "CONFUSION", "GIGA_DRAIN", "LEECH_SEED" }) },
})
swap({435}, {  -- Rival
  { "RHYHORN", mon("RHYDON", { "EARTHQUAKE", "ROCK_SLIDE", "STOMP", "DOUBLE_EDGE" }) },
  { "GROWLITHE", mon("ARCANINE", { "FLAMETHROWER", "BODY_SLAM", "CRUNCH", "IRON_TAIL" }) },
  { "EXEGGCUTE", mon("EXEGGUTOR", { "SLEEP_POWDER", "PSYCHIC", "GIGA_DRAIN", "LEECH_SEED" }) },
})
swap({436}, {  -- Rival
  { "RHYHORN", mon("RHYDON", { "EARTHQUAKE", "ROCK_SLIDE", "STOMP", "DOUBLE_EDGE" }) },
  { "GROWLITHE", mon("ARCANINE", { "FLAMETHROWER", "BODY_SLAM", "CRUNCH", "IRON_TAIL" }) },
})
swap({437}, {  -- Rival
  { "RHYHORN", mon("RHYDON", { "EARTHQUAKE", "ROCK_SLIDE", "STOMP", "DOUBLE_EDGE" }) },
  { "EXEGGCUTE", mon("EXEGGUTOR", { "SLEEP_POWDER", "PSYCHIC", "GIGA_DRAIN", "LEECH_SEED" }) },
})
swap({411}, {  -- Bruno
  { "ONIX", mon("PRIMEAPE", { "CROSS_CHOP", "ROCK_SLIDE", "EARTHQUAKE", "FACADE" }) },
  { "ONIX", mon("GOLEM", { "EARTHQUAKE", "ROCK_SLIDE", "EXPLOSION", "DOUBLE_EDGE" }) },
})
swap({412}, {  -- Agatha
  { "HAUNTER", mon("HYPNO", { "HYPNOSIS", "PSYCHIC", "DREAM_EATER", "CALM_MIND" }) },
})
swap({413}, {  -- Lance
  { "DRAGONAIR", mon("DRAGONITE", { "DRAGON_DANCE", "EARTHQUAKE", "AERIAL_ACE", "DRAGON_CLAW" }) },
})
swap({736}, {  -- Bruno
  { "STEELIX", mon("HERACROSS", { "MEGAHORN", "BRICK_BREAK", "ROCK_SLIDE", "SWORDS_DANCE" }) },
})

-- Who has an ability of the later games first (src/abilities/Worth.lua), as
-- gpicart approved them (2026-12-30).  BROCK, MISTY and LT. SURGE have nobody
-- who gains by one.
signature({348}, "MEOWTH")                                -- Giovanni, hideout
signature({349}, "NIDOQUEEN")                             -- Silph Co.
signature({350}, "NIDOKING")                              -- the gym
signature({417}, "TANGELA")                               -- Erika
signature({418}, "VENOMOTH")                              -- Koga
signature({419}, "NINETALES")                             -- Blaine
signature({420}, "ALAKAZAM")                              -- Sabrina
signature({429, 430, 431}, "KADABRA")                     -- Rival, Pokemon Tower
signature({432, 433, 434, 435, 436, 437}, "ALAKAZAM")     -- Silph Co. and Route 22
signature({410, 735}, "CLOYSTER")                         -- Lorelei
signature({411}, "HITMONCHAN")                            -- Bruno
signature({736}, "HERACROSS")
signature({412, 737}, "GOLBAT")                           -- Agatha
signature({413, 738}, "DRAGONITE")                        -- Lance
signature({438, 439, 440}, "ALAKAZAM")                    -- Champion
signature({739, 740, 741}, "HERACROSS")

return boss
