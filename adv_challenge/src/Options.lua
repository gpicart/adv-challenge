-- What is left in this mod of the CHALLENGE page's options: the rows
-- src/shared/Settings.lua and src/shared/OptionsPage.lua read.
return {
  { key = "trainerAi", label = "TRAINER AI", place = 1, default = "improved",
    values = { { "game", "GAME" }, { "improved", "IMPROVED" }, { "sharp", "SHARP" } } },
  { key = "difficulty", label = "DIFFICULTY", place = 2,
    values = { { "normal", "NORMAL" }, { "hard", "HARD" }, { "ultra", "ULTRA" } } },
  { key = "trainerDex", label = "TRAINER DEX", place = 3,
    values = { { "regional", "REGIONAL" }, { "national", "NATIONAL" } } },
  { key = "levelScaling", label = "LEVEL SCALING", place = 4,
    values = { { "off", "OFF" }, { "bosses", "BOSSES" }, { "all", "ALL" } } },
  { key = "wildScaling", label = "WILD SCALING", place = 5,
    values = { { "off", "OFF" }, { "on", "ON" } } },
  { key = "scaleFrom", label = "SCALE FROM", place = 6,
    values = { { "party", "PARTY" }, { "boxes", "PARTY+BOX" } } },
  { key = "rematch", label = "REMATCH", place = 10,
    values = { { "off", "OFF" }, { "trainers", "TRAINERS" }, { "all", "ALL" } } },
}
