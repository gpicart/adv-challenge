-- The written teams come in three tables, one for the games that play alike
-- (gpicart, 2026-12-24).
local GameTable = {}

GameTable.OF = {
  emerald = "emerald",
  ruby = "rs", sapphire = "rs",
  firered = "frlg", leafgreen = "frlg",
}

-- The table a game reads, or nil.
function GameTable.of(gameId) return GameTable.OF[gameId] end

return GameTable
