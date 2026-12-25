-- The options of every mod of the pack, for the suites of shared/.
local Mods = {}

-- Not in the page's order.
Mods.IDS = { "adv_exp", "adv_scaling", "adv_difficulty" }

function Mods.settings(id) return require("shared.Settings").new(require(id .. ".src.Options")) end

-- Every mod's rows, in the page's order.
function Mods.rows()
  local rows = {}
  for _, id in ipairs(Mods.IDS) do
    for _, row in ipairs(require(id .. ".src.Options")) do rows[#rows + 1] = row end
  end
  table.sort(rows, function(a, b) return a.place < b.place end)
  return rows
end

return Mods
