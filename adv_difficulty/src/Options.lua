-- What is left in this mod of the CHALLENGE page's options: the rows
-- src/shared/Settings.lua and src/shared/OptionsPage.lua read.
return {
  { key = "trainerAi", label = "TRAINER AI", place = 1, default = "improved",
    values = { { "game", "GAME" }, { "improved", "IMPROVED" }, { "sharp", "SHARP" } } },
  { key = "difficulty", label = "DIFFICULTY", place = 2,
    values = { { "normal", "NORMAL" }, { "hard", "HARD" }, { "ultra", "ULTRA" } } },
  { key = "trainerDex", label = "TRAINER DEX", place = 3,
    values = { { "regional", "REGIONAL" }, { "national", "NATIONAL" } } },
}
