-- The GRUNTS of Ruby (TEAM MAGMA) and Sapphire (TEAM AQUA) on HARD and ULTRA
-- (docs/dev/grunts-plan.md), by the trainer numbers of both.  Each takes the
-- level of its slot.  The one of PETALBURG WOODS (575 and 10) comes before the
-- first badge and keeps the game's team; the rest without a row are never fought.
--
-- Rows are written with src/shared/Rows.lua: `team` is what one brings on
-- HARD, `more` what ULTRA adds; "a crowd", of a lower level, brings four on
-- both.  The comment says the theme.  The moves are in the learnsets of these
-- games, which have no move tutors, and of Advance Moves alike, and no stronger
-- than the badges allow (src/Sets.lua's caps), but for what a level gives.
local grunts = require((...):gsub("teams%.grunts_rs$", "shared.Rows")).new()
local mon = grunts.mon
local function team(id, rows) grunts.team({ id }, rows) end
local function more(id, ...) grunts.addTo({ id }, { mon(...) }) end

-- Ruby's, all of TEAM MAGMA: RUSTURF TUNNEL (1 badge) and the museum of SLATEPORT
-- CITY (2), one after the other
-- The getaway.
team(581, {
  mon("POOCHYENA", { "POISON_FANG", "THIEF", "SAND_ATTACK", "HOWL" }),
  mon("ZIGZAGOON", { "PURSUIT", "THIEF", "TACKLE", "CHARM" }),
})
more(581, "WHISMUR", { "ASTONISH", "POUND", "ROAR", "SHOCK_WAVE" })
-- Dust.
team(585, {
  mon("ZUBAT", { "AERIAL_ACE", "ASTONISH", "SUPERSONIC", "WHIRLWIND" }),
  mon("NUMEL", { "EMBER", "ROCK_TOMB", "TACKLE", "SCARY_FACE" }),
})
more(585, "GEODUDE", { "ROCK_TOMB", "TACKLE", "DEFENSE_CURL", "BLOCK" })
-- Those of always.
team(586, {
  mon("SLUGMA", { "EMBER", "SMOG", "YAWN", "LIGHT_SCREEN" }),
  mon("POOCHYENA", { "BITE", "POISON_FANG", "SAND_ATTACK", "HOWL" }),
})
more(586, "MACHOP", { "KARATE_CHOP", "LOW_KICK", "ROCK_TOMB", "FOCUS_ENERGY" })

-- MT. CHIMNEY (3 badges)
-- More land.
team(579, {
  mon("SANDSHREW", { "ROCK_TOMB", "AERIAL_ACE", "METAL_CLAW", "DEFENSE_CURL" }),
  mon("NUMEL", { "MAGNITUDE", "EMBER", "ROCK_TOMB", "SCARY_FACE" }),
  mon("GEODUDE", { "MAGNITUDE", "ROCK_TOMB", "TACKLE", "DEFENSE_CURL" }),
})
more(579, "TRAPINCH", { "BITE", "ROCK_TOMB", "GUST", "SAND_ATTACK" })

-- The WEATHER INSTITUTE (5 badges)
-- Smoke.
team(582, {
  mon("MIGHTYENA", { "BITE", "STRENGTH", "DIG", "HOWL" }),
  mon("GOLBAT", { "AERIAL_ACE", "SHADOW_BALL", "SUPERSONIC", "GIGA_DRAIN" }),
  mon("KOFFING", { "SLUDGE", "SHOCK_WAVE", "SMOKESCREEN", "WILL_O_WISP" }),
})
more(582, "GRIMER", { "SLUDGE", "DIG", "POISON_GAS", "MINIMIZE" })
-- The pack.
team(591, {
  mon("MIGHTYENA", { "BITE", "STRENGTH", "DIG", "HOWL" }),
  mon("MANECTRIC", { "SPARK", "CRUNCH", "QUICK_ATTACK", "THUNDER_WAVE" }),
  mon("HOUNDOOM", { "EMBER", "BITE", "SHADOW_BALL", "WILL_O_WISP" }),
})
more(591, "NUMEL", { "MAGNITUDE", "STOMP", "EMBER", "FOCUS_ENERGY" })
-- Sun.
team(583, {
  mon("CASTFORM", { "SUNNY_DAY", "EMBER", "SHADOW_BALL", "SHOCK_WAVE" }),
  mon("GLOOM", { "GIGA_DRAIN", "SLEEP_POWDER", "SYNTHESIS", "ACID" }),
  mon("TORKOAL", { "SUNNY_DAY", "EMBER", "BODY_SLAM", "SMOKESCREEN" }),
})
more(583, "VULPIX", { "EMBER", "SUNNY_DAY", "CONFUSE_RAY", "FAINT_ATTACK" })
-- Rare finds.
team(584, {
  mon("KECLEON", { "PSYBEAM", "SHADOW_BALL", "THIEF", "FURY_SWIPES" }),
  mon("LUNATONE", { "ROCK_THROW", "CONFUSION", "HYPNOSIS", "SHADOW_BALL" }),
  mon("SOLROCK", { "ROCK_THROW", "CONFUSION", "SHADOW_BALL", "REFLECT" }),
})
more(584, "RELICANTH", { "ROCK_SLIDE", "WATERFALL", "YAWN", "AMNESIA" })

-- The summit of MT. PYRE (6 badges)
-- MT. PYRE's ghosts.
team(588, {
  mon("SHUPPET", { "SHADOW_BALL", "NIGHT_SHADE", "DISABLE", "SPITE" }),
  mon("SABLEYE", { "SHADOW_BALL", "FAINT_ATTACK", "FAKE_OUT", "NIGHT_SHADE" }),
  mon("DUSKULL", { "SHADOW_BALL", "NIGHT_SHADE", "CONFUSE_RAY", "DISABLE" }),
})
more(588, "GOLBAT", { "AERIAL_ACE", "ASTONISH", "SHADOW_BALL", "SCREECH" })
-- The toughies.
team(589, {
  mon("GRAVELER", { "MAGNITUDE", "ROCK_TOMB", "STRENGTH", "SELFDESTRUCT" }),
  mon("ZANGOOSE", { "SLASH", "BRICK_BREAK", "QUICK_ATTACK", "SHADOW_BALL" }),
  mon("MACHOKE", { "BRICK_BREAK", "STRENGTH", "ROCK_TOMB", "FOCUS_ENERGY" }),
})
more(589, "HARIYAMA", { "VITAL_THROW", "FAKE_OUT", "KNOCK_OFF", "ROCK_TOMB" })
-- MT. CHIMNEY's fire.
team(590, {
  mon("SLUGMA", { "EMBER", "ROCK_THROW", "YAWN", "LIGHT_SCREEN" }),
  mon("NUMEL", { "MAGNITUDE", "STOMP", "EMBER", "FOCUS_ENERGY" }),
  mon("TORKOAL", { "BODY_SLAM", "EMBER", "SMOKESCREEN", "YAWN" }),
})
more(590, "VULPIX", { "EMBER", "CONFUSE_RAY", "WILL_O_WISP", "QUICK_ATTACK" })

-- The HIDEOUT (6 badges)
-- Watchdogs.
team(567, {
  mon("LINOONE", { "HEADBUTT", "DIG", "SHADOW_BALL", "SAND_ATTACK" }),
  mon("MANECTRIC", { "SPARK", "CRUNCH", "QUICK_ATTACK", "THUNDER_WAVE" }),
  mon("MIGHTYENA", { "BITE", "STRENGTH", "SCARY_FACE", "HOWL" }),
})
more(567, "HOUNDOOM", { "EMBER", "BITE", "SHADOW_BALL", "WILL_O_WISP" })
-- A crowd.
team(568, {
  mon("GOLBAT", { "AERIAL_ACE", "SHADOW_BALL", "SUPERSONIC", "GIGA_DRAIN" }),
  mon("MIGHTYENA", { "BITE", "DIG", "ROAR", "HOWL" }),
  mon("SOLROCK", { "ROCK_THROW", "CONFUSION", "SHADOW_BALL", "REFLECT" }),
  mon("NUMEL", { "MAGNITUDE", "EMBER", "STRENGTH", "SCARY_FACE" }),
})
-- Rocket fuel.
team(569, {
  mon("KOFFING", { "SLUDGE", "SHOCK_WAVE", "SHADOW_BALL", "SELFDESTRUCT" }),
  mon("GRAVELER", { "MAGNITUDE", "ROCK_TOMB", "STRENGTH", "SELFDESTRUCT" }),
  mon("ELECTRODE", { "SPARK", "ROLLOUT", "LIGHT_SCREEN", "SELFDESTRUCT" }),
})
more(569, "GRIMER", { "SLUDGE", "SHADOW_PUNCH", "DIG", "MINIMIZE" })
-- The sleepy.
team(592, {
  mon("SWALOT", { "SLUDGE", "BODY_SLAM", "YAWN", "AMNESIA" }),
  mon("GLOOM", { "GIGA_DRAIN", "ACID", "SLEEP_POWDER", "STUN_SPORE" }),
  mon("WIGGLYTUFF", { "STRENGTH", "SING", "SHADOW_BALL", "DISABLE" }),
})
more(592, "TORKOAL", { "BODY_SLAM", "EMBER", "SMOKESCREEN", "YAWN" })
-- Those who teleport.
team(593, {
  mon("GIRAFARIG", { "CONFUSION", "STOMP", "ASTONISH", "AGILITY" }),
  mon("GRUMPIG", { "PSYBEAM", "CONFUSE_RAY", "PSYWAVE", "REFLECT" }),
  mon("KADABRA", { "PSYBEAM", "SHOCK_WAVE", "THIEF", "REFLECT" }),
})
more(593, "BALTOY", { "CONFUSION", "RAPID_SPIN", "HARDEN", "MUD_SLAP" })
-- The dazed and the impatient.
team(570, {
  mon("SPINDA", { "DIZZY_PUNCH", "PSYBEAM", "HYPNOSIS", "SHADOW_BALL" }),
  mon("VIGOROTH", { "SLASH", "BRICK_BREAK", "SHADOW_BALL", "ENCORE" }),
  mon("CAMERUPT", { "MAGNITUDE", "EMBER", "STRENGTH", "AMNESIA" }),
})
more(570, "BALTOY", { "PSYBEAM", "ANCIENTPOWER", "DIG", "LIGHT_SCREEN" })

-- The SEAFLOOR CAVERN (7 badges)
-- Those of always, grown.
team(571, {
  mon("MIGHTYENA", { "BITE", "STRENGTH", "DIG", "HOWL" }),
  mon("CROBAT", { "AERIAL_ACE", "FAINT_ATTACK", "SUPERSONIC", "TOXIC" }),
  mon("CAMERUPT", { "MAGNITUDE", "EMBER", "HOWL", "STOMP" }),
})
more(571, "WEEZING", { "SLUDGE", "SHOCK_WAVE", "WILL_O_WISP", "SMOKESCREEN" })
-- Too big for the submarine.
team(572, {
  mon("DONPHAN", { "HORN_ATTACK", "ROLLOUT", "DEFENSE_CURL", "STRENGTH" }),
  mon("MAGCARGO", { "EMBER", "ROCK_THROW", "YAWN", "STRENGTH" }),
  mon("CAMERUPT", { "MAGNITUDE", "ROCK_SLIDE", "EMBER", "AMNESIA" }),
})
more(572, "SWALOT", { "SLUDGE", "BODY_SLAM", "YAWN", "SHADOW_BALL" })
-- CAMERUPT shakes the ground, the others float.
team(573, {
  mon("CLAYDOL", { "PSYBEAM", "ROCK_TOMB", "LIGHT_SCREEN", "REFLECT" }),
  mon("CROBAT", { "AERIAL_ACE", "FAINT_ATTACK", "SUPERSONIC", "SCREECH" }),
  mon("CAMERUPT", { "MAGNITUDE", "EMBER", "FOCUS_ENERGY", "SCARY_FACE" }),
})
more(573, "SOLROCK", { "ROCK_THROW", "CONFUSION", "SHADOW_BALL", "REFLECT" })

-- Sapphire's, all of TEAM AQUA, by the same places
-- The getaway.
team(16, {
  mon("POOCHYENA", { "POISON_FANG", "THIEF", "SAND_ATTACK", "HOWL" }),
  mon("ZIGZAGOON", { "PURSUIT", "THIEF", "TACKLE", "CHARM" }),
})
more(16, "WINGULL", { "WATER_GUN", "GUST", "SUPERSONIC", "TWISTER" })
-- The pier.
team(20, {
  mon("WINGULL", { "WATER_PULSE", "WING_ATTACK", "SUPERSONIC", "MIST" }),
  mon("CARVANHA", { "WATER_PULSE", "THIEF", "TAUNT", "FOCUS_ENERGY" }),
})
more(20, "MARILL", { "WATER_PULSE", "ROLLOUT", "DEFENSE_CURL", "CHARM" })
-- Those of always.
team(21, {
  mon("POOCHYENA", { "BITE", "POISON_FANG", "SAND_ATTACK", "HOWL" }),
  mon("ZUBAT", { "AERIAL_ACE", "ASTONISH", "FAINT_ATTACK", "SUPERSONIC" }),
})
more(21, "CORPHISH", { "WATER_PULSE", "ROCK_TOMB", "AERIAL_ACE", "HARDEN" })

-- MT. CHIMNEY (3 badges)
-- A swim.
team(14, {
  mon("MARILL", { "WATER_PULSE", "ROLLOUT", "DEFENSE_CURL", "CHARM" }),
  mon("LOMBRE", { "WATER_PULSE", "RAZOR_LEAF", "FAKE_OUT", "RAIN_DANCE" }),
  mon("CORPHISH", { "BUBBLEBEAM", "ANCIENTPOWER", "AERIAL_ACE", "HARDEN" }),
})
more(14, "TENTACOOL", { "WATER_PULSE", "ACID", "SUPERSONIC", "CONFUSE_RAY" })

-- The WEATHER INSTITUTE (5 badges)
-- Rain.
team(17, {
  mon("PELIPPER", { "WATER_PULSE", "AERIAL_ACE", "SHOCK_WAVE", "RAIN_DANCE" }),
  mon("LOMBRE", { "WATERFALL", "GIGA_DRAIN", "FAKE_OUT", "RAIN_DANCE" }),
  mon("LANTURN", { "SPARK", "WATER_PULSE", "THUNDER_WAVE", "RAIN_DANCE" }),
})
more(17, "CASTFORM", { "RAIN_DANCE", "WATER_GUN", "SHOCK_WAVE", "POWDER_SNOW" })
-- Those of always.
team(26, {
  mon("MIGHTYENA", { "BITE", "STRENGTH", "DIG", "HOWL" }),
  mon("CARVANHA", { "WATERFALL", "BITE", "SCARY_FACE", "FOCUS_ENERGY" }),
  mon("GOLBAT", { "AERIAL_ACE", "SHADOW_BALL", "SUPERSONIC", "GIGA_DRAIN" }),
})
more(26, "CORPHISH", { "WATERFALL", "KNOCK_OFF", "STRENGTH", "TAUNT" })
-- Hail.
team(18, {
  mon("CASTFORM", { "HAIL", "POWDER_SNOW", "SHADOW_BALL", "SHOCK_WAVE" }),
  mon("SNORUNT", { "ICY_WIND", "SHADOW_BALL", "HEADBUTT", "HAIL" }),
  mon("SPHEAL", { "AURORA_BEAM", "WATERFALL", "ROCK_SLIDE", "YAWN" }),
})
more(18, "SWABLU", { "AERIAL_ACE", "STEEL_WING", "ASTONISH", "HAZE" })
-- Rare finds.
team(19, {
  mon("KECLEON", { "PSYBEAM", "SHADOW_BALL", "THIEF", "FURY_SWIPES" }),
  mon("CORSOLA", { "ROCK_SLIDE", "BUBBLEBEAM", "CONFUSE_RAY", "REFLECT" }),
  mon("RELICANTH", { "ROCK_SLIDE", "WATERFALL", "YAWN", "AMNESIA" }),
})
more(19, "STARYU", { "WATERFALL", "SWIFT", "RAPID_SPIN", "LIGHT_SCREEN" })

-- The summit of MT. PYRE (6 badges)
-- MT. PYRE's ghosts.
team(23, {
  mon("SHUPPET", { "SHADOW_BALL", "NIGHT_SHADE", "DISABLE", "SPITE" }),
  mon("SABLEYE", { "SHADOW_BALL", "FAINT_ATTACK", "FAKE_OUT", "NIGHT_SHADE" }),
  mon("DUSKULL", { "SHADOW_BALL", "NIGHT_SHADE", "CONFUSE_RAY", "DISABLE" }),
})
more(23, "WAILMER", { "WATERFALL", "STRENGTH", "ROLLOUT", "ROCK_TOMB" })
-- The toughies.
team(24, {
  mon("WHISCASH", { "MAGNITUDE", "WATERFALL", "TICKLE", "AMNESIA" }),
  mon("CRAWDAUNT", { "WATERFALL", "BRICK_BREAK", "STRENGTH", "KNOCK_OFF" }),
  mon("MACHOKE", { "BRICK_BREAK", "STRENGTH", "ROCK_TOMB", "FOCUS_ENERGY" }),
})
more(24, "HARIYAMA", { "VITAL_THROW", "FAKE_OUT", "KNOCK_OFF", "ROCK_TOMB" })
-- The teeth.
team(25, {
  mon("MIGHTYENA", { "BITE", "STRENGTH", "DIG", "HOWL" }),
  mon("CRAWDAUNT", { "WATERFALL", "BRICK_BREAK", "STRENGTH", "KNOCK_OFF" }),
  mon("SHARPEDO", { "WATERFALL", "BITE", "STRENGTH", "SCREECH" }),
})
more(25, "GOLBAT", { "AERIAL_ACE", "SHADOW_BALL", "SUPERSONIC", "GIGA_DRAIN" })

-- The HIDEOUT (6 badges)
-- Watchdogs.
team(2, {
  mon("LINOONE", { "HEADBUTT", "DIG", "SHADOW_BALL", "SAND_ATTACK" }),
  mon("MANECTRIC", { "SPARK", "CRUNCH", "QUICK_ATTACK", "THUNDER_WAVE" }),
  mon("MIGHTYENA", { "BITE", "STRENGTH", "SCARY_FACE", "HOWL" }),
})
more(2, "SHARPEDO", { "WATERFALL", "BITE", "STRENGTH", "SCREECH" })
-- A crowd.
team(3, {
  mon("GOLBAT", { "AERIAL_ACE", "SHADOW_BALL", "SUPERSONIC", "GIGA_DRAIN" }),
  mon("MIGHTYENA", { "BITE", "DIG", "ROAR", "HOWL" }),
  mon("TENTACRUEL", { "BUBBLEBEAM", "ACID", "SUPERSONIC", "CONFUSE_RAY" }),
  mon("SHARPEDO", { "WATERFALL", "BITE", "SCREECH", "FOCUS_ENERGY" }),
})
-- The snacks.
team(4, {
  mon("TROPIUS", { "RAZOR_LEAF", "AERIAL_ACE", "STRENGTH", "LEECH_SEED" }),
  mon("SWALOT", { "SLUDGE", "BODY_SLAM", "YAWN", "SHADOW_BALL" }),
  mon("WAILMER", { "WATERFALL", "STRENGTH", "ROLLOUT", "ROCK_TOMB" }),
})
more(4, "PELIPPER", { "WATER_PULSE", "AERIAL_ACE", "SHOCK_WAVE", "RAIN_DANCE" })
-- The sleepy.
team(27, {
  mon("SWALOT", { "SLUDGE", "BODY_SLAM", "YAWN", "AMNESIA" }),
  mon("GLOOM", { "GIGA_DRAIN", "ACID", "SLEEP_POWDER", "STUN_SPORE" }),
  mon("WIGGLYTUFF", { "STRENGTH", "SING", "SHADOW_BALL", "DISABLE" }),
})
more(27, "WAILMER", { "WATERFALL", "STRENGTH", "ROLLOUT", "ROCK_TOMB" })
-- Tire you out, then the boom.
team(28, {
  mon("GOLBAT", { "AERIAL_ACE", "TOXIC", "SUPERSONIC", "SCREECH" }),
  mon("LANTURN", { "SPARK", "WATERFALL", "CONFUSE_RAY", "TOXIC" }),
  mon("ELECTRODE", { "SPARK", "ROLLOUT", "LIGHT_SCREEN", "SELFDESTRUCT" }),
})
more(28, "SEADRA", { "WATER_PULSE", "SMOKESCREEN", "DRAGONBREATH", "DISABLE" })
-- The dazed and the impatient.
team(5, {
  mon("SPINDA", { "DIZZY_PUNCH", "PSYBEAM", "HYPNOSIS", "SHADOW_BALL" }),
  mon("GOLDUCK", { "WATERFALL", "CONFUSION", "DISABLE", "BRICK_BREAK" }),
  mon("VIGOROTH", { "SLASH", "BRICK_BREAK", "SHADOW_BALL", "ENCORE" }),
})
more(5, "GOLBAT", { "AERIAL_ACE", "GIGA_DRAIN", "SUPERSONIC", "WHIRLWIND" })

-- The SEAFLOOR CAVERN (7 badges)
-- Hail.
team(6, {
  mon("STARMIE", { "HAIL", "BUBBLEBEAM", "SWIFT", "RECOVER" }),
  mon("TENTACRUEL", { "BUBBLEBEAM", "GIGA_DRAIN", "CONFUSE_RAY", "ACID" }),
  mon("SEALEO", { "AURORA_BEAM", "WATERFALL", "HAIL", "ENCORE" }),
})
more(6, "WAILMER", { "WATERFALL", "STRENGTH", "ROLLOUT", "ROCK_TOMB" })
-- Too big for the submarine.
team(7, {
  mon("SEAKING", { "WATERFALL", "HORN_ATTACK", "SUPERSONIC", "FLAIL" }),
  mon("AZUMARILL", { "WATERFALL", "STRENGTH", "BRICK_BREAK", "ENCORE" }),
  mon("WAILMER", { "WATERFALL", "STRENGTH", "ROLLOUT", "ROCK_TOMB" }),
})
more(7, "WHISCASH", { "MAGNITUDE", "WATERFALL", "TICKLE", "AMNESIA" })
-- The deep.
team(8, {
  mon("HUNTAIL", { "WATERFALL", "BITE", "SCREECH", "ROCK_TOMB" }),
  mon("GOREBYSS", { "WATERFALL", "CONFUSION", "SHADOW_BALL", "AMNESIA" }),
  mon("LANTURN", { "SPARK", "WATERFALL", "THUNDER_WAVE", "SUPERSONIC" }),
})
more(8, "RELICANTH", { "ROCK_SLIDE", "WATERFALL", "YAWN", "AMNESIA" })

return grunts
