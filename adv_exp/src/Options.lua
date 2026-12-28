-- LEVEL CAP, EXP SHARE, EXP RATE and CATCH EXP: the rows
-- src/shared/Settings.lua and src/shared/OptionsPage.lua read.
return {
  { key = "levelCap", label = "LEVEL CAP", place = 7,
    values = { { "off", "OFF" }, { "on", "ON" } } },
  { key = "expShare", label = "EXP SHARE", place = 8,
    values = { { "game", "GAME" }, { "gen6", "GEN 6" }, { "reduced", "GEN 6 REDUCED" } } },
  { key = "expRate", label = "EXP RATE", place = 9,
    values = { { "100", "100%" }, { "75", "75%" }, { "50", "50%" }, { "25", "25%" } } },
  { key = "catchExp", label = "CATCH EXP", place = 10, default = "on",
    values = { { "off", "OFF" }, { "on", "ON" } } },
}
