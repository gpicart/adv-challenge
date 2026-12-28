-- Who is a boss, and which battles are never touched
-- (docs/dev/challenge-plan.md, "Scaling" and "Difficulty").
--
-- A boss is a trainer of a boss class (Bosses.CLASSES: leaders, the Elite
-- Four, the champion, the FireRed/LeafGreen rival and Giovanni, Team Aqua's
-- and Team Magma's leaders and admins), or one of the Hoenn games' named
-- trainers of the plain "POKEMON TRAINER" class (Bosses.TRAINERS: May,
-- Brendan, Wally, Steven).
--
-- Untouched (Bosses.UNTOUCHED): the first rival battle, fought with the
-- starter alone (Route 103 in Hoenn, Oak's lab in Kanto).  Its levels, team
-- and training stay the ROM's whatever the options say.
--
-- Classes and trainers are named by their pret constants and turned into
-- the game's own numbers through the engine's constant tables
-- (src/core/game3/constants/<game>/), so one list serves the five games:
-- a name a game does not have is simply skipped.
--
-- Pure Lua.  `Bosses.new(constants)` takes the game's constant set
-- (`require("src.core.game3.constants").of(game)`, or any table with
-- `trainer_classes.byName` and `trainers.byId.TRAINER_`).
local Bosses = {}

-- pret's TRAINER_CLASS_* names (include/constants/trainers.h of the three
-- games).
Bosses.CLASSES = {
  "TRAINER_CLASS_LEADER",
  "TRAINER_CLASS_ELITE_FOUR",
  "TRAINER_CLASS_CHAMPION",
  -- FireRed/LeafGreen: the rival (both classes) and Giovanni.
  "TRAINER_CLASS_RIVAL_EARLY",
  "TRAINER_CLASS_RIVAL_LATE",
  "TRAINER_CLASS_BOSS",
  -- Ruby, Sapphire and Emerald: the teams' leaders and admins.
  "TRAINER_CLASS_AQUA_LEADER",
  "TRAINER_CLASS_AQUA_ADMIN",
  "TRAINER_CLASS_MAGMA_LEADER",
  "TRAINER_CLASS_MAGMA_ADMIN",
}

-- Trainer constants (Lua patterns over pret's TRAINER_* names) that are
-- bosses whatever their class: the Hoenn rival, Wally and Steven share the
-- "POKEMON TRAINER" class with trainers that are not bosses.
Bosses.TRAINERS = {
  "^TRAINER_MAY_",
  "^TRAINER_BRENDAN_",
  "^TRAINER_WALLY_",
  "^TRAINER_STEVEN$",
}

-- Never touched: the first rival battle in every game.
Bosses.UNTOUCHED = {
  "^TRAINER_MAY_ROUTE_103_",
  "^TRAINER_BRENDAN_ROUTE_103_",
  "^TRAINER_RIVAL_OAKS_LAB_",
  -- Ruby and Sapphire number them: 1, 4 and 7 are Route 103 (the same
  -- trainer ids as Emerald's ROUTE_103 ones, 520/523/526 and 529/532/535).
  "^TRAINER_BRENDAN_[147]$",
  "^TRAINER_MAY_[147]$",
  -- Emerald's unused copies of the player for the Frontier.
  "_PLACEHOLDER$",
}

-- Bosses whose bag stays the game's (src/BossBag.lua): Wally in Mauville,
-- with one Ralts.
Bosses.OWN_BAG = {
  "^TRAINER_WALLY_MAUVILLE$",
  -- The same battle in Ruby and Sapphire.
  "^TRAINER_WALLY_2$",
}

local function matchesAny(name, patterns)
  if type(name) ~= "string" then return false end
  for _, p in ipairs(patterns) do
    if name:find(p) then return true end
  end
  return false
end

local Resolver = {}
Resolver.__index = Resolver

-- A resolver for one game.  `classId(name)`: a class's number, for a region
-- whose classes are not numbered as in its game.
function Bosses.new(constants, classId)
  local self = setmetatable({ constants = constants }, Resolver)
  local byName = constants and constants.trainer_classes and constants.trainer_classes.byName or {}
  classId = classId or function(name) return byName[name] end
  self.classIds = {}
  for _, name in ipairs(Bosses.CLASSES) do
    local id = classId(name)
    if id then self.classIds[id] = name end
  end
  local trainers = constants and constants.trainers and constants.trainers.byId
  self.trainerNames = trainers and trainers.TRAINER_ or {}
  return self
end

-- The pret constant of a trainer id (TRAINER_ROXANNE_1), or nil.
function Resolver:trainerName(trainerId)
  return self.trainerNames[tonumber(trainerId)]
end

-- The class ids of this game that are boss classes, as a set of
-- id -> pret name (for the difficulty's boss_report).
function Resolver:bossClasses()
  return self.classIds
end

-- isBoss(trainerId, classId) or isBoss(row), the row being a trainer
-- record with `id` (or `trainerId`) and `class` (or `trainerClass`).
function Resolver:isBoss(trainerId, classId)
  if type(trainerId) == "table" then
    local row = trainerId
    trainerId = row.id or row.trainerId
    classId = row.class or row.trainerClass
  end
  if self:untouched(trainerId) then return false end
  if self.classIds[tonumber(classId)] then return true end
  return matchesAny(self:trainerName(trainerId), Bosses.TRAINERS)
end

-- Is this class the gym leaders'?
function Resolver:isLeader(classId)
  return self.classIds[tonumber(classId)] == "TRAINER_CLASS_LEADER"
end

-- Is this battle left exactly as the ROM has it?
function Resolver:untouched(trainerId)
  if type(trainerId) == "table" then trainerId = trainerId.id or trainerId.trainerId end
  return matchesAny(self:trainerName(trainerId), Bosses.UNTOUCHED)
end

-- Does this boss keep the game's bag?
function Resolver:keepsBag(trainerId)
  return matchesAny(self:trainerName(trainerId), Bosses.OWN_BAG)
end

-- The same answers over several regions (src/shared/Regions.lua), each
-- trainer by their own region's list, and those of a region read from no game
-- by what that mod says of them.  One who is from none is that mod's own: the
-- rival all share, of the class of Hoenn's, and those of OWN_NAMES, whom it
-- has in the three regions with a GRUNT's class.
local Joined = {}
Joined.__index = Joined
Joined.RIVAL = "TRAINER_CLASS_RIVAL"
Bosses.OWN_NAMES = { JESSIE = true, JAMES = true, BUTCH = true, CASSIDY = true }
-- JESSIE's MEOWTH, the one that talks, is never a PERSIAN.
Bosses.NEVER_EVOLVE = { MEOWTH = true }

-- `constantsOf(game)`: the engine's constant set of a game; `nameOf(id)`: the
-- name of a trainer.
function Bosses.join(regions, constantsOf, nameOf)
  local self = setmetatable({ regions = regions, nameOf = nameOf,
    byRegion = {}, classIds = {}, own = Bosses.new() }, Joined)
  for _, row in ipairs(regions:rows()) do
    local resolver = Bosses.new(constantsOf(row.game), row.trainerClass)
    self.byRegion[row.id] = resolver
    for id, name in pairs(resolver.classIds) do self.classIds[id] = name end
    local rival = row.trainerClass(Joined.RIVAL)
    if rival then self.own.classIds[rival] = Joined.RIVAL end
  end
  return self
end

-- The trainer's list and their number in it.
function Joined:of(trainerId)
  local row, own = self.regions:trainer(trainerId)
  return row and self.byRegion[row.id] or self.own, own
end

-- Is the trainer one of that mod's own bosses, of no region?
function Joined:isOwn(trainerId)
  local regions = self.regions
  if not self.nameOf or regions:trainer(trainerId) or regions:drawnTrainer(trainerId) then return false end
  return Bosses.OWN_NAMES[self.nameOf(trainerId) or ""] == true
end
function Resolver.isOwn() return false end

-- Does this Pokemon of the trainer's stay as it is, whatever its level?
function Joined:staysAs(trainerId, species)
  return Bosses.NEVER_EVOLVE[species or ""] == true and self:isOwn(trainerId)
end
function Resolver.staysAs() return false end

function Joined:isBoss(trainerId, classId)
  if type(trainerId) == "table" then
    local row = trainerId
    trainerId, classId = row.id or row.trainerId, row.class or row.trainerClass
  end
  local drawn = self.regions:drawnTrainer(trainerId)
  if drawn then return drawn.boss == true and not drawn.untouched end
  local list, own = self:of(trainerId)
  return list:isBoss(own, classId) or self:isOwn(trainerId)
end

for _, name in ipairs({ "trainerName", "untouched", "keepsBag" }) do
  Joined[name] = function(self, trainerId)
    if type(trainerId) == "table" then trainerId = trainerId.id or trainerId.trainerId end
    local drawn = self.regions:drawnTrainer(trainerId)
    if drawn then return drawn[name] or false end
    local list, own = self:of(trainerId)
    return list[name](list, own)
  end
end
Joined.bossClasses, Joined.isLeader = Resolver.bossClasses, Resolver.isLeader

local function nameOf(id)
  local trainer = require("src.core.game3.scripting.trainers").get(id)
  return trainer and trainer.name
end

-- A function that answers the list of the game being played, or of all its
-- regions, each built once, when it is first asked (the game's constants are
-- known by then).
function Bosses.finder(regions)
  local bossesOf = {}
  return function()
    local Constants = require("src.core.game3.constants")
    local function constantsOf(game) return Constants.of(Constants.gameKey(game)) end
    local session = require("src.core.game3.runtime").getSession()
    local key = #regions:rows() > 0 and "regions" or Constants.gameKey(Constants.versionOf(session))
    bossesOf[key] = bossesOf[key] or (key == "regions" and Bosses.join(regions, constantsOf, nameOf))
      or Bosses.new(constantsOf(key))
    return bossesOf[key]
  end
end

return Bosses
