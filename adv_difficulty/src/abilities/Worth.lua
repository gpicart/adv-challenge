-- The ability of the later games that each species gains by, for the bosses
-- of HARD and ULTRA (src/BossAbilities.lua): one list for all of them and for
-- both values of TRAINER DEX.
--
--   DRAGONITE = "MULTISCALE",
--   HERACROSS = { "MOXIE", item = "CHOICE_BAND", moves = "MEGAHORN CLOSE_COMBAT/BRICK_BREAK ..." },
--
-- With `item` and `moves` it has these too when it has the ability: four
-- moves, each the first of its options that it may have at that fight.  An
-- option that only Advance Moves teaches has one of Gen 3 after it.  With
-- `only` they are for the bosses of that table of teams, and the ability for
-- all of them.
--
-- Only the ones that make the Pokemon better or cost it nothing: who loses by
-- it (Azumarill, without its Huge Power) or does the same (Gyarados, whose
-- Intimidate is worth Moxie) is not here.  Each was measured in the simulator
-- (docs/dev/boss-abilities-plan.md).
local NIDOS = { "SHEER_FORCE", item = "LIFE_ORB",
  moves = "EARTH_POWER/EARTHQUAKE/DIG SLUDGE_BOMB/POISON_JAB/SHOCK_WAVE ICE_BEAM/ROCK_SLIDE THUNDERBOLT/SHADOW_BALL" }

local COMBUSKENS = { "SPEED_BOOST", item = "LIFE_ORB",
  moves = "PROTECT BLAZE_KICK/FIRE_PUNCH/FLAME_CHARGE/EMBER BRICK_BREAK/DOUBLE_KICK ROCK_SLIDE/AERIAL_ACE" }
return {
  ALAKAZAM = "MAGIC_GUARD",
  BLAZIKEN = COMBUSKENS,
  BRELOOM = "TECHNICIAN",
  CHARIZARD = "SOLAR_POWER",
  CLOYSTER = { "SKILL_LINK", item = "LIFE_ORB",
    moves = "SHELL_SMASH/PROTECT ICICLE_SPEAR LIQUIDATION/SURF POISON_JAB/DOUBLE_EDGE" },
  COMBUSKEN = COMBUSKENS,
  CRADILY = "STORM_DRAIN",
  CRAWDAUNT = "ADAPTABILITY",
  CROBAT = "INFILTRATOR",
  DRAGONITE = "MULTISCALE",
  GOLBAT = "INFILTRATOR",
  HARIYAMA = { "SHEER_FORCE", item = "LIFE_ORB",
    moves = "DRAIN_PUNCH/CROSS_CHOP ICE_PUNCH/EARTHQUAKE POISON_JAB/FACADE ROCK_SLIDE/KNOCK_OFF" },
  HERACROSS = { "MOXIE", item = "CHOICE_BAND",
    moves = "MEGAHORN CLOSE_COMBAT/BRICK_BREAK STONE_EDGE/ROCK_SLIDE EARTHQUAKE" },
  HITMONCHAN = "IRON_FIST",
  KADABRA = "MAGIC_GUARD",
  KECLEON = "PROTEAN",
  KINGDRA = { "SNIPER", item = "SCOPE_LENS",
    moves = "SURF/SCALD DRAGON_PULSE/DRAGONBREATH ICE_BEAM FOCUS_ENERGY/HYDRO_PUMP" },
  MEOWTH = { "TECHNICIAN", item = "MUSCLE_BAND", moves = "FAKE_OUT/AERIAL_ACE PAY_DAY BITE WATER_PULSE" },
  MUK = "POISON_TOUCH",
  NIDOKING = NIDOS,
  NIDOQUEEN = NIDOS,
  -- As its row has them; on NATIONAL that one has Sunny Day, which Drought makes idle.
  NINETALES = { "DROUGHT", moves = "FLAMETHROWER NASTY_PLOT/QUICK_ATTACK WILL_O_WISP CONFUSE_RAY" },
  PELIPPER = "DRIZZLE",
  POLITOED = "DRIZZLE",
  SALAMENCE = { "MOXIE", item = "LIFE_ORB", moves = "DRAGON_DANCE DRAGON_CLAW EARTHQUAKE FLAMETHROWER" },
  -- Ruby's and Sapphire's win less with these moves than with their own.
  SHARPEDO = { "SPEED_BOOST", only = "emerald",
    moves = "EARTHQUAKE/POISON_JAB/SLASH WATERFALL/LIQUIDATION CRUNCH/NIGHT_SLASH/BITE ICE_FANG/ICE_BEAM" },
  SLOWBRO = "REGENERATOR",
  SLOWKING = "REGENERATOR",
  TANGELA = "REGENERATOR",
  TORKOAL = "DROUGHT",
  VENOMOTH = { "TINTED_LENS", item = "LIFE_ORB", moves = "BUG_BUZZ/SILVER_WIND PSYBEAM SLEEP_POWDER AIR_SLASH/TOXIC" },
  XATU = "MAGIC_BOUNCE",
}
