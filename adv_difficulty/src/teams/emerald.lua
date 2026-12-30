-- Boss teams for Emerald on HARD and ULTRA (docs/dev/challenge-plan.md,
-- "Difficulty"): the 8 leaders (Juan 8th), the Elite Four, Wallace,
-- May/Brendan, Wally, Maxie, Archie, their admins and Steven at Meteor
-- Falls (PR 8).
-- gpicart approved every team as a table (2026-12-24).
--
-- Rows are written with src/shared/Rows.lua: team(ids, rows) replaces the
-- ROM's team, extras(ids, rows) adds to it.  The comment over a boss says how
-- many badges the player has at that fight: it sets how strong a taught move
-- may be (docs/dev/challenge-plan.md, "Difficulty").
local boss = require((...):gsub("teams%.emerald$", "shared.Rows")).new()
local team, extras, mon, H = boss.team, boss.addTo, boss.mon, boss.HARD
local swap, signature = boss.swap, boss.signature

-- ROXANNE (0 badges)
team({265}, {
  mon("CORSOLA", { "WATER_PULSE", "ROCK_TOMB", "CALM_MIND", "TACKLE" }),
  mon("GEODUDE", { "ROCK_TOMB", "ROLLOUT", "DEFENSE_CURL", "TACKLE" }),
  mon("NOSEPASS", { "ROCK_TOMB", "MAGNITUDE", "THUNDER_WAVE", "HARDEN" },
    { item = "ORAN_BERRY", ability = "STURDY" }),
})
extras({265}, {
  mon("ARON", { "TACKLE", "ROCK_TOMB", "MUD_SLAP", "HARDEN" }, { ability = "STURDY" }),
  mon("LILEEP", { "BULLET_SEED", "ASTONISH", "RECOVER", "MUD_SLAP" }),
  mon("ANORITH", { "ROCK_TOMB", "WATER_PULSE", "FURY_CUTTER", "HARDEN" }),
})

-- BRAWLY (1 badge)
team({266}, {
  mon("SABLEYE", { "SEISMIC_TOSS", "RECOVER", "TOXIC", "AERIAL_ACE" }),
  mon("SHROOMISH", { "STUN_SPORE", "LEECH_SEED", "GIGA_DRAIN", "TACKLE" }),
  mon("MAKUHITA", { "FAKE_OUT", "ARM_THRUST", "VITAL_THROW", "BULK_UP" },
    { item = "SITRUS_BERRY", ability = "THICK_FAT" }),
})
extras({266}, {
  mon("MACHOP", { "KARATE_CHOP", "SEISMIC_TOSS", "FOCUS_ENERGY", "ROCK_TOMB" }, H),
  mon("HERACROSS", { "ROCK_SMASH", "ROCK_TOMB", "ENDURE", "FLAIL" }),
  mon("MEDITITE", { "CONFUSION", "ROCK_TOMB", "SEISMIC_TOSS", "DETECT" }),
})

-- WATTSON (2 badges)
team({267}, {
  mon("VOLTORB", { "SHOCK_WAVE", "ROLLOUT", "SCREECH", "SELFDESTRUCT" }),
  mon("ELECTRIKE", { "SPARK", "QUICK_ATTACK", "THUNDER_WAVE", "HOWL" }),
  mon("MAGNETON", { "SHOCK_WAVE", "THUNDER_WAVE", "SONICBOOM", "SUPERSONIC" }),
  mon("MANECTRIC", { "SPARK", "QUICK_ATTACK", "HOWL", "THUNDER_WAVE" }, { item = "SITRUS_BERRY" }),
})
extras({267}, {
  mon("CHINCHOU", { "WATER_PULSE", "SHOCK_WAVE", "THUNDER_WAVE", "SUPERSONIC" }, H),
  mon("PIKACHU", { "SHOCK_WAVE", "THUNDER_WAVE", "DIG", "SWIFT" }, H),
})

-- FLANNERY (3 badges)
team({268}, {
  mon("NUMEL", { "OVERHEAT", "MAGNITUDE", "ROCK_TOMB", "SUNNY_DAY" }),
  mon("SLUGMA", { "OVERHEAT", "ROCK_THROW", "YAWN", "LIGHT_SCREEN" }),
  mon("CAMERUPT", { "OVERHEAT", "MAGNITUDE", "ROCK_TOMB", "SUNNY_DAY" }),
  mon("TORKOAL", { "OVERHEAT", "BODY_SLAM", "SUNNY_DAY", "PROTECT" }, { item = "WHITE_HERB" }),
})
extras({268}, {
  mon("VULPIX", { "OVERHEAT", "WILL_O_WISP", "CONFUSE_RAY", "QUICK_ATTACK" }, H),
  mon("HOUNDOOM", { "EMBER", "WILL_O_WISP", "PURSUIT", "SMOG" }, H),
})

-- NORMAN (4 badges)
team({269}, {
  mon("SWELLOW", { "AERIAL_ACE", "FACADE", "QUICK_ATTACK", "FOCUS_ENERGY" }),
  mon("VIGOROTH", { "SLASH", "FACADE", "BULK_UP", "ENCORE" }),
  mon("LINOONE", { "HEADBUTT", "FACADE", "FURY_SWIPES", "SAND_ATTACK" }, { item = "SITRUS_BERRY" }),
  mon("SLAKING", { "FACADE", "FAINT_ATTACK", "COUNTER", "YAWN" }, { item = "SILK_SCARF" }),
})
extras({269}, {
  mon("ZANGOOSE", { "SLASH", "QUICK_ATTACK", "SWORDS_DANCE", "FURY_CUTTER" }, H),
  mon("KECLEON", { "SWIFT", "SHOCK_WAVE", "THUNDER_WAVE", "THIEF" }, H),
})

-- WINONA (5 badges)
team({270}, {
  mon("XATU", { "NIGHT_SHADE", "AERIAL_ACE", "THUNDER_WAVE", "CALM_MIND" }),
  mon("TROPIUS", { "SUNNY_DAY", "SOLARBEAM", "AERIAL_ACE", "STOMP" }),
  mon("PELIPPER", { "WATER_PULSE", "AERIAL_ACE", "PROTECT", "SUPERSONIC" }),
  mon("SKARMORY", { "STEEL_WING", "AERIAL_ACE", "DRILL_PECK", "TOXIC" }),
  mon("ALTARIA", { "DRAGON_CLAW", "EARTHQUAKE", "AERIAL_ACE", "SING" }, { item = "SITRUS_BERRY" }),
})
extras({270}, {
  mon("SWELLOW", { "AERIAL_ACE", "QUICK_ATTACK", "FACADE", "STEEL_WING" }, { ability = "GUTS", hard = true }),
})

-- TATE & LIZA (6 badges, double battle): Claydol's Earthquake beside partners
-- that float or fly.  Chimecho floats, and Icy Wind slows both in front
-- (gpicart approved it, 2026-12-27).
extras({271}, {
  mon("MEDICHAM", { "HI_JUMP_KICK", "FAKE_OUT", "ROCK_SLIDE", "SHADOW_BALL" }, H),
  mon("CHIMECHO", { "HYPNOSIS", "ICY_WIND", "SHOCK_WAVE", "CONFUSION" }, H),
})

-- JUAN (7 badges)
team({272}, {
  mon("LUDICOLO", { "WATER_PULSE", "GIGA_DRAIN", "LEECH_SEED", "RAIN_DANCE" }),
  mon("WHISCASH", { "EARTHQUAKE", "WATER_PULSE", "AMNESIA", "RAIN_DANCE" }),
  mon("SEALEO", { "AURORA_BEAM", "WATER_PULSE", "BODY_SLAM", "ENCORE" }),
  mon("CRAWDAUNT", { "CRABHAMMER", "KNOCK_OFF", "SWORDS_DANCE", "BRICK_BREAK" }),
  mon("KINGDRA", { "WATER_PULSE", "ICE_BEAM", "DRAGONBREATH", "REST" }, { item = "CHESTO_BERRY" }),
})
extras({272}, {
  mon("STARMIE", { "BUBBLEBEAM", "SWIFT", "CONFUSE_RAY", "RECOVER" }, H),
})

-- RIVAL, RUSTBORO (1 badge): the third Pokemon of their Route 110 team
-- joins on HARD.
local rustboroCommon = {
  mon("ZIGZAGOON", { "TACKLE", "TAIL_WHIP", "SAND_ATTACK", "PURSUIT" }),
  mon("TAILLOW", { "WING_ATTACK", "QUICK_ATTACK", "FOCUS_ENERGY", "GROWL" }),
  mon("SHROOMISH", { "ABSORB", "STUN_SPORE", "LEECH_SEED", "TACKLE" }),
}
local function withFirst(first)
  local out = { first }
  for _, row in ipairs(rustboroCommon) do out[#out + 1] = row end
  return out
end
team({592, 768}, {  -- player Treecko: rival Torchic
  mon("LOTAD", { "WATER_GUN", "ABSORB", "ASTONISH", "GROWL" }),
  mon("TORCHIC", { "EMBER", "SCRATCH", "FOCUS_ENERGY", "COUNTER" }, { item = "ORAN_BERRY" }),
})
extras({592, 768}, withFirst(mon("WINGULL", { "WATER_GUN", "GUST", "SUPERSONIC", "GROWL" }, H)))
team({593, 600}, {  -- player Mudkip: rival Treecko
  mon("WINGULL", { "WATER_GUN", "GUST", "SUPERSONIC", "GROWL" }),
  mon("TREECKO", { "ABSORB", "QUICK_ATTACK", "LEECH_SEED", "DRAGONBREATH" }, { item = "ORAN_BERRY" }),
})
extras({593, 600}, withFirst(mon("SLUGMA", { "EMBER", "SMOG", "YAWN", "ACID_ARMOR" }, H)))
team({599}, {  -- player Torchic: rival Mudkip (Brendan)
  mon("SLUGMA", { "EMBER", "SMOG", "YAWN", "ACID_ARMOR" }),
  mon("MUDKIP", { "WATER_GUN", "MUD_SLAP", "TACKLE", "CURSE" }, { item = "ORAN_BERRY" }),
})
team({769}, {  -- player Torchic: rival Mudkip (May)
  mon("TORKOAL", { "EMBER", "SMOG", "CURSE", "YAWN" }),
  mon("MUDKIP", { "WATER_GUN", "MUD_SLAP", "TACKLE", "CURSE" }, { item = "ORAN_BERRY" }),
})
extras({599, 769}, withFirst(mon("LOTAD", { "WATER_GUN", "ABSORB", "ASTONISH", "GROWL" }, H)))

-- RIVAL, ROUTE 110 (2 badges)
local r110 = {
  mon("ZIGZAGOON", { "HEADBUTT", "SAND_ATTACK", "TAIL_WHIP", "PURSUIT" }, H),
  mon("TAILLOW", { "WING_ATTACK", "QUICK_ATTACK", "FOCUS_ENERGY", "AERIAL_ACE" }, H),
  mon("SHROOMISH", { "MEGA_DRAIN", "STUN_SPORE", "LEECH_SEED", "TACKLE" }),
}
extras({521, 524, 527, 530, 533, 536}, r110)
local wingull18 = mon("WINGULL", { "WATER_GUN", "WING_ATTACK", "SUPERSONIC", "GUST" })
local slugma18 = mon("SLUGMA", { "EMBER", "ROCK_THROW", "YAWN", "SMOG" })
local lombre18 = mon("LOMBRE", { "WATER_GUN", "ABSORB", "ASTONISH", "LEECH_SEED" })
local grovyle20 = mon("GROVYLE", { "ABSORB", "QUICK_ATTACK", "FURY_CUTTER", "DRAGONBREATH" }, { item = "ORAN_BERRY" })
local combusken20 = mon("COMBUSKEN", { "EMBER", "DOUBLE_KICK", "PECK", "SAND_ATTACK" }, { item = "ORAN_BERRY" })
local marshtomp20 = mon("MARSHTOMP", { "MUD_SHOT", "WATER_GUN", "ROCK_TOMB", "CURSE" }, { item = "ORAN_BERRY" })
team({521}, { slugma18, wingull18, grovyle20 })
team({530}, { wingull18, slugma18, grovyle20 })
team({524, 533}, { wingull18, lombre18, combusken20 })
team({527, 536}, { lombre18, slugma18, marshtomp20 })

-- RIVAL, ROUTE 119 (5 badges)
local r119 = {
  mon("TROPIUS", { "RAZOR_LEAF", "STOMP", "SUNNY_DAY", "GROWTH" }, H),
  mon("LINOONE", { "HEADBUTT", "FURY_SWIPES", "SHADOW_BALL", "SAND_ATTACK" }, H),
  mon("SWELLOW", { "AERIAL_ACE", "QUICK_ATTACK", "STEEL_WING", "FOCUS_ENERGY" }, H),
}
extras({522, 525, 528, 531, 534, 537}, r119)
local pelipper29 = mon("PELIPPER", { "WATER_PULSE", "WING_ATTACK", "SUPERSONIC", "PROTECT" })
local slugma29 = mon("SLUGMA", { "EMBER", "ROCK_SLIDE", "AMNESIA", "YAWN" })
local lombre29 = mon("LOMBRE", { "WATER_PULSE", "GIGA_DRAIN", "FAKE_OUT", "FURY_SWIPES" })
local grovyle31 = mon("GROVYLE", { "LEAF_BLADE", "QUICK_ATTACK", "DRAGONBREATH", "SCREECH" },
  { item = "SITRUS_BERRY" })
local combusken31 = mon("COMBUSKEN", { "EMBER", "DOUBLE_KICK", "BULK_UP", "PECK" }, { item = "SITRUS_BERRY" })
local marshtomp31 = mon("MARSHTOMP", { "MUD_SHOT", "WATER_PULSE", "ROCK_SLIDE", "TAKE_DOWN" },
  { item = "SITRUS_BERRY" })
team({522}, { slugma29, pelipper29, grovyle31 })
team({531}, { slugma29, lombre29, grovyle31 })
team({525, 534}, { pelipper29, lombre29, combusken31 })
team({528, 537}, { lombre29, slugma29, marshtomp31 })

-- RIVAL, LILYCOVE (6 badges)
local lily = {
  mon("LINOONE", { "HEADBUTT", "FURY_SWIPES", "SHADOW_BALL", "SAND_ATTACK" }, H),
  mon("SWELLOW", { "AERIAL_ACE", "QUICK_ATTACK", "FACADE", "STEEL_WING" }, { ability = "GUTS", hard = true }),
}
extras({661, 662, 663, 664, 665, 666}, lily)
local tropius31 = mon("TROPIUS", { "MAGICAL_LEAF", "STOMP", "AERIAL_ACE", "GROWTH" })
local slugma32 = mon("SLUGMA", { "EMBER", "ROCK_SLIDE", "AMNESIA", "YAWN" })
local pelipper32 = mon("PELIPPER", { "WATER_PULSE", "AERIAL_ACE", "SUPERSONIC", "PROTECT" })
local ludicolo32 = mon("LUDICOLO", { "WATER_PULSE", "GIGA_DRAIN", "FAKE_OUT", "LEECH_SEED" })
local grovyle34 = mon("GROVYLE", { "LEAF_BLADE", "QUICK_ATTACK", "DRAGONBREATH", "SCREECH" },
  { item = "SITRUS_BERRY" })
local combusken34 = mon("COMBUSKEN", { "EMBER", "BRICK_BREAK", "BULK_UP", "AERIAL_ACE" }, { item = "SITRUS_BERRY" })
local marshtomp34 = mon("MARSHTOMP", { "MUD_SHOT", "WATER_PULSE", "ROCK_SLIDE", "TAKE_DOWN" },
  { item = "SITRUS_BERRY" })
team({661, 664}, { tropius31, slugma32, pelipper32, grovyle34 })
team({662, 665}, { tropius31, pelipper32, ludicolo32, combusken34 })
team({663, 666}, { tropius31, ludicolo32, slugma32, marshtomp34 })

-- WALLY
team({656}, {
  mon("RALTS", { "CONFUSION", "DOUBLE_TEAM", "GROWL", "TELEPORT" }),
})
extras({519, 657, 658, 659, 660}, {
  mon("AZUMARILL", { "DOUBLE_EDGE", "WATERFALL", "ROLLOUT", "DEFENSE_CURL" },
    { ability = "HUGE_POWER", hard = true }),
})

-- TEAM MAGMA
team({597}, {  -- Tabitha, Mt. Chimney (3 badges)
  mon("NUMEL", { "EMBER", "TACKLE", "GROWL", "DEFENSE_CURL" }),
  mon("POOCHYENA", { "BITE", "HOWL", "POISON_FANG", "SAND_ATTACK" }),
  mon("NUMEL", { "EMBER", "MAGNITUDE", "TACKLE", "GROWL" }),
  mon("ZUBAT", { "WING_ATTACK", "BITE", "SUPERSONIC", "ASTONISH" }),
})
extras({597}, {
  mon("KOFFING", { "SMOG", "TACKLE", "POISON_GAS", "WILL_O_WISP" }, H),
  mon("SLUGMA", { "EMBER", "ROCK_THROW", "YAWN", "SMOG" }, H),
})
team({602}, {  -- Maxie, Mt. Chimney (3 badges)
  mon("MIGHTYENA", { "BITE", "SAND_ATTACK", "POISON_FANG", "HOWL" }),
  mon("ZUBAT", { "WING_ATTACK", "BITE", "SUPERSONIC", "ASTONISH" }),
  mon("CAMERUPT", { "EMBER", "MAGNITUDE", "ROCK_TOMB", "FOCUS_ENERGY" }, { item = "SITRUS_BERRY" }),
})
extras({602}, {
  mon("KOFFING", { "SLUDGE", "SMOG", "SCREECH", "WILL_O_WISP" }, H),
  mon("SLUGMA", { "EMBER", "ROCK_THROW", "YAWN", "SMOG" }, H),
  mon("GRIMER", { "SLUDGE", "MINIMIZE", "DISABLE", "MUD_SLAP" }, H),
})
extras({732}, {  -- Tabitha, Magma Hideout (6 badges)
  mon("KOFFING", { "SLUDGE", "SMOKESCREEN", "SHOCK_WAVE", "WILL_O_WISP" }, H),
  mon("SLUGMA", { "EMBER", "ROCK_SLIDE", "YAWN", "LIGHT_SCREEN" }, H),
})
extras({601}, {  -- Maxie, Magma Hideout (6 badges)
  mon("WEEZING", { "SLUDGE", "WILL_O_WISP", "SELFDESTRUCT", "SMOKESCREEN" }, H),
  mon("HOUNDOOM", { "EMBER", "BITE", "ROAR", "WILL_O_WISP" }, H),
  mon("TORKOAL", { "FLAMETHROWER", "BODY_SLAM", "CURSE", "PROTECT" }, H),
})

-- TEAM AQUA
extras({32}, {  -- Shelly, Weather Institute (5 badges)
  mon("GOLBAT", { "WING_ATTACK", "FAINT_ATTACK", "SUPERSONIC", "TOXIC" }, H),
  mon("WAILMER", { "WATER_PULSE", "ROLLOUT", "REST", "ASTONISH" }, H),
  mon("TENTACOOL", { "WATER_PULSE", "ACID", "CONFUSE_RAY", "RAPID_SPIN" }, H),
  mon("SPHEAL", { "AURORA_BEAM", "WATER_PULSE", "ROCK_TOMB", "ICE_BALL" }, H),
})
extras({30}, {  -- Matt, Aqua Hideout (6 badges)
  mon("SHARPEDO", { "BITE", "WATER_PULSE", "SLASH", "TAUNT" }, H),
  mon("WAILMER", { "WATER_PULSE", "ROLLOUT", "REST", "ASTONISH" }, H),
  mon("TENTACRUEL", { "BUBBLEBEAM", "AURORA_BEAM", "CONFUSE_RAY", "TOXIC" }, H),
  mon("CRAWDAUNT", { "KNOCK_OFF", "BUBBLEBEAM", "SWORDS_DANCE", "BRICK_BREAK" }, H),
})
extras({33}, {  -- Shelly, Seafloor Cavern (7 badges)
  mon("TENTACRUEL", { "BUBBLEBEAM", "AURORA_BEAM", "CONFUSE_RAY", "TOXIC" }, H),
  mon("CRAWDAUNT", { "WATERFALL", "KNOCK_OFF", "SWORDS_DANCE", "BRICK_BREAK" }, H),
  mon("SEALEO", { "AURORA_BEAM", "WATER_PULSE", "ENCORE", "REST" }, H),
  mon("WAILMER", { "WATER_PULSE", "ROLLOUT", "REST", "ASTONISH" }, H),
})
extras({34}, {  -- Archie, Seafloor Cavern (7 badges)
  mon("WAILORD", { "WATERFALL", "ROLLOUT", "CURSE", "REST" }, H),
  mon("TENTACRUEL", { "BUBBLEBEAM", "AURORA_BEAM", "CONFUSE_RAY", "TOXIC" }, H),
  mon("CRAWDAUNT", { "WATERFALL", "KNOCK_OFF", "SWORDS_DANCE", "BRICK_BREAK" }, H),
})

-- LEADER REMATCHES (after the champion, 8 badges): the ROM's team, filled to six
extras({770, 771, 772}, {
  mon("RELICANTH", { "WATERFALL", "ROCK_SLIDE", "EARTHQUAKE", "YAWN" }, H),
  mon("AGGRON", { "ROCK_SLIDE", "EARTHQUAKE", "IRON_TAIL", "PROTECT" }, H),
})
extras({774, 775, 776}, {
  mon("BRELOOM", { "MACH_PUNCH", "BRICK_BREAK", "LEECH_SEED", "STUN_SPORE" }, H),
  mon("HERACROSS", { "BRICK_BREAK", "ROCK_SLIDE", "EARTHQUAKE", "BULK_UP" }, H),
})
extras({778, 779, 780}, {
  mon("MINUN", { "THUNDERBOLT", "THUNDER_WAVE", "QUICK_ATTACK", "WISH" }, H),
  mon("PLUSLE", { "THUNDERBOLT", "THUNDER_WAVE", "QUICK_ATTACK", "SUBSTITUTE" }, H),
})
extras({782, 783}, {
  mon("NINETALES", { "OVERHEAT", "FLAMETHROWER", "WILL_O_WISP", "CONFUSE_RAY" }, H),
  mon("HOUNDOOM", { "FLAMETHROWER", "BITE", "WILL_O_WISP", "SUNNY_DAY" }, H),
})
extras({786, 787, 788}, {
  mon("ZANGOOSE", { "CRUSH_CLAW", "BRICK_BREAK", "SWORDS_DANCE", "QUICK_ATTACK" }, H),
  mon("EXPLOUD", { "BODY_SLAM", "EARTHQUAKE", "FLAMETHROWER", "ICE_BEAM" }, H),
})
extras({790}, {
  mon("SWELLOW", { "AERIAL_ACE", "FACADE", "STEEL_WING", "QUICK_ATTACK" }, { ability = "GUTS", hard = true }),
})
extras({794}, {
  mon("CHIMECHO", { "HYPNOSIS", "PSYCHIC", "ICY_WIND", "SHOCK_WAVE" }, H),
})
extras({798, 799}, {
  mon("STARMIE", { "SURF", "PSYCHIC", "THUNDERBOLT", "RECOVER" }, H),
})

-- ELITE FOUR (8 badges)
extras({261}, { mon("SHARPEDO", { "CRUNCH", "SURF", "EARTHQUAKE", "SLASH" }, { item = "SCOPE_LENS", hard = true }) })
extras({262}, {
  mon("SHEDINJA", { "SHADOW_BALL", "AERIAL_ACE", "CONFUSE_RAY", "TOXIC" }, { item = "BRIGHTPOWDER", hard = true }),
})
extras({263}, { mon("LAPRAS", { "ICE_BEAM", "SURF", "THUNDERBOLT", "CONFUSE_RAY" }, H) })
extras({264}, { mon("DRAGONITE", { "DRAGON_CLAW", "AERIAL_ACE", "EARTHQUAKE", "THUNDERBOLT" }, H) })

-- What gpicart changed after (2026-12-24): of the game's own Pokemon and the
-- ones above, those that should have evolved by then, second ones of a kind
-- and very weak ones.
swap({592, 593, 599, 600, 768, 769}, {  -- Rival
  { "ZIGZAGOON", mon("ELECTRIKE", { "SHOCK_WAVE", "THUNDER_WAVE", "HOWL", "SWIFT" }) },
})
swap({521, 524, 527, 530, 533, 536}, {  -- Rival
  { "ZIGZAGOON", mon("ELECTRIKE", { "SHOCK_WAVE", "QUICK_ATTACK", "THUNDER_WAVE", "HOWL" }) },
})
swap({597}, {  -- Tabitha
  { "NUMEL", mon("TORKOAL", { "EMBER", "SUNNY_DAY", "PROTECT", "SMOG" }) },
  { "POOCHYENA", mon("MIGHTYENA", { "BITE", "POISON_FANG", "YAWN", "HOWL" }) },
  { "ZUBAT", mon("GOLBAT", { "AERIAL_ACE", "FAINT_ATTACK", "QUICK_ATTACK", "TOXIC" }) },
})
swap({602}, {  -- Maxie
  { "ZUBAT", mon("GOLBAT", { "AERIAL_ACE", "FAINT_ATTACK", "QUICK_ATTACK", "TOXIC" }) },
})
swap({522, 525, 528, 531, 534, 537, 661, 662, 663, 664, 665, 666}, {  -- Rival
  { "LINOONE", mon("MANECTRIC", { "SPARK", "CRUNCH", "THUNDER_WAVE", "HOWL" }) },
})
swap({732}, {  -- Tabitha
  { "ZUBAT", mon("GOLBAT", { "AERIAL_ACE", "FAINT_ATTACK", "SHADOW_BALL", "STEEL_WING" }) },
})
swap({519, 657, 658, 659, 660}, {  -- Wally
  { "DELCATTY", mon("AGGRON", { "ROCK_SLIDE", "EARTHQUAKE", "DOUBLE_EDGE", "IRON_TAIL" }) },
})
swap({263}, {  -- Glacia
  { "SEALEO", mon("STARMIE", { "SURF", "THUNDERBOLT", "ICE_BEAM", "RECOVER" }) },
  { "SEALEO", mon("MILOTIC", { "SURF", "ICE_BEAM", "RECOVER", "CONFUSE_RAY" }) },
})
swap({264}, {  -- Drake
  { "SHELGON", mon("GYARADOS", { "DRAGON_DANCE", "EARTHQUAKE", "WATERFALL", "DOUBLE_EDGE" }) },
})
swap({335}, {  -- Wallace
  { "WHISCASH", mon("STARMIE", { "SURF", "THUNDERBOLT", "ICE_BEAM", "RECOVER" }) },
})
swap({778}, {  -- Wattson
  { "MAREEP", mon("AMPHAROS", { "THUNDERBOLT", "THUNDER_WAVE", "FIRE_PUNCH", "LIGHT_SCREEN" }) },
  { "MINUN", mon("LANTURN", { "SURF", "THUNDERBOLT", "ICE_BEAM", "CONFUSE_RAY" }) },
  { "PLUSLE", mon("RAICHU", { "THUNDERBOLT", "THUNDER_WAVE", "BRICK_BREAK", "SWIFT" }) },
})
swap({779}, {  -- Wattson
  { "PIKACHU", mon("RAICHU", { "THUNDERBOLT", "THUNDER_WAVE", "BRICK_BREAK", "SWIFT" }) },
  { "FLAAFFY", mon("AMPHAROS", { "THUNDERBOLT", "THUNDER_WAVE", "FIRE_PUNCH", "LIGHT_SCREEN" }) },
  { "MINUN", mon("LANTURN", { "SURF", "THUNDERBOLT", "ICE_BEAM", "CONFUSE_RAY" }) },
})
swap({780}, {  -- Wattson
  { "MINUN", mon("LANTURN", { "SURF", "THUNDERBOLT", "ICE_BEAM", "CONFUSE_RAY" }) },
})
swap({783}, {  -- Flannery
  { "GROWLITHE", mon("ARCANINE", { "FLAMETHROWER", "BODY_SLAM", "CRUNCH", "IRON_TAIL" }) },
  { "PONYTA", mon("RAPIDASH", { "FIRE_BLAST", "BODY_SLAM", "HYPNOSIS", "IRON_TAIL" }) },
})
swap({784}, {  -- Flannery
  { "HOUNDOUR", mon("HOUNDOOM", { "FLAMETHROWER", "FAINT_ATTACK", "WILL_O_WISP", "PURSUIT" }) },
  { "GROWLITHE", mon("ARCANINE", { "FLAMETHROWER", "BODY_SLAM", "CRUNCH", "IRON_TAIL" }) },
})
swap({786, 787}, {  -- Norman
  { "CHANSEY", mon("BLISSEY", { "SEISMIC_TOSS", "THUNDER_WAVE", "SOFTBOILED", "ICE_BEAM" }) },
  { "SPINDA", mon("SWELLOW", { "AERIAL_ACE", "FACADE", "QUICK_ATTACK", "STEEL_WING" }) },
})
swap({788, 789}, {  -- Norman
  { "SPINDA", mon("SWELLOW", { "AERIAL_ACE", "FACADE", "QUICK_ATTACK", "STEEL_WING" }) },
})
swap({790}, {  -- Winona
  { "DRATINI", mon("DRAGONAIR", { "DRAGON_DANCE", "SLAM", "DRAGON_RAGE", "BODY_SLAM" }) },
})
swap({791}, {  -- Winona
  { "HOOTHOOT", mon("NOCTOWL", { "PSYCHIC", "AERIAL_ACE", "SHADOW_BALL", "FEATHERDANCE" }) },
})
swap({794}, {  -- Tate&Liza
  { "SLOWPOKE", mon("SLOWBRO", { "SURF", "PSYCHIC", "THUNDER_WAVE", "CALM_MIND" }) },
})
swap({795, 796}, {  -- Tate&Liza: 795 has Drowzee, 796 Hypno
  { "DROWZEE", mon("CHIMECHO", { "HYPNOSIS", "PSYCHIC", "ICY_WIND", "SHOCK_WAVE" }) },
  { "SLOWPOKE", mon("SLOWBRO", { "SURF", "PSYCHIC", "THUNDER_WAVE", "CALM_MIND" }) },
})
swap({797}, {  -- Tate&Liza
  { "HYPNO", mon("CHIMECHO", { "HYPNOSIS", "PSYCHIC", "ICY_WIND", "SHOCK_WAVE" }) },
})
swap({798}, {  -- Juan
  { "POLIWAG", mon("POLITOED", { "SURF", "HYPNOSIS", "ICE_BEAM", "RAIN_DANCE" }) },
})
swap({799, 800}, {  -- Juan
  { "POLIWHIRL", mon("POLITOED", { "SURF", "HYPNOSIS", "ICE_BEAM", "RAIN_DANCE" }) },
})

-- Who has an ability of the later games first (src/abilities/Worth.lua), as
-- gpicart approved them (2026-12-30).  ROXANNE, WATTSON, NORMAN's
-- rematches, WALLY, PHOEBE, GLACIA and WALLACE have nobody who gains by one.
signature({597}, "TORKOAL")                               -- Tabitha, Mt. Chimney
signature({602}, "GOLBAT")                                -- Maxie, Mt. Chimney
signature({268, 782, 783, 784, 785}, "TORKOAL")           -- Flannery and her rematches
signature({269}, "KECLEON")                               -- Norman
signature({32}, "GOLBAT")                                 -- Shelly, Weather Institute
signature({525, 534, 662, 665}, "COMBUSKEN")              -- Rival, Route 119 and Lilycove
signature({522, 661, 664}, "PELIPPER")                    -- the same
signature({270}, "XATU")                                  -- Winona
signature({790, 791, 792, 793}, "PELIPPER")               -- her rematches
signature({732, 514}, "GOLBAT")                           -- Tabitha, hideout and Space Center
signature({601}, "TORKOAL")                               -- Maxie, Magma Hideout
signature({734}, "CROBAT")                                -- Space Center
signature({30}, "SHARPEDO")                               -- Matt
signature({271, 794, 795, 796, 797}, "XATU")              -- Tate&Liza and their rematches
signature({33}, "CRAWDAUNT")                              -- Shelly, Seafloor Cavern
signature({34}, "SHARPEDO")                               -- Archie
signature({272, 798, 799, 800, 801}, "KINGDRA")           -- Juan and his rematches
signature({774, 775, 776, 777}, "HARIYAMA")               -- Brawly's rematches
signature({261}, "CRAWDAUNT")                             -- Sidney
signature({264}, "SALAMENCE")                             -- Drake
signature({804}, "CRADILY")                               -- Steven

return boss
