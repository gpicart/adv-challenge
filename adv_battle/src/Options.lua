-- BATTLE HUD, LAST BALL, CATCH CHANCE, CRITICAL CATCH, EFFECTIVENESS and IDLE
-- ANIMS (only in Emerald: main.lua gives it a `shown`): the rows
-- src/shared/Settings.lua and src/shared/OptionsPage.lua read, and their page.
local OFF_ON = { { "off", "OFF" }, { "on", "ON" } }

return {
  { key = "hud", label = "BATTLE HUD", place = 1, values = OFF_ON, default = "on" },
  { key = "lastBall", label = "LAST BALL", place = 2, values = OFF_ON, default = "on" },
  { key = "catchChance", label = "CATCH CHANCE", place = 3, values = OFF_ON, default = "on" },
  { key = "critical", label = "CRITICAL CATCH", place = 4, values = OFF_ON, default = "on" },
  { key = "effectiveness", label = "EFFECTIVENESS", place = 5, default = "known",
    values = { { "off", "OFF" }, { "known", "KNOWN" }, { "always", "ALWAYS" } } },
  { key = "idle", label = "IDLE ANIMS", place = 6, values = OFF_ON, default = "on" },
  page = {
    id = "group.adv_battle",
    label = "ADVANCE BATTLE",
    prefix = "adv_battle.",
    after = { "group.battle", "group.adv_challenge" },
  },
}
