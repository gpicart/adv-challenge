-- The written teams come in three tables, one for the games that play alike
-- (gpicart, 2026-12-24), and one for the region of A Tale Across the Sea that
-- comes from no game (shared/Regions.lua's `drawn`), and one for its trainers of
-- no region (shared/Bosses.lua's OWN_NAMES).
local GameTable = {}

GameTable.OF = {
  emerald = "emerald",
  ruby = "rs", sapphire = "rs",
  firered = "frlg", leafgreen = "frlg",
  johto = "johto",
  rocket = "rocket",
}

-- The table a game reads, or nil.
function GameTable.of(gameId) return GameTable.OF[gameId] end

return GameTable
