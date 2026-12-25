-- With A Tale Across the Sea (adv_across_the_sea), Kanto is played inside
-- Emerald: its trainers have numbers of their own there and a save has two
-- sets of badges.  This asks that mod for its regions (its
-- src/RegionRows.lua says what a row has).  Without it there are none, and
-- everything goes by the game being played.
local Regions = {}
Regions.__index = Regions

Regions.MOD = "adv_across_the_sea"

-- `find(id)`: the mod API's mod.find, asked on every call: that mod may load
-- after this one.
function Regions.new(find) return setmetatable({ find = find }, Regions) end

-- The rows, the player's region first; an empty list without the mod.
function Regions:rows()
  local found = type(self.find) == "function" and self.find(Regions.MOD)
  local exports = type(found) == "table" and found.exports
  if not exports or type(exports.regions) ~= "function" then return {} end
  return exports.regions()
end

-- The region a trainer is from and their number in its game; nil and the same
-- number without the mod.
function Regions:trainer(id)
  id = tonumber(id) or id
  for _, row in ipairs(self:rows()) do
    local own = row.ownTrainer(id)
    if own then return row, own end
  end
  return nil, id
end

return Regions
