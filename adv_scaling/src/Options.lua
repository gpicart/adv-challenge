-- LEVEL SCALING, WILD SCALING, SCALE FROM and REMATCH: the rows
-- src/shared/Settings.lua and src/shared/OptionsPage.lua read.
return {
  { key = "levelScaling", label = "LEVEL SCALING", place = 4,
    values = { { "off", "OFF" }, { "bosses", "BOSSES" }, { "all", "ALL" } } },
  { key = "wildScaling", label = "WILD SCALING", place = 5,
    values = { { "off", "OFF" }, { "on", "ON" } } },
  { key = "scaleFrom", label = "SCALE FROM", place = 6,
    values = { { "party", "PARTY" }, { "boxes", "PARTY+BOX" } } },
  { key = "rematch", label = "REMATCH", place = 10,
    values = { { "off", "OFF" }, { "trainers", "TRAINERS" }, { "all", "ALL" } } },
}
