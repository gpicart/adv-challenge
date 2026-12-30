-- Johto's GRUNTS of TEAM ROCKET on HARD and ULTRA (docs/dev/grunts-plan.md),
-- with A Tale Across the Sea.  They all have the same name, so the rows go by
-- the id that each battle has in that mod (its `drawnRegions()`), and each
-- takes the level of its slot.
--
-- Rows are written with src/shared/Rows.lua: `team` is what one brings on
-- HARD, `more` what ULTRA adds.  Two who battle together bring three each on
-- both.  The comment says the theme, if there is one.  The moves are in the
-- game's own learnsets and in Advance Moves' alike, and no stronger than the
-- badges allow (src/Sets.lua's caps), but for what a level gives.
local grunts = require((...):gsub("teams%.grunts_johto$", "shared.Rows")).new()
local mon = grunts.mon
local function team(id, rows) grunts.team({ id }, rows) end
local function more(id, ...) grunts.addTo({ id }, { mon(...) }) end

-- SLOWPOKE WELL (1 badge)
-- The street's.
team("rocket1", {
  mon("RATTATA", { "HYPER_FANG", "QUICK_ATTACK", "BITE", "TAIL_WHIP" }),
  mon("MANKEY", { "LOW_KICK", "SCRATCH", "AERIAL_ACE", "LEER" }),
})
more("rocket1", "MEOWTH", { "SCRATCH", "SHOCK_WAVE", "HYPNOSIS", "GROWL" })
-- The well's.
team("rocket2", {
  mon("VENONAT", { "TACKLE", "DISABLE", "SUPERSONIC", "SCREECH" }),
  mon("GEODUDE", { "ROCK_TOMB", "TACKLE", "DEFENSE_CURL", "ROLLOUT" }),
  mon("ZUBAT", { "AERIAL_ACE", "ASTONISH", "SUPERSONIC", "FAINT_ATTACK" }),
})
more("rocket2", "SANDSHREW", { "SCRATCH", "SAND_ATTACK", "DEFENSE_CURL", "RAPID_SPIN" })
-- The last one before PROTON.
team("rocket3", {
  mon("CUBONE", { "BONE_CLUB", "HEADBUTT", "ROCK_TOMB", "GROWL" }),
  mon("EKANS", { "BITE", "POISON_STING", "WRAP", "LEER" }),
})
more("rocket3", "KOFFING", { "SMOG", "TACKLE", "POISON_GAS", "SCREECH" })

-- TEAM ROCKET's hideout in MAHOGANY TOWN (6 badges)
-- The pack.
team("guard1", {
  mon("RATICATE", { "HYPER_FANG", "QUICK_ATTACK", "SHADOW_BALL", "THUNDER_WAVE" }),
  mon("MIGHTYENA", { "HOWL", "SHADOW_BALL", "BITE", "DIG" }),
  mon("HOUNDOOM", { "BITE", "EMBER", "WILL_O_WISP", "ROAR" }),
})
more("guard1", "SNEASEL", { "CRUSH_CLAW", "BRICK_BREAK", "FAINT_ATTACK", "FAKE_OUT" })
-- The ring.
team("guard2", {
  mon("HITMONTOP", { "BRICK_BREAK", "ROCK_SLIDE", "DIG", "QUICK_ATTACK" }),
  mon("MACHOKE", { "BRICK_BREAK", "ROCK_SLIDE", "STRENGTH", "BULK_UP" }),
  mon("PRIMEAPE", { "BRICK_BREAK", "AERIAL_ACE", "DIG", "ROCK_SLIDE" }),
})
more("guard2", "GOLBAT", { "WING_ATTACK", "SHADOW_BALL", "STEEL_WING", "SUPERSONIC" })
-- Traps.
team("trapper", {
  mon("QWILFISH", { "SPIKES", "WATERFALL", "THUNDER_WAVE", "SHADOW_BALL" }),
  mon("ARIADOS", { "SIGNAL_BEAM", "DIG", "NIGHT_SHADE", "SCARY_FACE" }),
  mon("PINECO", { "DIG", "ROCK_SLIDE", "REFLECT", "SELFDESTRUCT" }),
})
more("trapper", "VENONAT", { "CONFUSION", "GIGA_DRAIN", "SUPERSONIC", "POISONPOWDER" })
-- Sleep and dreams.
team("sentry", {
  mon("HYPNO", { "HYPNOSIS", "CONFUSION", "HEADBUTT", "DISABLE" }),
  mon("NOCTOWL", { "AERIAL_ACE", "FAINT_ATTACK", "SUPERSONIC", "REFLECT" }),
  mon("HAUNTER", { "HYPNOSIS", "SHADOW_PUNCH", "CONFUSE_RAY", "NIGHT_SHADE" }),
})
more("sentry", "GOLBAT", { "WING_ATTACK", "FAINT_ATTACK", "SUPERSONIC", "TAUNT" })
-- The night's.
team("recruit", {
  mon("MURKROW", { "DRILL_PECK", "SHADOW_BALL", "CONFUSE_RAY", "THUNDER_WAVE" }),
  mon("MISDREAVUS", { "SHADOW_BALL", "SHOCK_WAVE", "CONFUSE_RAY", "DESTINY_BOND" }),
  mon("PERSIAN", { "BITE", "AERIAL_ACE", "SHOCK_WAVE", "HYPNOSIS" }),
})
more("recruit", "GOLBAT", { "WING_ATTACK", "FAINT_ATTACK", "GIGA_DRAIN", "SUPERSONIC" })
-- Bombers.
team("patrol", {
  mon("GRIMER", { "SLUDGE", "SHADOW_PUNCH", "SHOCK_WAVE", "DISABLE" }),
  mon("ELECTRODE", { "SPARK", "THUNDER_WAVE", "SCREECH", "SELFDESTRUCT" }),
  mon("KOFFING", { "SLUDGE", "WILL_O_WISP", "SHOCK_WAVE", "SELFDESTRUCT" }),
})
more("patrol", "GRAVELER", { "ROCK_TOMB", "MAGNITUDE", "DEFENSE_CURL", "SELFDESTRUCT" })
-- With MITCH, among the machines.
team("keeper1", {
  mon("MAGNETON", { "SPARK", "THUNDER_WAVE", "SUPERSONIC", "REFLECT" }),
  mon("RATICATE", { "HYPER_FANG", "SHADOW_BALL", "QUICK_ATTACK", "SCREECH" }),
  mon("KOFFING", { "SLUDGE", "SHADOW_BALL", "SHOCK_WAVE", "WILL_O_WISP" }),
})
-- Poison, the last one of the hideout.
team("keeper2", {
  mon("ARBOK", { "BITE", "POISON_FANG", "SCREECH", "GLARE" }),
  mon("TENTACRUEL", { "BUBBLEBEAM", "ACID", "GIGA_DRAIN", "SUPERSONIC" }),
  mon("GLOOM", { "SLEEP_POWDER", "GIGA_DRAIN", "ACID", "STUN_SPORE" }),
})
more("keeper2", "HAUNTER", { "SHADOW_PUNCH", "HYPNOSIS", "CONFUSE_RAY", "GIGA_DRAIN" })

-- GOLDENROD CITY's RADIO TOWER (7 badges)
-- Bones and horns.
team("radio1", {
  mon("SANDSLASH", { "DIG", "ROCK_SLIDE", "CRUSH_CLAW", "SAND_ATTACK" }),
  mon("NIDOKING", { "DIG", "ICE_PUNCH", "THUNDERPUNCH", "HORN_ATTACK" }),
  mon("MAROWAK", { "BONE_CLUB", "ROCK_SLIDE", "AERIAL_ACE", "SWORDS_DANCE" }),
})
more("radio1", "GOLBAT", { "WING_ATTACK", "SHADOW_BALL", "STEEL_WING", "SUPERSONIC" })
-- Poison, with the next one.
team("radio2", {
  mon("TENTACRUEL", { "WATERFALL", "ICY_WIND", "GIGA_DRAIN", "CONFUSE_RAY" }),
  mon("WEEZING", { "SLUDGE", "SHADOW_BALL", "SHOCK_WAVE", "WILL_O_WISP" }),
  mon("MUK", { "SLUDGE", "BRICK_BREAK", "ROCK_TOMB", "SCREECH" }),
})
-- Wings.
team("radio4", {
  mon("NOCTOWL", { "AERIAL_ACE", "CONFUSION", "FAINT_ATTACK", "REFLECT" }),
  mon("XATU", { "DRILL_PECK", "NIGHT_SHADE", "GIGA_DRAIN", "THUNDER_WAVE" }),
  mon("GOLBAT", { "WING_ATTACK", "SHADOW_BALL", "BITE", "SUPERSONIC" }),
})
-- The choir.
team("radio3", {
  mon("LOUDRED", { "STOMP", "SHADOW_BALL", "HOWL", "ROAR" }),
  mon("WIGGLYTUFF", { "SING", "BODY_SLAM", "SHADOW_BALL", "THUNDER_WAVE" }),
  mon("MURKROW", { "PERISH_SONG", "DRILL_PECK", "FAINT_ATTACK", "CONFUSE_RAY" }),
})
more("radio3", "POLITOED", { "HYPNOSIS", "WATERFALL", "BODY_SLAM", "ICE_PUNCH" })
-- Snakes.
team("radio5", {
  mon("ONIX", { "ROCK_SLIDE", "DIG", "SCREECH", "ROAR" }),
  mon("DRAGONAIR", { "SLAM", "WATERFALL", "DRAGONBREATH", "THUNDER_WAVE" }),
  mon("ARBOK", { "BITE", "DIG", "ROCK_SLIDE", "GLARE" }),
})
more("radio5", "GYARADOS", { "WATERFALL", "BITE", "ICY_WIND", "THUNDER_WAVE" })
-- Nobody goes past them.
team("radio6", {
  mon("UMBREON", { "BITE", "PURSUIT", "CONFUSE_RAY", "CHARM" }),
  mon("GRANBULL", { "STRENGTH", "SHADOW_BALL", "BITE", "SCARY_FACE" }),
  mon("FORRETRESS", { "DIG", "ROCK_SLIDE", "REFLECT", "SELFDESTRUCT" }),
})
more("radio6", "DONPHAN", { "HORN_ATTACK", "ROCK_SLIDE", "DEFENSE_CURL", "ROLLOUT" })
-- Those who laugh, with MARC.
team("radio7", {
  mon("MR_MIME", { "PSYBEAM", "SHOCK_WAVE", "ENCORE", "REFLECT" }),
  mon("HAUNTER", { "SHADOW_PUNCH", "HYPNOSIS", "CONFUSE_RAY", "DESTINY_BOND" }),
  mon("WEEZING", { "SLUDGE", "SHADOW_BALL", "PSYBEAM", "WILL_O_WISP" }),
})
-- Fire and smoke.
team("radio8", {
  mon("ARCANINE", { "FLAME_WHEEL", "CRUNCH", "AERIAL_ACE", "HOWL" }),
  mon("WEEZING", { "SLUDGE", "SHADOW_BALL", "SHOCK_WAVE", "SMOKESCREEN" }),
  mon("HOUNDOOM", { "BITE", "EMBER", "SHADOW_BALL", "WILL_O_WISP" }),
})
more("radio8", "RATICATE", { "FLAME_WHEEL", "HYPER_FANG", "QUICK_ATTACK", "SCARY_FACE" })
-- A wall, with RICH.
team("radio9", {
  mon("HYPNO", { "REFLECT", "LIGHT_SCREEN", "CONFUSION", "HYPNOSIS" }),
  mon("GOLBAT", { "WING_ATTACK", "SHADOW_BALL", "BITE", "SUPERSONIC" }),
  mon("PERSIAN", { "BITE", "SHADOW_BALL", "AERIAL_ACE", "SHOCK_WAVE" }),
})
-- The pretty ones.
team("radio10", {
  mon("NINETALES", { "FLAMETHROWER", "FAINT_ATTACK", "CONFUSE_RAY", "WILL_O_WISP" }),
  mon("JYNX", { "ICE_PUNCH", "CONFUSION", "SWEET_KISS", "SHADOW_BALL" }),
  mon("VILEPLUME", { "SLEEP_POWDER", "GIGA_DRAIN", "ACID", "MOONLIGHT" }),
})
more("radio10", "ARBOK", { "BITE", "DIG", "ROCK_SLIDE", "GLARE" })

-- The UNDERGROUND's SWITCH ROOM (7 badges)
-- Lights out, with the next one.
team("switch1", {
  mon("LANTURN", { "WATERFALL", "SPARK", "CONFUSE_RAY", "THUNDER_WAVE" }),
  mon("AMPHAROS", { "THUNDERPUNCH", "FIRE_PUNCH", "LIGHT_SCREEN", "THUNDER_WAVE" }),
  mon("MAGNETON", { "SPARK", "SUPERSONIC", "REFLECT", "THUNDER_WAVE" }),
})
-- The ring.
team("switch2", {
  mon("PRIMEAPE", { "BRICK_BREAK", "AERIAL_ACE", "DIG", "ROCK_SLIDE" }),
  mon("MACHOKE", { "BRICK_BREAK", "ROCK_SLIDE", "STRENGTH", "BULK_UP" }),
  mon("RATICATE", { "HYPER_FANG", "SHADOW_BALL", "QUICK_ATTACK", "SCARY_FACE" }),
})
-- What lives down there.
team("switch3", {
  mon("ARIADOS", { "SIGNAL_BEAM", "PSYBEAM", "DIG", "SCARY_FACE" }),
  mon("MUK", { "SLUDGE", "SHADOW_PUNCH", "BRICK_BREAK", "MINIMIZE" }),
  mon("HAUNTER", { "SHADOW_PUNCH", "HYPNOSIS", "CONFUSE_RAY", "GIGA_DRAIN" }),
})
more("switch3", "GOLBAT", { "WING_ATTACK", "BITE", "GIGA_DRAIN", "SUPERSONIC" })
-- The garden and its pond.
team("switch4", {
  mon("POLITOED", { "WATERFALL", "BODY_SLAM", "ICE_PUNCH", "HYPNOSIS" }),
  mon("VICTREEBEL", { "SLEEP_POWDER", "MAGICAL_LEAF", "ACID", "GROWTH" }),
  mon("VILEPLUME", { "STUN_SPORE", "GIGA_DRAIN", "ACID", "MOONLIGHT" }),
})
more("switch4", "EXEGGUTOR", { "CONFUSION", "GIGA_DRAIN", "ANCIENTPOWER", "HYPNOSIS" })

-- The WAREHOUSE (7 badges)
-- The strong.
team("store1", {
  mon("PINSIR", { "BRICK_BREAK", "ROCK_SLIDE", "STRENGTH", "SWORDS_DANCE" }),
  mon("MACHOKE", { "BRICK_BREAK", "ROCK_SLIDE", "DIG", "BULK_UP" }),
  mon("URSARING", { "STRENGTH", "BRICK_BREAK", "AERIAL_ACE", "FAKE_TEARS" }),
})
more("store1", "GRANBULL", { "STRENGTH", "SHADOW_BALL", "ROCK_SLIDE", "SCARY_FACE" })
-- Those of GIOVANNI.
team("store2", {
  mon("PERSIAN", { "PAY_DAY", "BITE", "SHOCK_WAVE", "HYPNOSIS" }),
  mon("DUGTRIO", { "DIG", "ROCK_SLIDE", "SLASH", "AERIAL_ACE" }),
  mon("NIDOQUEEN", { "DIG", "BITE", "ICE_PUNCH", "FIRE_PUNCH" }),
})
more("store2", "NIDOKING", { "DIG", "ROCK_SLIDE", "THUNDERPUNCH", "HORN_ATTACK" })
-- The bombers of the hideout, grown.
team("store3", {
  mon("WEEZING", { "SLUDGE", "WILL_O_WISP", "SHADOW_BALL", "SELFDESTRUCT" }),
  mon("MUK", { "SLUDGE", "SHADOW_PUNCH", "SHOCK_WAVE", "DISABLE" }),
  mon("ELECTRODE", { "SPARK", "THUNDER_WAVE", "SCREECH", "SELFDESTRUCT" }),
})
more("store3", "FORRETRESS", { "DIG", "ROCK_SLIDE", "REFLECT", "SELFDESTRUCT" })

return grunts
