-- Hoenn's GRUNTS of TEAM MAGMA and TEAM AQUA on HARD and ULTRA
-- (docs/dev/grunts-plan.md), by Emerald's trainer numbers.  Each takes the level
-- of its slot.  The one of PETALBURG WOODS (10) comes before the first badge and
-- keeps the game's team; 568 is never fought.
--
-- Rows are written with src/shared/Rows.lua: `team` is what one brings on
-- HARD, `more` what ULTRA adds.  The comment says the theme.  The moves are in
-- the learnsets of Emerald and Advance Moves alike, and no stronger than the
-- badges allow (src/Sets.lua's caps), but for what a level gives.
local grunts = require((...):gsub("teams%.grunts_emerald$", "shared.Rows")).new()
local mon = grunts.mon
local function team(id, rows) grunts.team({ id }, rows) end
local function more(id, ...) grunts.addTo({ id }, { mon(...) }) end

-- RUSTURF TUNNEL (1 badge) and the museum of SLATEPORT CITY (2), one after the other
-- The getaway.
team(16, {
  mon("POOCHYENA", { "POISON_FANG", "THIEF", "SAND_ATTACK", "HOWL" }),
  mon("ZIGZAGOON", { "SWIFT", "PURSUIT", "THUNDER_WAVE", "CHARM" }),
})
more(16, "WINGULL", { "WATER_GUN", "GUST", "SUPERSONIC", "TWISTER" })
-- The pier.
team(20, {
  mon("WINGULL", { "WATER_PULSE", "WING_ATTACK", "SUPERSONIC", "MIST" }),
  mon("CARVANHA", { "WATER_PULSE", "THIEF", "ICY_WIND", "FOCUS_ENERGY" }),
})
more(20, "MARILL", { "WATER_PULSE", "ROLLOUT", "DEFENSE_CURL", "CHARM" })
-- Those of always.
team(21, {
  mon("POOCHYENA", { "BITE", "POISON_FANG", "SAND_ATTACK", "HOWL" }),
  mon("ZUBAT", { "AERIAL_ACE", "ASTONISH", "FAINT_ATTACK", "SUPERSONIC" }),
})
more(21, "CORPHISH", { "WATER_PULSE", "ROCK_TOMB", "AERIAL_ACE", "HARDEN" })

-- MT. CHIMNEY (3 badges) and JAGGED PASS (4)
-- More land.
team(579, {
  mon("SANDSHREW", { "ROLLOUT", "AERIAL_ACE", "METAL_CLAW", "DEFENSE_CURL" }),
  mon("NUMEL", { "MAGNITUDE", "EMBER", "ROCK_TOMB", "SCARY_FACE" }),
  mon("GEODUDE", { "MAGNITUDE", "ROCK_TOMB", "ROLLOUT", "DEFENSE_CURL" }),
})
more(579, "TRAPINCH", { "BITE", "ROCK_TOMB", "MUD_SLAP", "SAND_ATTACK" })
-- The builders.
team(146, {
  mon("MACHOP", { "KARATE_CHOP", "ROCK_TOMB", "SEISMIC_TOSS", "FOCUS_ENERGY" }),
  mon("SLUGMA", { "EMBER", "ROCK_THROW", "YAWN", "LIGHT_SCREEN" }),
  mon("MAKUHITA", { "VITAL_THROW", "FAKE_OUT", "ROCK_TOMB", "SAND_ATTACK" }),
})
more(146, "ARON", { "HEADBUTT", "ROCK_TOMB", "METAL_CLAW", "HARDEN" })
-- Smoke, to get away.
team(570, {
  mon("MIGHTYENA", { "BITE", "THIEF", "SAND_ATTACK", "HOWL" }),
  mon("KOFFING", { "SLUDGE", "SHOCK_WAVE", "WILL_O_WISP", "POISON_GAS" }),
  mon("GOLBAT", { "WING_ATTACK", "FAINT_ATTACK", "SUPERSONIC", "WHIRLWIND" }),
})
more(570, "NUMEL", { "MAGNITUDE", "EMBER", "ROCK_TOMB", "SCARY_FACE" })

-- The WEATHER INSTITUTE (5 badges)
-- Rain.
team(17, {
  mon("PELIPPER", { "WATER_PULSE", "AERIAL_ACE", "SHOCK_WAVE", "RAIN_DANCE" }),
  mon("LOMBRE", { "WATERFALL", "GIGA_DRAIN", "FAKE_OUT", "RAIN_DANCE" }),
  mon("LANTURN", { "SPARK", "WATERFALL", "THUNDER_WAVE", "RAIN_DANCE" }),
})
more(17, "CASTFORM", { "RAIN_DANCE", "WATER_PULSE", "SHOCK_WAVE", "THUNDER_WAVE" })
-- Those of always.
team(26, {
  mon("MIGHTYENA", { "BITE", "STRENGTH", "DIG", "HOWL" }),
  mon("CARVANHA", { "WATERFALL", "BITE", "ICY_WIND", "SCARY_FACE" }),
  mon("GOLBAT", { "AERIAL_ACE", "SHADOW_BALL", "SUPERSONIC", "GIGA_DRAIN" }),
})
more(26, "CORPHISH", { "WATERFALL", "KNOCK_OFF", "STRENGTH", "TAUNT" })
-- Hail.
team(18, {
  mon("CASTFORM", { "HAIL", "SHADOW_BALL", "ICY_WIND", "THUNDER_WAVE" }),
  mon("SNORUNT", { "ICY_WIND", "SHADOW_BALL", "HEADBUTT", "HAIL" }),
  mon("SPHEAL", { "AURORA_BEAM", "WATERFALL", "ROCK_SLIDE", "YAWN" }),
})
more(18, "SWABLU", { "AERIAL_ACE", "STEEL_WING", "ASTONISH", "HAZE" })
-- Rare finds.
team(19, {
  mon("KECLEON", { "THUNDERPUNCH", "ICE_PUNCH", "THUNDER_WAVE", "SHADOW_BALL" }),
  mon("CORSOLA", { "ROCK_SLIDE", "BUBBLEBEAM", "CONFUSE_RAY", "REFLECT" }),
  mon("RELICANTH", { "ROCK_SLIDE", "WATERFALL", "YAWN", "AMNESIA" }),
})
more(19, "STARYU", { "WATERFALL", "SWIFT", "ICY_WIND", "THUNDER_WAVE" })
-- The pretty ones.
team(596, {
  mon("ROSELIA", { "GIGA_DRAIN", "SHADOW_BALL", "STUN_SPORE", "LEECH_SEED" }),
  mon("SWABLU", { "AERIAL_ACE", "STEEL_WING", "ASTONISH", "HAZE" }),
  mon("AZUMARILL", { "WATERFALL", "SLAM", "SING", "CHARM" }),
})
more(596, "LUVDISC", { "WATER_PULSE", "ICY_WIND", "CHARM", "SUPERSONIC" })

-- The summit of MT. PYRE (6 badges)
-- The teeth.
team(23, {
  mon("MIGHTYENA", { "BITE", "STRENGTH", "DIG", "HOWL" }),
  mon("CRAWDAUNT", { "WATERFALL", "BRICK_BREAK", "STRENGTH", "SWORDS_DANCE" }),
  mon("SHARPEDO", { "WATERFALL", "BITE", "STRENGTH", "SCREECH" }),
})
more(23, "GOLBAT", { "AERIAL_ACE", "SHADOW_BALL", "SUPERSONIC", "GIGA_DRAIN" })
-- The toughies.
team(24, {
  mon("WHISCASH", { "MAGNITUDE", "WATER_PULSE", "ROCK_TOMB", "TICKLE" }),
  mon("CRAWDAUNT", { "WATERFALL", "BRICK_BREAK", "STRENGTH", "SWORDS_DANCE" }),
  mon("MACHOKE", { "BRICK_BREAK", "THUNDERPUNCH", "ROCK_SLIDE", "BULK_UP" }),
})
more(24, "HARIYAMA", { "VITAL_THROW", "FAKE_OUT", "KNOCK_OFF", "ROCK_TOMB" })
-- A poisoned sea.
team(25, {
  mon("SWALOT", { "SLUDGE", "BODY_SLAM", "YAWN", "SHADOW_BALL" }),
  mon("GOLBAT", { "AERIAL_ACE", "TOXIC", "GIGA_DRAIN", "SUPERSONIC" }),
  mon("TENTACRUEL", { "BUBBLEBEAM", "ACID", "CONFUSE_RAY", "WRAP" }),
})
more(25, "GRIMER", { "SLUDGE", "SHADOW_PUNCH", "DIG", "MINIMIZE" })
-- MT. PYRE's ghosts.
team(569, {
  mon("SHUPPET", { "SHADOW_BALL", "THIEF", "THUNDER_WAVE", "DISABLE" }),
  mon("SABLEYE", { "SHADOW_BALL", "FAINT_ATTACK", "NIGHT_SHADE", "FAKE_OUT" }),
  mon("DUSKULL", { "SHADOW_BALL", "NIGHT_SHADE", "CONFUSE_RAY", "DISABLE" }),
})
more(569, "GOLBAT", { "AERIAL_ACE", "ASTONISH", "SHADOW_BALL", "SCREECH" })

-- TEAM MAGMA's HIDEOUT (6 badges)
-- The slow, always late.
team(716, {
  mon("SLUGMA", { "EMBER", "ROCK_SLIDE", "YAWN", "LIGHT_SCREEN" }),
  mon("NUMEL", { "MAGNITUDE", "ROCK_SLIDE", "STOMP", "FOCUS_ENERGY" }),
  mon("TORKOAL", { "BODY_SLAM", "FIRE_SPIN", "ROCK_SLIDE", "SMOKESCREEN" }),
})
more(716, "SWALOT", { "SLUDGE", "BODY_SLAM", "YAWN", "SHADOW_BALL" })
-- Diggers.
team(717, {
  mon("TRAPINCH", { "DIG", "BITE", "SAND_TOMB", "SAND_ATTACK" }),
  mon("SANDSLASH", { "DIG", "CRUSH_CLAW", "ROCK_SLIDE", "SAND_ATTACK" }),
  mon("DONPHAN", { "HORN_ATTACK", "STRENGTH", "ROCK_SLIDE", "DEFENSE_CURL" }),
})
more(717, "GRAVELER", { "MAGNITUDE", "ROCK_THROW", "ROLLOUT", "DEFENSE_CURL" })
-- The noisy.
team(718, {
  mon("GOLBAT", { "AERIAL_ACE", "SCREECH", "SUPERSONIC", "SHADOW_BALL" }),
  mon("CHIMECHO", { "CONFUSION", "SHOCK_WAVE", "YAWN", "ICY_WIND" }),
  mon("LOUDRED", { "STOMP", "SHADOW_BALL", "ICE_PUNCH", "HOWL" }),
})
more(718, "WIGGLYTUFF", { "STRENGTH", "SING", "FIRE_PUNCH", "SHADOW_BALL" })
-- The pack.
team(729, {
  mon("MIGHTYENA", { "BITE", "STRENGTH", "ROAR", "HOWL" }),
  mon("MANECTRIC", { "SPARK", "CRUNCH", "HOWL", "QUICK_ATTACK" }),
  mon("HOUNDOOM", { "EMBER", "BITE", "SHADOW_BALL", "WILL_O_WISP" }),
})
more(729, "LINOONE", { "HEADBUTT", "DIG", "SHADOW_BALL", "THUNDER_WAVE" })
-- NUMEL shakes the ground, the others float.
team(719, {
  mon("GOLBAT", { "AERIAL_ACE", "SHADOW_BALL", "SUPERSONIC", "FAINT_ATTACK" }),
  mon("BALTOY", { "PSYBEAM", "ANCIENTPOWER", "DIG", "LIGHT_SCREEN" }),
  mon("NUMEL", { "MAGNITUDE", "ROCK_SLIDE", "STOMP", "FOCUS_ENERGY" }),
})
more(719, "SOLROCK", { "ROCK_SLIDE", "CONFUSION", "SHADOW_BALL", "REFLECT" })
-- The sky.
team(720, {
  mon("KADABRA", { "PSYBEAM", "SHADOW_BALL", "THUNDERPUNCH", "LIGHT_SCREEN" }),
  mon("LUNATONE", { "ROCK_SLIDE", "CONFUSION", "HYPNOSIS", "SHADOW_BALL" }),
  mon("SOLROCK", { "ROCK_SLIDE", "CONFUSION", "SUNNY_DAY", "REFLECT" }),
})
more(720, "XATU", { "AERIAL_ACE", "NIGHT_SHADE", "THUNDER_WAVE", "REFLECT" })
-- The one who can't stand heat.
team(721, {
  mon("LOMBRE", { "WATERFALL", "GIGA_DRAIN", "FAKE_OUT", "RAIN_DANCE" }),
  mon("SNORUNT", { "ICY_WIND", "BITE", "HEADBUTT", "SPIKES" }),
  mon("AZUMARILL", { "WATERFALL", "STRENGTH", "ROLLOUT", "CHARM" }),
})
more(721, "GOLBAT", { "AERIAL_ACE", "GIGA_DRAIN", "SCREECH", "STEEL_WING" })
-- Those of always.
team(730, {
  mon("GOLBAT", { "AERIAL_ACE", "SHADOW_BALL", "SUPERSONIC", "GIGA_DRAIN" }),
  mon("NUMEL", { "MAGNITUDE", "ROCK_SLIDE", "STOMP", "FOCUS_ENERGY" }),
  mon("MIGHTYENA", { "BITE", "STRENGTH", "DIG", "HOWL" }),
})
more(730, "GRIMER", { "SLUDGE", "SHADOW_PUNCH", "DIG", "MINIMIZE" })
-- Sun.
team(722, {
  mon("VULPIX", { "FLAMETHROWER", "SUNNY_DAY", "CONFUSE_RAY", "FAINT_ATTACK" }),
  mon("GLOOM", { "GIGA_DRAIN", "SLEEP_POWDER", "SYNTHESIS", "ACID" }),
  mon("TORKOAL", { "SUNNY_DAY", "EMBER", "BODY_SLAM", "YAWN" }),
})
more(722, "SLUGMA", { "EMBER", "ROCK_SLIDE", "YAWN", "LIGHT_SCREEN" })
-- Thieves.
team(723, {
  mon("KECLEON", { "THIEF", "ICE_PUNCH", "THUNDER_WAVE", "SHADOW_BALL" }),
  mon("SABLEYE", { "SHADOW_BALL", "FAINT_ATTACK", "FAKE_OUT", "NIGHT_SHADE" }),
  mon("MIGHTYENA", { "BITE", "THIEF", "DIG", "SAND_ATTACK" }),
})
more(723, "LINOONE", { "COVET", "HEADBUTT", "DIG", "THUNDER_WAVE" })
-- Fire.
team(724, {
  mon("SLUGMA", { "EMBER", "ROCK_SLIDE", "YAWN", "REFLECT" }),
  mon("NUMEL", { "MAGNITUDE", "EMBER", "ROCK_SLIDE", "SCARY_FACE" }),
  mon("COMBUSKEN", { "FIRE_PUNCH", "BRICK_BREAK", "AERIAL_ACE", "ROCK_SLIDE" }),
})
more(724, "VULPIX", { "FLAMETHROWER", "CONFUSE_RAY", "WILL_O_WISP", "QUICK_ATTACK" })
-- Psychics.
team(731, {
  mon("MEDITITE", { "BRICK_BREAK", "CONFUSION", "FAKE_OUT", "DETECT" }),
  mon("BALTOY", { "PSYBEAM", "ROCK_SLIDE", "SHADOW_BALL", "REFLECT" }),
  mon("KADABRA", { "PSYBEAM", "ICE_PUNCH", "THUNDER_WAVE", "RECOVER" }),
})
more(731, "SPOINK", { "PSYBEAM", "CONFUSE_RAY", "SHOCK_WAVE", "REFLECT" })
-- What they dig up.
team(725, {
  mon("LILEEP", { "GIGA_DRAIN", "ROCK_SLIDE", "CONFUSE_RAY", "INGRAIN" }),
  mon("ANORITH", { "ROCK_SLIDE", "AERIAL_ACE", "BRICK_BREAK", "METAL_CLAW" }),
  mon("GRAVELER", { "MAGNITUDE", "ROCK_SLIDE", "STRENGTH", "SELFDESTRUCT" }),
})
more(725, "RELICANTH", { "ROCK_SLIDE", "WATERFALL", "YAWN", "ICY_WIND" })
-- The furious.
team(726, {
  mon("VIGOROTH", { "SLASH", "BRICK_BREAK", "SHADOW_BALL", "ENCORE" }),
  mon("MACHOKE", { "BRICK_BREAK", "ROCK_SLIDE", "STRENGTH", "FOCUS_ENERGY" }),
  mon("ZANGOOSE", { "SLASH", "BRICK_BREAK", "QUICK_ATTACK", "SWORDS_DANCE" }),
})
more(726, "HARIYAMA", { "VITAL_THROW", "FAKE_OUT", "THUNDERPUNCH", "ROCK_SLIDE" })
-- Stone and iron.
team(727, {
  mon("NUMEL", { "MAGNITUDE", "STRENGTH", "ROCK_SLIDE", "HOWL" }),
  mon("RHYHORN", { "ROCK_SLIDE", "DIG", "STOMP", "SCARY_FACE" }),
  mon("DONPHAN", { "HORN_ATTACK", "ROCK_SLIDE", "ROLLOUT", "DEFENSE_CURL" }),
})
more(727, "ARON", { "ROCK_SLIDE", "METAL_CLAW", "HEADBUTT", "DIG" })
-- The wall.
team(728, {
  mon("SWALOT", { "SLUDGE", "GIGA_DRAIN", "YAWN", "AMNESIA" }),
  mon("TORKOAL", { "BODY_SLAM", "EMBER", "SMOKESCREEN", "TOXIC" }),
  mon("SKARMORY", { "STEEL_WING", "AERIAL_ACE", "ROCK_SLIDE", "SAND_ATTACK" }),
})
more(728, "NOSEPASS", { "ROCK_SLIDE", "THUNDERPUNCH", "THUNDER_WAVE", "BLOCK" })

-- TEAM AQUA's HIDEOUT (6 badges)
-- Watchdogs.
team(2, {
  mon("LINOONE", { "HEADBUTT", "DIG", "SHADOW_BALL", "THUNDER_WAVE" }),
  mon("MANECTRIC", { "SPARK", "CRUNCH", "QUICK_ATTACK", "THUNDER_WAVE" }),
  mon("MIGHTYENA", { "BITE", "STRENGTH", "SCARY_FACE", "HOWL" }),
})
more(2, "SHARPEDO", { "WATERFALL", "BITE", "STRENGTH", "SCREECH" })
-- The one with a secret.
team(3, {
  mon("KECLEON", { "PSYBEAM", "THIEF", "THUNDER_WAVE", "FURY_SWIPES" }),
  mon("GOLBAT", { "AERIAL_ACE", "ASTONISH", "SUPERSONIC", "SCREECH" }),
  mon("SABLEYE", { "FAINT_ATTACK", "NIGHT_SHADE", "FURY_SWIPES", "DETECT" }),
})
more(3, "CRAWDAUNT", { "WATERFALL", "BRICK_BREAK", "STRENGTH", "SWORDS_DANCE" })
-- The sleepy.
team(27, {
  mon("SEALEO", { "AURORA_BEAM", "WATER_GUN", "YAWN", "DEFENSE_CURL" }),
  mon("GRUMPIG", { "PSYBEAM", "CONFUSE_RAY", "PSYWAVE", "LIGHT_SCREEN" }),
  mon("WIGGLYTUFF", { "STRENGTH", "SING", "DEFENSE_CURL", "ROLLOUT" }),
})
more(27, "GLOOM", { "ACID", "SLEEP_POWDER", "GIGA_DRAIN", "SWEET_SCENT" })
-- The cool.
team(192, {
  mon("SHARPEDO", { "WATERFALL", "BITE", "ICY_WIND", "SCARY_FACE" }),
  mon("STARMIE", { "BUBBLEBEAM", "ICY_WIND", "THUNDER_WAVE", "RECOVER" }),
  mon("ABSOL", { "BITE", "STRENGTH", "AERIAL_ACE", "SWORDS_DANCE" }),
})
more(192, "MANECTRIC", { "SPARK", "CRUNCH", "QUICK_ATTACK", "THUNDER_WAVE" })
-- The snacks.
team(4, {
  mon("TROPIUS", { "RAZOR_LEAF", "AERIAL_ACE", "STRENGTH", "LEECH_SEED" }),
  mon("SWALOT", { "SLUDGE", "ICE_PUNCH", "YAWN", "ENCORE" }),
  mon("WAILMER", { "WATERFALL", "STRENGTH", "ICY_WIND", "ROLLOUT" }),
})
more(4, "PELIPPER", { "WATER_PULSE", "AERIAL_ACE", "SHOCK_WAVE", "RAIN_DANCE" })
-- Tire you out, then the boom.
team(28, {
  mon("GOLBAT", { "AERIAL_ACE", "TOXIC", "SUPERSONIC", "SCREECH" }),
  mon("LANTURN", { "SPARK", "WATERFALL", "CONFUSE_RAY", "TOXIC" }),
  mon("ELECTRODE", { "SPARK", "SWIFT", "LIGHT_SCREEN", "SELFDESTRUCT" }),
})
more(28, "SEADRA", { "WATER_PULSE", "SMOKESCREEN", "TOXIC", "DISABLE" })
-- Those who teleport.
team(193, {
  mon("GIRAFARIG", { "CONFUSION", "STRENGTH", "SHADOW_BALL", "THUNDER_WAVE" }),
  mon("KADABRA", { "PSYBEAM", "SHOCK_WAVE", "FIRE_PUNCH", "REFLECT" }),
  mon("STARMIE", { "BUBBLEBEAM", "ICY_WIND", "THUNDER_WAVE", "RECOVER" }),
})
more(193, "XATU", { "SHADOW_BALL", "AERIAL_ACE", "NIGHT_SHADE", "THUNDER_WAVE" })
-- The dazed and the impatient.
team(5, {
  mon("SPINDA", { "DIZZY_PUNCH", "PSYBEAM", "HYPNOSIS", "SHADOW_BALL" }),
  mon("PSYDUCK", { "WATERFALL", "CONFUSION", "DISABLE", "BRICK_BREAK" }),
  mon("VIGOROTH", { "SLASH", "BRICK_BREAK", "SHADOW_BALL", "ENCORE" }),
})
more(5, "GOLBAT", { "AERIAL_ACE", "GIGA_DRAIN", "SUPERSONIC", "WHIRLWIND" })

-- The SPACE CENTER (7 badges).  Three of them battle one after the other, and
-- bring two each, or three on ULTRA
-- Rocket fuel.
team(586, {
  mon("KOFFING", { "SLUDGE", "SHOCK_WAVE", "SHADOW_BALL", "SELFDESTRUCT" }),
  mon("GRAVELER", { "MAGNITUDE", "ROCK_SLIDE", "STRENGTH", "SELFDESTRUCT" }),
  mon("ELECTRODE", { "SPARK", "SWIFT", "LIGHT_SCREEN", "SELFDESTRUCT" }),
})
more(586, "TORKOAL", { "EMBER", "BODY_SLAM", "SMOKESCREEN", "SUNNY_DAY" })
-- Dark, and nothing sneaky.
team(22, {
  mon("CACTURNE", { "FAINT_ATTACK", "GIGA_DRAIN", "LEECH_SEED", "SAND_ATTACK" }),
  mon("MIGHTYENA", { "BITE", "STRENGTH", "DIG", "HOWL" }),
  mon("HOUNDOOM", { "EMBER", "BITE", "ROAR", "SMOG" }),
})
more(22, "NUZLEAF", { "FAINT_ATTACK", "GIGA_DRAIN", "FAKE_OUT", "TORMENT" })
-- To the last drop.
team(587, {
  mon("GRIMER", { "SLUDGE", "SHADOW_PUNCH", "DIG", "MINIMIZE" }),
  mon("MAGNETON", { "SPARK", "SWIFT", "THUNDER_WAVE", "SUPERSONIC" }),
  mon("SWALOT", { "SLUDGE", "THUNDERPUNCH", "ENCORE", "YAWN" }),
})
more(587, "KOFFING", { "SLUDGE", "WILL_O_WISP", "SHOCK_WAVE", "SMOKESCREEN" })
-- The guard.
team(116, {
  mon("GOLBAT", { "AERIAL_ACE", "SHADOW_BALL", "SUPERSONIC", "GIGA_DRAIN" }),
  mon("MIGHTYENA", { "BITE", "SHADOW_BALL", "ROAR", "HOWL" }),
  mon("HARIYAMA", { "BRICK_BREAK", "FAKE_OUT", "STRENGTH", "FAINT_ATTACK" }),
})
more(116, "NUMEL", { "MAGNITUDE", "ROCK_SLIDE", "STOMP", "FOCUS_ENERGY" })
-- The first of three in a row: the fast.
team(588, {
  mon("NINJASK", { "AERIAL_ACE", "SHADOW_BALL", "SWORDS_DANCE", "SCREECH" }),
  mon("MANECTRIC", { "SPARK", "CRUNCH", "QUICK_ATTACK", "THUNDER_WAVE" }),
})
more(588, "CROBAT", { "AERIAL_ACE", "SHADOW_BALL", "SUPERSONIC", "GIGA_DRAIN" })
-- The second: the desert.
team(589, {
  mon("CACTURNE", { "FAINT_ATTACK", "GIGA_DRAIN", "LEECH_SEED", "THUNDERPUNCH" }),
  mon("SANDSLASH", { "DIG", "CRUSH_CLAW", "ROCK_SLIDE", "SWORDS_DANCE" }),
})
more(589, "TRAPINCH", { "DIG", "BITE", "ROCK_SLIDE", "SAND_ATTACK" })
-- The third: no rest.
team(590, {
  mon("GRUMPIG", { "PSYBEAM", "SHADOW_BALL", "CONFUSE_RAY", "ICE_PUNCH" }),
  mon("TORKOAL", { "EMBER", "BODY_SLAM", "YAWN", "PROTECT" }),
})
more(590, "MACHOKE", { "BRICK_BREAK", "ROCK_SLIDE", "STRENGTH", "FOCUS_ENERGY" })

-- The SEAFLOOR CAVERN (7 badges)
-- Hail.
team(6, {
  mon("STARMIE", { "HAIL", "BUBBLEBEAM", "ICY_WIND", "THUNDER_WAVE" }),
  mon("TENTACRUEL", { "BUBBLEBEAM", "GIGA_DRAIN", "CONFUSE_RAY", "ICY_WIND" }),
  mon("SEALEO", { "AURORA_BEAM", "WATERFALL", "HAIL", "ENCORE" }),
})
more(6, "WAILMER", { "WATERFALL", "ICY_WIND", "ROLLOUT", "WHIRLPOOL" })
-- Too big for the submarine.
team(7, {
  mon("SEAKING", { "WATERFALL", "HORN_ATTACK", "SUPERSONIC", "ICY_WIND" }),
  mon("AZUMARILL", { "WATERFALL", "STRENGTH", "BRICK_BREAK", "ENCORE" }),
  mon("WAILMER", { "WATERFALL", "STRENGTH", "ROLLOUT", "TICKLE" }),
})
more(7, "WHISCASH", { "MAGNITUDE", "WATERFALL", "ROCK_SLIDE", "AMNESIA" })
-- The power of POKeMON.
team(567, {
  mon("MAGNETON", { "SPARK", "SWIFT", "THUNDER_WAVE", "SUPERSONIC" }),
  mon("MACHOKE", { "BRICK_BREAK", "ROCK_SLIDE", "STRENGTH", "FOCUS_ENERGY" }),
  mon("GYARADOS", { "WATERFALL", "BITE", "STRENGTH", "THUNDER_WAVE" }),
})
more(567, "SHARPEDO", { "WATERFALL", "BITE", "STRENGTH", "SCREECH" })
-- The deep.
team(8, {
  mon("HUNTAIL", { "WATERFALL", "BITE", "SCREECH", "ICY_WIND" }),
  mon("GOREBYSS", { "WATERFALL", "CONFUSION", "SHADOW_BALL", "AMNESIA" }),
  mon("LANTURN", { "SPARK", "WATERFALL", "CONFUSE_RAY", "THUNDER_WAVE" }),
})
more(8, "RELICANTH", { "ROCK_SLIDE", "WATERFALL", "YAWN", "AMNESIA" })
-- Rain.
team(14, {
  mon("PELIPPER", { "RAIN_DANCE", "WATER_PULSE", "AERIAL_ACE", "SHOCK_WAVE" }),
  mon("MANECTRIC", { "SPARK", "CRUNCH", "RAIN_DANCE", "THUNDER_WAVE" }),
  mon("LUDICOLO", { "WATERFALL", "GIGA_DRAIN", "FAKE_OUT", "RAIN_DANCE" }),
})
more(14, "SEADRA", { "WATERFALL", "DRAGONBREATH", "SMOKESCREEN", "ICY_WIND" })

return grunts
