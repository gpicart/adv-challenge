-- A boss fought far above the game's levels (src/Late.lua): run from the
-- repository's root with luajit adv_difficulty/tests/late_test.lua.
package.path = "./?.lua;" .. package.path
local t = require("shared.tests.kit").new()
local Late = require("adv_difficulty.src.Late")
local Sets = require("adv_difficulty.src.Sets")

local rom = { { level = 12 }, { level = 14 } }
t.check(not Late.is({ { level = 12 }, { level = 14 } }, rom), "at the game's levels")
t.check(not Late.is({ { level = 33 } }, rom), "19 over is not far")
t.check(Late.is({ { level = 30 }, { level = 34 } }, rom), "20 over is")
t.check(not Late.stale({ { level = 23 } }, rom) and Late.stale({ { level = 24 } }, rom)
  and Late.stale({ { level = 34 } }, rom), "its written attacks are weak from 10 over")
t.check(not Late.is({ { level = 60 } }, nil), "nobody the ROM knows")

local MOVES = {
  TACKLE = { type = "NORMAL", power = 35, accuracy = 95, effect = 0 },
  EARTHQUAKE = { type = "GROUND", power = 100, accuracy = 100, effect = 0 },
  ROCK_SLIDE = { type = "ROCK", power = 75, accuracy = 90, effect = 0 },
}
local env = {
  badges = 0,
  moves = function(mon) return mon.moves or {} end,
  levelMoves = function(species)
    return species == "GOLEM" and { { 1, "TACKLE" }, { 40, "EARTHQUAKE" }, { 45, "ROCK_SLIDE" } } or {}
  end,
  preEvolutions = function() return {} end, machineMoves = function() return {} end,
  move = function(move) return MOVES[move] end,
  types = function() return { "ROCK", "GROUND" } end,
  base = function() return { atk = 110, spa = 55 } end,
  categoryOf = function() return "physical" end,
}
local party = {
  { species = "GEODUDE", speciesId = 74, level = 60, moves = { "TACKLE" }, moveIds = { 33 } },
  { species = "ONIX", speciesId = 95, level = 60, moves = { "TACKLE" }, moveIds = { 33 } },
  { species = "ABRA", speciesId = 63, level = 60, moves = { "TELEPORT" } },
}
Late.apply(party, function(species) return species == "GEODUDE" and "GOLEM" or species end,
  function(mon) return mon.species == "ONIX" and { species = "ONIX", moves = { "ROCK_SLIDE" } } or nil end,
  function(mon) return Sets.build(mon, env) end)
t.check(party[1].species == "GOLEM" and party[1].speciesId == nil, "grown by its level")
t.check(party[1].moves[1] == "EARTHQUAKE" and party[1].moves[2] == "ROCK_SLIDE" and party[1].moveIds == nil,
  "with a set for it: " .. table.concat(party[1].moves, " "))
t.check(party[2].moves[1] == "ROCK_SLIDE" and party[2].moveIds == nil and party[2].adv_row.species == "ONIX",
  "the written set of its line first")
t.check(party[3].species == "ABRA" and party[3].speciesId == 63 and party[3].moves[1] == "TELEPORT",
  "one with no attack keeps its own")
t.finish()
