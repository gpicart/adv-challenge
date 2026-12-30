-- With A Tale Across the Sea (adv_across_the_sea), Kanto is played inside
-- Emerald: its trainers have numbers of their own there and a save has two
-- sets of badges.  This asks that mod for its regions (its
-- src/RegionRows.lua says what a row has).  Without it there are none, and
-- everything goes by the game being played.
--
-- A region of that mod may be read from no game, as Johto: its trainers are in
-- no list of constants.  Such a one is not among the rows: `drawn()` has it,
-- with what the mod says of it: `here()`, `badges()`, `league()`, `aces` (the
-- levels of its eight leaders' best and its champion's) and `trainer(id)`,
-- { boss, untouched } for one of its own.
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

-- The regions read from no game.
function Regions:drawn()
  local found = type(self.find) == "function" and self.find(Regions.MOD)
  local exports = type(found) == "table" and found.exports
  if not exports or type(exports.drawnRegions) ~= "function" then return {} end
  return exports.drawnRegions()
end

-- All of them, the player's first.
function Regions:all()
  local out = {}
  for i, row in ipairs(self:rows()) do out[i] = row end
  for _, row in ipairs(self:drawn()) do table.insert(out, row.here() and 1 or #out + 1, row) end
  return out
end

-- What is said of a trainer of a region read from no game, with that
-- `region`'s id; nil for the rest.  `key`: the trainer's name in that mod's
-- own list, that a later version says.
function Regions:drawnTrainer(id)
  for _, row in ipairs(self:drawn()) do
    local trainer = row.trainer(tonumber(id))
    if trainer then
      return { boss = trainer.boss, untouched = trainer.untouched, key = trainer.key, region = row.id }
    end
  end
end

-- How many badges the player has, of every region: that mod's own count, which
-- is not less while FRESH START is on.  nil without the mod.
function Regions:badgeCount()
  local found = type(self.find) == "function" and self.find(Regions.MOD)
  local badges = type(found) == "table" and found.exports and found.exports.badges
  return badges and badges.count() or nil
end

-- The most badges the player has of one region; nil without the mod.
function Regions:mostBadges()
  local most
  for _, row in ipairs(self:all()) do most = math.max(most or 0, row.badges()) end
  return most
end

-- Has the player won a League, any region's?  nil without the mod.
function Regions:anyLeague()
  local all = self:all()
  if #all == 0 then return nil end
  for _, row in ipairs(all) do
    if row.league and row.league() then return true end
  end
  return false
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
