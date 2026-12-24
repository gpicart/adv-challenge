-- Boss teams for Ruby and Sapphire on HARD and ULTRA
-- (docs/dev/challenge-plan.md, "Difficulty"): the 8 leaders (Wallace 8th),
-- the Elite Four, Steven, May/Brendan, Wally, Maxie or Archie and their
-- admins (PR 9).
-- Each table is sent to gpicart as a table before it is coded.
--
-- Keyed by the game's trainer id.  `teams`: rows in slot order that replace
-- the ROM's team; `extras`: the Pokemon a team gets beyond its own (on ULTRA
-- up to six, on HARD the rows marked `hard = true`).  A row:
--   { species = "SWAMPERT", moves = { "SURF", "EARTHQUAKE" }, item = "LEFTOVERS",
--     ability = "TORRENT", nature = "RELAXED", evs = { hp = 252, def = 252, spd = 6 } }
-- Only `species` is needed (src/Teams.lua).  Every row must pass
-- src/Legal.lua (tests/drivers/boss_report.lua checks them on a real boot).
return {
  teams = {},
  extras = {},
}
