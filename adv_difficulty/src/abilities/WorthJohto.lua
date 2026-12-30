-- What src/abilities/Worth.lua says otherwise for Johto's bosses, with A Tale
-- Across the Sea: a species here goes by this and not by that list, in the same
-- form, and `false` is none.  Measured with their teams
-- (docs/dev/boss-abilities-plan.md).
return {
  CLOYSTER = { "SKILL_LINK", item = "LIFE_ORB",
    moves = "SHELL_SMASH/PROTECT ICICLE_SPEAR LIQUIDATION/WATERFALL/SURF ICE_SHARD/DOUBLE_EDGE" },
  ESPEON = "MAGIC_BOUNCE",
  -- With its Swords Dance, which wins more than the Choice Band.
  HERACROSS = "MOXIE",
  -- PETREL's loses more without Poison Point than Sheer Force gives it.
  NIDOKING = false,
  PERSIAN = { "TECHNICIAN", item = "LIFE_ORB", moves = "FAKE_OUT SWIFT ICY_WIND NASTY_PLOT" },
  RATICATE = { "HUSTLE", item = "CHOICE_BAND", moves = "HYPER_FANG SUCKER_PUNCH CRUNCH/BITE QUICK_ATTACK" },
}
