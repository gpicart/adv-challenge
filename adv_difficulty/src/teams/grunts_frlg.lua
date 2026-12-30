-- Kanto's GRUNTS of TEAM ROCKET on HARD and ULTRA (docs/dev/grunts-plan.md), by
-- FireRed's and LeafGreen's trainer numbers; with A Tale Across the Sea, Kanto's
-- there too.  Each takes the level of its slot.
--
-- Rows are written with src/shared/Rows.lua: `team` is what one brings on
-- HARD, `more` what ULTRA adds.  Those of "the crowd" bring four on both, as they
-- are of a lower level, and those who battle together three.  The comment says
-- the theme.  The moves are in the learnsets of Emerald, FireRed and Advance
-- Moves alike, and no stronger than the badges allow (src/Sets.lua's caps), but
-- for what a level gives.
local grunts = require((...):gsub("teams%.grunts_frlg$", "shared.Rows")).new()
local mon = grunts.mon
local function team(id, rows) grunts.team({ id }, rows) end
local function more(id, ...) grunts.addTo({ id }, { mon(...) }) end

-- MT. MOON (1 badge)
-- Diggers.
team(351, {
  mon("SANDSHREW", { "ROCK_TOMB", "SCRATCH", "SAND_ATTACK", "DEFENSE_CURL" }),
  mon("GEODUDE", { "ROCK_TOMB", "TACKLE", "DEFENSE_CURL", "BLOCK" }),
})
more(351, "DIGLETT", { "MAGNITUDE", "SCRATCH", "SAND_ATTACK", "SCREECH" })
-- The street's.
team(352, {
  mon("RATTATA", { "QUICK_ATTACK", "BITE", "TACKLE", "SCREECH" }),
  mon("SPEAROW", { "PECK", "QUICK_ATTACK", "AERIAL_ACE", "SCARY_FACE" }),
  mon("MANKEY", { "SCRATCH", "ROCK_TOMB", "AERIAL_ACE", "TAUNT" }),
})
more(352, "EKANS", { "WRAP", "POISON_STING", "POISON_FANG", "PURSUIT" })
-- The cave's.
team(353, {
  mon("PARAS", { "SCRATCH", "BULLET_SEED", "STUN_SPORE", "SCREECH" }),
  mon("ZUBAT", { "ASTONISH", "QUICK_ATTACK", "SUPERSONIC", "GUST" }),
})
more(353, "CLEFAIRY", { "POUND", "SING", "SHOCK_WAVE", "ENCORE" })
-- Poison.
team(354, {
  mon("KOFFING", { "TACKLE", "SMOG", "POISON_GAS", "WILL_O_WISP" }),
  mon("EKANS", { "BITE", "POISON_STING", "WRAP", "PURSUIT" }),
})
more(354, "NIDORAN_M", { "PECK", "CONFUSION", "SUPERSONIC", "DISABLE" })

-- NUGGET BRIDGE and CERULEAN CITY (1 badge)
-- Bridge.
team(356, {
  mon("SPEAROW", { "PECK", "AERIAL_ACE", "QUICK_ATTACK", "SCARY_FACE" }),
  mon("EKANS", { "BITE", "POISON_FANG", "WRAP", "PURSUIT" }),
})
more(356, "MACHOP", { "KARATE_CHOP", "ROCK_TOMB", "LOW_KICK", "ENCORE" })
-- A thief.
team(355, {
  mon("DROWZEE", { "HYPNOSIS", "POUND", "DISABLE", "TAUNT" }),
  mon("DIGLETT", { "MAGNITUDE", "AERIAL_ACE", "SAND_ATTACK", "SCREECH" }),
})
more(355, "MEOWTH", { "AERIAL_ACE", "SHOCK_WAVE", "WATER_PULSE", "HYPNOSIS" })

-- CELADON CITY's GAME CORNER and the ROCKET HIDEOUT (4 badges).  The last two are
-- at GIOVANNI's door
-- The gambler.
team(357, {
  mon("VOLTORB", { "SHOCK_WAVE", "TACKLE", "THUNDER_WAVE", "SCREECH" }),
  mon("DROWZEE", { "CONFUSION", "HYPNOSIS", "METRONOME", "DISABLE" }),
  mon("MEOWTH", { "PAY_DAY", "BITE", "WATER_PULSE", "HYPNOSIS" }),
})
more(357, "RATICATE", { "HYPER_FANG", "QUICK_ATTACK", "SHOCK_WAVE", "SCARY_FACE" })
-- The ring.
team(358, {
  mon("MANKEY", { "KARATE_CHOP", "ROCK_TOMB", "AERIAL_ACE", "BULK_UP" }),
  mon("RATICATE", { "HYPER_FANG", "BITE", "QUICK_ATTACK", "THUNDER_WAVE" }),
  mon("MACHOP", { "KARATE_CHOP", "ROLLING_KICK", "ROCK_TOMB", "BULK_UP" }),
})
more(358, "PONYTA", { "FLAME_WHEEL", "EMBER", "DOUBLE_KICK", "HYPNOSIS" })
-- Bombers.
team(359, {
  mon("GEODUDE", { "ROCK_TOMB", "MAGNITUDE", "TACKLE", "DEFENSE_CURL" }),
  mon("KOFFING", { "SLUDGE", "SHOCK_WAVE", "WILL_O_WISP", "DESTINY_BOND" }),
  mon("VOLTORB", { "SPARK", "THUNDER_WAVE", "SCREECH", "TACKLE" }),
})
more(359, "MAGNEMITE", { "SHOCK_WAVE", "THUNDER_WAVE", "SUPERSONIC", "REFLECT" })
-- Watchdogs.
team(360, {
  mon("RATICATE", { "HYPER_FANG", "BITE", "SCREECH", "QUICK_ATTACK" }),
  mon("FEAROW", { "AERIAL_ACE", "FAINT_ATTACK", "QUICK_ATTACK", "SCARY_FACE" }),
  mon("GROWLITHE", { "EMBER", "BITE", "ROAR", "AERIAL_ACE" }),
})
more(360, "VULPIX", { "EMBER", "FAINT_ATTACK", "QUICK_ATTACK", "HYPNOSIS" })
-- A crowd.
team(361, {
  mon("ZUBAT", { "AERIAL_ACE", "FAINT_ATTACK", "SUPERSONIC", "TAUNT" }),
  mon("SANDSHREW", { "ROCK_TOMB", "METAL_CLAW", "SCRATCH", "SAND_ATTACK" }),
  mon("PIDGEOTTO", { "AERIAL_ACE", "FAINT_ATTACK", "QUICK_ATTACK", "SAND_ATTACK" }),
  mon("RATICATE", { "HYPER_FANG", "SHOCK_WAVE", "QUICK_ATTACK", "THUNDER_WAVE" }),
})
-- Poison.
team(362, {
  mon("GRIMER", { "SLUDGE", "SHADOW_PUNCH", "SHOCK_WAVE", "MINIMIZE" }),
  mon("GLOOM", { "GIGA_DRAIN", "SLEEP_POWDER", "STUN_SPORE", "RAZOR_LEAF" }),
  mon("KOFFING", { "SLUDGE", "SHOCK_WAVE", "WILL_O_WISP", "PAIN_SPLIT" }),
})
more(362, "TENTACOOL", { "WATER_PULSE", "ACID", "CONFUSE_RAY", "SUPERSONIC" })
-- Ghosts.
team(363, {
  mon("ZUBAT", { "AERIAL_ACE", "FAINT_ATTACK", "SUPERSONIC", "CURSE" }),
  mon("DROWZEE", { "HYPNOSIS", "POUND", "DISABLE", "THUNDER_WAVE" }),
  mon("CUBONE", { "BONE_CLUB", "HEADBUTT", "ROCK_TOMB", "SCREECH" }),
  mon("GASTLY", { "LICK", "CURSE", "HYPNOSIS", "WILL_O_WISP" }),
})
-- Horns.
team(364, {
  mon("NIDORINA", { "SCRATCH", "WATER_PULSE", "SHOCK_WAVE", "SUPERSONIC" }),
  mon("EKANS", { "BITE", "POISON_FANG", "GLARE", "WRAP" }),
  mon("NIDORINO", { "PECK", "CONFUSION", "SHOCK_WAVE", "DISABLE" }),
})
more(364, "RHYHORN", { "HORN_ATTACK", "ROCK_TOMB", "MAGNITUDE", "ROAR" })
-- Wings.
team(365, {
  mon("PIDGEOTTO", { "AIR_CUTTER", "FAINT_ATTACK", "QUICK_ATTACK", "SAND_ATTACK" }),
  mon("FARFETCHD", { "AERIAL_ACE", "QUICK_ATTACK", "SWORDS_DANCE", "SAND_ATTACK" }),
  mon("FEAROW", { "AERIAL_ACE", "FAINT_ATTACK", "QUICK_ATTACK", "SCARY_FACE" }),
})
more(365, "ZUBAT", { "WING_ATTACK", "FAINT_ATTACK", "SUPERSONIC", "TAUNT" })
-- Sparks.
team(368, {
  mon("MAGNEMITE", { "SHOCK_WAVE", "THUNDER_WAVE", "SUPERSONIC", "TACKLE" }),
  mon("PORYGON", { "PSYBEAM", "SHOCK_WAVE", "AERIAL_ACE", "THUNDER_WAVE" }),
  mon("VOLTORB", { "SPARK", "SCREECH", "THUNDER_WAVE", "TAUNT" }),
})
more(368, "PIKACHU", { "SHOCK_WAVE", "QUICK_ATTACK", "SWEET_KISS", "THUNDER_WAVE" })
-- Those of MT. MOON.
team(366, {
  mon("GOLBAT", { "WING_ATTACK", "FAINT_ATTACK", "SUPERSONIC", "SCREECH" }),
  mon("GEODUDE", { "ROCK_TOMB", "MAGNITUDE", "ROCK_THROW", "DEFENSE_CURL" }),
  mon("SANDSLASH", { "ROCK_TOMB", "METAL_CLAW", "AERIAL_ACE", "SAND_ATTACK" }),
})
more(366, "CLEFAIRY", { "SHOCK_WAVE", "WATER_PULSE", "SING", "ENCORE" })
-- The beauty of evil.
team(367, {
  mon("VULPIX", { "EMBER", "FAINT_ATTACK", "CONFUSE_RAY", "WILL_O_WISP" }),
  mon("GLOOM", { "GIGA_DRAIN", "ACID", "SLEEP_POWDER", "STUN_SPORE" }),
  mon("ARBOK", { "BITE", "POISON_FANG", "GLARE", "WRAP" }),
})
more(367, "DROWZEE", { "CONFUSION", "HYPNOSIS", "DISABLE", "REFLECT" })

-- POKeMON TOWER (4 badges)
-- The cave.
team(369, {
  mon("PARASECT", { "SPORE", "BULLET_SEED", "AERIAL_ACE", "LEECH_LIFE" }),
  mon("GRAVELER", { "ROCK_TOMB", "MAGNITUDE", "SELFDESTRUCT", "BLOCK" }),
  mon("GOLBAT", { "WING_ATTACK", "FAINT_ATTACK", "SUPERSONIC", "CURSE" }),
})
more(369, "HAUNTER", { "SHADOW_PUNCH", "NIGHT_SHADE", "HYPNOSIS", "CURSE" })
-- Hypnotists.
team(370, {
  mon("GLOOM", { "SLEEP_POWDER", "GIGA_DRAIN", "ACID", "CHARM" }),
  mon("KADABRA", { "PSYBEAM", "SHOCK_WAVE", "DISABLE", "REFLECT" }),
  mon("HYPNO", { "HYPNOSIS", "CONFUSION", "HEADBUTT", "DISABLE" }),
})
more(370, "KOFFING", { "SLUDGE", "SHOCK_WAVE", "WILL_O_WISP", "SMOKESCREEN" })
-- A crowd.
team(371, {
  mon("RATICATE", { "HYPER_FANG", "BITE", "QUICK_ATTACK", "SCARY_FACE" }),
  mon("KOFFING", { "SLUDGE", "SHOCK_WAVE", "WILL_O_WISP", "DESTINY_BOND" }),
  mon("ARBOK", { "BITE", "POISON_FANG", "GLARE", "PURSUIT" }),
  mon("GOLBAT", { "WING_ATTACK", "FAINT_ATTACK", "SUPERSONIC", "TAUNT" }),
})

-- SILPH CO. (5 badges)
-- Bones and horns.
team(373, {
  mon("NIDORINO", { "HORN_ATTACK", "DIG", "DOUBLE_KICK", "DISABLE" }),
  mon("SANDSLASH", { "CRUSH_CLAW", "ROCK_SLIDE", "AERIAL_ACE", "SAND_ATTACK" }),
  mon("MAROWAK", { "BONE_CLUB", "HEADBUTT", "AERIAL_ACE", "SCREECH" }),
})
more(373, "RHYHORN", { "HORN_ATTACK", "ROCK_TOMB", "SHOCK_WAVE", "SCARY_FACE" })
-- A crowd.
team(374, {
  mon("RATICATE", { "HYPER_FANG", "SHADOW_BALL", "QUICK_ATTACK", "SCARY_FACE" }),
  mon("PARASECT", { "GIGA_DRAIN", "AERIAL_ACE", "STUN_SPORE", "SCREECH" }),
  mon("GROWLITHE", { "EMBER", "CRUNCH", "STRENGTH", "ROAR" }),
  mon("GOLBAT", { "WING_ATTACK", "SHADOW_BALL", "SUPERSONIC", "GIGA_DRAIN" }),
})
-- The laboratory.
team(375, {
  mon("VOLTORB", { "SPARK", "THUNDER_WAVE", "LIGHT_SCREEN", "SCREECH" }),
  mon("PORYGON", { "PSYBEAM", "SHOCK_WAVE", "THUNDER_WAVE", "AERIAL_ACE" }),
  mon("HYPNO", { "CONFUSION", "HEADBUTT", "HYPNOSIS", "DISABLE" }),
})
more(375, "MAGNEMITE", { "SPARK", "SUPERSONIC", "REFLECT", "THUNDER_WAVE" })
-- The stampede.
team(376, {
  mon("PONYTA", { "FLAME_WHEEL", "STRENGTH", "DOUBLE_KICK", "HYPNOSIS" }),
  mon("DODUO", { "TRI_ATTACK", "AERIAL_ACE", "FAINT_ATTACK", "QUICK_ATTACK" }),
  mon("TAUROS", { "STRENGTH", "HORN_ATTACK", "ROCK_TOMB", "SCARY_FACE" }),
})
more(376, "RHYHORN", { "STOMP", "ROCK_TOMB", "SHOCK_WAVE", "SCARY_FACE" })
-- Watchdogs.
team(377, {
  mon("GROWLITHE", { "EMBER", "CRUNCH", "DIG", "ROAR" }),
  mon("FEAROW", { "AERIAL_ACE", "STEEL_WING", "FAINT_ATTACK", "SCARY_FACE" }),
  mon("PERSIAN", { "BITE", "AERIAL_ACE", "SHOCK_WAVE", "HYPNOSIS" }),
})
more(377, "ARBOK", { "BITE", "DIG", "ROCK_SLIDE", "GLARE" })
-- Poison.
team(378, {
  mon("WEEPINBELL", { "MAGICAL_LEAF", "ACID", "SLEEP_POWDER", "GROWTH" }),
  mon("NIDORINO", { "HORN_ATTACK", "DIG", "SHOCK_WAVE", "DOUBLE_KICK" }),
  mon("ARBOK", { "BITE", "DIG", "ROCK_SLIDE", "GLARE" }),
})
more(378, "DRAGONAIR", { "SLAM", "WATERFALL", "DRAGONBREATH", "THUNDER_WAVE" })
-- Smoke.
team(379, {
  mon("MAGMAR", { "FIRE_PUNCH", "THUNDERPUNCH", "SMOKESCREEN", "BRICK_BREAK" }),
  mon("HYPNO", { "CONFUSION", "SHADOW_BALL", "POISON_GAS", "HYPNOSIS" }),
  mon("KOFFING", { "SLUDGE", "SHADOW_BALL", "SMOKESCREEN", "WILL_O_WISP" }),
})
more(379, "GRIMER", { "SLUDGE", "SHADOW_PUNCH", "SCREECH", "MINIMIZE" })
-- The ROCKET BROTHER of fire.
team(380, {
  mon("PONYTA", { "FLAME_WHEEL", "STRENGTH", "DOUBLE_KICK", "HYPNOSIS" }),
  mon("GROWLITHE", { "EMBER", "CRUNCH", "DIG", "ROAR" }),
  mon("MAGMAR", { "FIRE_PUNCH", "BRICK_BREAK", "THUNDERPUNCH", "SMOKESCREEN" }),
})
more(380, "VULPIX", { "FLAMETHROWER", "FAINT_ATTACK", "CONFUSE_RAY", "WILL_O_WISP" })
-- The night.
team(381, {
  mon("RATICATE", { "HYPER_FANG", "SHADOW_BALL", "QUICK_ATTACK", "SCREECH" }),
  mon("HAUNTER", { "SHADOW_PUNCH", "HYPNOSIS", "CONFUSE_RAY", "NIGHT_SHADE" }),
  mon("GOLBAT", { "WING_ATTACK", "SHADOW_BALL", "STEEL_WING", "SUPERSONIC" }),
})
more(381, "HYPNO", { "CONFUSION", "HEADBUTT", "HYPNOSIS", "TAUNT" })
-- The ROCKET BROTHER of water.
team(383, {
  mon("KINGLER", { "WATER_PULSE", "STOMP", "DIG", "KNOCK_OFF" }),
  mon("POLIWHIRL", { "WATERFALL", "STRENGTH", "HYPNOSIS", "BUBBLEBEAM" }),
  mon("GYARADOS", { "WATERFALL", "BITE", "STRENGTH", "THUNDER_WAVE" }),
})
more(383, "TENTACOOL", { "WATERFALL", "AURORA_BEAM", "GIGA_DRAIN", "CONFUSE_RAY" })
-- Diggers.
team(384, {
  mon("NIDORINO", { "HORN_ATTACK", "SHOCK_WAVE", "DOUBLE_KICK", "DISABLE" }),
  mon("DUGTRIO", { "DIG", "FAINT_ATTACK", "AERIAL_ACE", "SAND_ATTACK" }),
  mon("SANDSLASH", { "CRUSH_CLAW", "ROCK_SLIDE", "BRICK_BREAK", "SAND_ATTACK" }),
})
more(384, "PARASECT", { "DIG", "GIGA_DRAIN", "AERIAL_ACE", "STUN_SPORE" })
-- A crowd.
team(385, {
  mon("RATICATE", { "HYPER_FANG", "SHADOW_BALL", "THUNDER_WAVE", "QUICK_ATTACK" }),
  mon("MAGNEMITE", { "SPARK", "THUNDER_WAVE", "SUPERSONIC", "REFLECT" }),
  mon("HYPNO", { "CONFUSION", "HEADBUTT", "DISABLE", "HYPNOSIS" }),
  mon("GOLBAT", { "WING_ATTACK", "FAINT_ATTACK", "SUPERSONIC", "TAUNT" }),
})
-- A crowd.
team(382, {
  mon("PARASECT", { "SPORE", "GIGA_DRAIN", "AERIAL_ACE", "LEECH_LIFE" }),
  mon("LICKITUNG", { "STOMP", "ROCK_SLIDE", "SHOCK_WAVE", "SUPERSONIC" }),
  mon("ARBOK", { "BITE", "POISON_FANG", "DIG", "GLARE" }),
  mon("GRAVELER", { "ROCK_SLIDE", "DIG", "BLOCK", "SELFDESTRUCT" }),
})
-- The ROCKET BROTHER of thunder.
team(386, {
  mon("MAGNEMITE", { "SPARK", "SUPERSONIC", "THUNDER_WAVE", "REFLECT" }),
  mon("RAICHU", { "THUNDERBOLT", "STRENGTH", "DIG", "QUICK_ATTACK" }),
  mon("ELECTABUZZ", { "THUNDERPUNCH", "ICE_PUNCH", "BRICK_BREAK", "LIGHT_SCREEN" }),
})
more(386, "VOLTORB", { "SPARK", "THUNDER_WAVE", "SCREECH", "LIGHT_SCREEN" })
-- The adorable.
team(387, {
  mon("CLEFABLE", { "STRENGTH", "SHOCK_WAVE", "SING", "SWEET_KISS" }),
  mon("PERSIAN", { "BITE", "AERIAL_ACE", "WATER_PULSE", "PAY_DAY" }),
  mon("WIGGLYTUFF", { "STRENGTH", "SHADOW_BALL", "SING", "CHARM" }),
})
more(387, "TANGELA", { "GIGA_DRAIN", "LEECH_SEED", "POISONPOWDER", "GROWTH" })
-- The ROCKET BROTHER of plants.
team(388, {
  mon("WEEPINBELL", { "MAGICAL_LEAF", "ACID", "STUN_SPORE", "GROWTH" }),
  mon("GLOOM", { "GIGA_DRAIN", "ACID", "SLEEP_POWDER", "SYNTHESIS" }),
  mon("EXEGGUTOR", { "STOMP", "GIGA_DRAIN", "CONFUSION", "LEECH_SEED" }),
})
more(388, "PARASECT", { "GIGA_DRAIN", "AERIAL_ACE", "DIG", "SPORE" })
-- The ring.
team(389, {
  mon("HITMONCHAN", { "SKY_UPPERCUT", "ICE_PUNCH", "ROCK_SLIDE", "MACH_PUNCH" }),
  mon("MACHOKE", { "BRICK_BREAK", "ROCK_SLIDE", "STRENGTH", "BULK_UP" }),
  mon("HITMONLEE", { "JUMP_KICK", "ROCK_SLIDE", "STRENGTH", "MACH_PUNCH" }),
})
more(389, "PRIMEAPE", { "BRICK_BREAK", "AERIAL_ACE", "ROCK_SLIDE", "BULK_UP" })
-- A crowd.
team(390, {
  mon("GRAVELER", { "ROCK_SLIDE", "DIG", "STRENGTH", "SELFDESTRUCT" }),
  mon("ARBOK", { "BITE", "DIG", "ROCK_SLIDE", "GLARE" }),
  mon("HAUNTER", { "SHADOW_PUNCH", "NIGHT_SHADE", "HYPNOSIS", "CURSE" }),
  mon("GOLBAT", { "WING_ATTACK", "SHADOW_BALL", "SUPERSONIC", "SCREECH" }),
})
-- GIOVANNI's.
team(391, {
  mon("DUGTRIO", { "DIG", "ROCK_SLIDE", "AERIAL_ACE", "SAND_ATTACK" }),
  mon("MAROWAK", { "BONE_CLUB", "ROCK_SLIDE", "HEADBUTT", "SWORDS_DANCE" }),
  mon("PERSIAN", { "BITE", "SHADOW_BALL", "AERIAL_ACE", "HYPNOSIS" }),
})
more(391, "RHYHORN", { "HORN_ATTACK", "ROCK_SLIDE", "DIG", "SCARY_FACE" })

-- The SEVII ISLANDS, after the League
-- All ears.
team(537, {
  mon("LOUDRED", { "STOMP", "SHADOW_BALL", "EARTHQUAKE", "HOWL" }),
  mon("WIGGLYTUFF", { "BODY_SLAM", "ICE_BEAM", "SING", "THUNDER_WAVE" }),
  mon("CROBAT", { "SLUDGE_BOMB", "AERIAL_ACE", "SHADOW_BALL", "SUPERSONIC" }),
})
more(537, "NOCTOWL", { "PSYCHIC", "AERIAL_ACE", "FAINT_ATTACK", "REFLECT" })
-- Treasure hunters.
team(538, {
  mon("SANDSLASH", { "DIG", "ROCK_SLIDE", "CRUSH_CLAW", "SAND_ATTACK" }),
  mon("SABLEYE", { "SHADOW_BALL", "PSYCHIC", "FAKE_OUT", "TAUNT" }),
  mon("DUGTRIO", { "EARTHQUAKE", "SLASH", "AERIAL_ACE", "SAND_ATTACK" }),
})
more(538, "GRAVELER", { "ROCK_SLIDE", "DIG", "STRENGTH", "EXPLOSION" })
-- Ice.
team(539, {
  mon("PILOSWINE", { "ICE_BEAM", "BODY_SLAM", "DIG", "REFLECT" }),
  mon("CROBAT", { "SLUDGE_BOMB", "AERIAL_ACE", "SHADOW_BALL", "MEAN_LOOK" }),
  mon("SNEASEL", { "CRUSH_CLAW", "SHADOW_BALL", "BRICK_BREAK", "FAKE_OUT" }),
})
more(539, "SEALEO", { "BODY_SLAM", "AURORA_BEAM", "WATER_PULSE", "ENCORE" })
-- Nothing rare.
team(540, {
  mon("RATICATE", { "BODY_SLAM", "SHADOW_BALL", "SUPER_FANG", "THUNDER_WAVE" }),
  mon("CROBAT", { "SLUDGE_BOMB", "AERIAL_ACE", "SHADOW_BALL", "SCREECH" }),
  mon("MIGHTYENA", { "CRUNCH", "BODY_SLAM", "SHADOW_BALL", "HOWL" }),
})
more(540, "LINOONE", { "BODY_SLAM", "SHADOW_BALL", "THUNDERBOLT", "BELLY_DRUM" })
-- Poison.
team(567, {
  mon("TENTACRUEL", { "SURF", "SLUDGE_BOMB", "ICE_BEAM", "CONFUSE_RAY" }),
  mon("SWALOT", { "SLUDGE_BOMB", "ICE_BEAM", "GIGA_DRAIN", "YAWN" }),
  mon("MUK", { "SLUDGE_BOMB", "BRICK_BREAK", "SHADOW_PUNCH", "MINIMIZE" }),
})
more(567, "SEVIPER", { "SLUDGE_BOMB", "EARTHQUAKE", "FLAMETHROWER", "GLARE" })
-- Bombers.
team(568, {
  mon("FORRETRESS", { "SPIKES", "EARTHQUAKE", "ROCK_SLIDE", "EXPLOSION" }),
  mon("ELECTRODE", { "THUNDERBOLT", "THUNDER_WAVE", "SCREECH", "EXPLOSION" }),
  mon("WEEZING", { "SLUDGE_BOMB", "FLAMETHROWER", "WILL_O_WISP", "EXPLOSION" }),
})
more(568, "GOLEM", { "EARTHQUAKE", "ROCK_SLIDE", "BRICK_BREAK", "EXPLOSION" })
-- The garden.
team(569, {
  mon("VICTREEBEL", { "MAGICAL_LEAF", "SLUDGE_BOMB", "SLEEP_POWDER", "GROWTH" }),
  mon("CACTURNE", { "NEEDLE_ARM", "FAINT_ATTACK", "LEECH_SEED", "SPIKES" }),
  mon("VILEPLUME", { "GIGA_DRAIN", "SLUDGE_BOMB", "STUN_SPORE", "MOONLIGHT" }),
})
more(569, "SHIFTRY", { "FAINT_ATTACK", "SHADOW_BALL", "BRICK_BREAK", "FAKE_OUT" })

-- The ROCKET WAREHOUSE's first room, both together
-- The ring.
team(541, {
  mon("PRIMEAPE", { "CROSS_CHOP", "ROCK_SLIDE", "AERIAL_ACE", "THUNDERBOLT" }),
  mon("HARIYAMA", { "CROSS_CHOP", "ROCK_SLIDE", "FAKE_OUT", "KNOCK_OFF" }),
  mon("MACHAMP", { "BRICK_BREAK", "ROCK_SLIDE", "STRENGTH", "BULK_UP" }),
})
-- Hypnotists.
team(542, {
  mon("XATU", { "PSYCHIC", "AERIAL_ACE", "CONFUSE_RAY", "THUNDER_WAVE" }),
  mon("NOCTOWL", { "PSYCHIC", "AERIAL_ACE", "SHADOW_BALL", "REFLECT" }),
  mon("HYPNO", { "PSYCHIC", "HYPNOSIS", "SHADOW_BALL", "LIGHT_SCREEN" }),
})

-- Its middle, and the two ADMINS at its end, who are GRUNTS for the game
-- The pack.
team(516, {
  mon("MIGHTYENA", { "CRUNCH", "BODY_SLAM", "SHADOW_BALL", "HOWL" }),
  mon("ARCANINE", { "FLAMETHROWER", "EXTREMESPEED", "CRUNCH", "ROAR" }),
  mon("HOUNDOOM", { "FLAMETHROWER", "SHADOW_BALL", "SLUDGE_BOMB", "WILL_O_WISP" }),
})
more(516, "NINETALES", { "FLAMETHROWER", "BODY_SLAM", "CONFUSE_RAY", "WILL_O_WISP" })
-- An ADMIN, with the other.
team(543, {
  mon("MUK", { "SLUDGE_BOMB", "BRICK_BREAK", "THUNDERBOLT", "ACID_ARMOR" }),
  mon("ARBOK", { "SLUDGE_BOMB", "EARTHQUAKE", "ROCK_SLIDE", "GLARE" }),
  mon("VILEPLUME", { "GIGA_DRAIN", "SLUDGE_BOMB", "SLEEP_POWDER", "MOONLIGHT" }),
})
-- The other.
team(544, {
  mon("CROBAT", { "SLUDGE_BOMB", "AERIAL_ACE", "SHADOW_BALL", "CONFUSE_RAY" }),
  mon("WEEZING", { "FLAMETHROWER", "THUNDERBOLT", "SLUDGE_BOMB", "WILL_O_WISP" }),
  mon("HOUNDOOM", { "FLAMETHROWER", "BITE", "SLUDGE_BOMB", "WILL_O_WISP" }),
})

return grunts
