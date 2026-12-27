-- Boss teams for Johto on HARD and ULTRA (docs/dev/challenge-plan.md,
-- "Difficulty"): its 8 leaders, with A Tale Across the Sea, whose Johto comes
-- from no game.  gpicart approved every team as a table (2026-12-27).
--
-- Rows are written with src/shared/Rows.lua: team(names, rows) replaces the
-- leader's team, extras(names, rows) adds to it.  Their numbers are that mod's,
-- so the rows go by the trainer's name.  The comment over a leader says how many
-- of Johto's badges the player has at that fight: it sets how strong a taught
-- move may be.  The TM a leader gives and the moves that mod gives the Pokemon
-- are always fine.  Advance Moves' lists lack nine of the approved moves: those
-- rows have one that is legal with it and without it, and the approved one as
-- `better`.
local boss = require((...):gsub("teams%.johto$", "shared.Rows")).new()
local team, extras, mon, H = boss.team, boss.addTo, boss.mon, boss.HARD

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
  mon("KINGDRA", { "SURF", "DRAGONBREATH", "AURORA_BEAM", "RAIN_DANCE" }),
})
extras({ "CLAIR" }, {
  mon("GYARADOS", { "WATERFALL", "STRENGTH", "TWISTER", "THUNDER_WAVE" }, H),
  mon("AMPHAROS", { "THUNDERPUNCH", "FIRE_PUNCH", "BRICK_BREAK", "LIGHT_SCREEN" }, H),
})

return boss
