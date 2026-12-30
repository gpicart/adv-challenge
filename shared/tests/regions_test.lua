-- The regions of A Tale Across the Sea (shared/Regions.lua) and who is a boss
-- in each (shared/Bosses.lua), against the engine's own constant tables
-- (.upstream, ENGINE): run from the repository's root with
-- luajit shared/tests/regions_test.lua.
local ENGINE = os.getenv("ENGINE") or ".upstream"
package.path = "./?.lua;" .. ENGINE .. "/?.lua;" .. ENGINE .. "/?/init.lua;" .. package.path
local t = require("shared.tests.kit").new()
local Bosses, Regions = require("shared.Bosses"), require("shared.Regions")

local function constantsOf(game)
  return {
    trainer_classes = require("src.core.game3.constants." .. game .. ".trainer_classes"),
    trainers = require("src.core.game3.constants." .. game .. ".trainers"),
  }
end

-- Kanto as that mod numbers it: trainers 8000 on, classes by name as
-- Emerald's or 1000 on.
local MOVED = 8000
local emerald, firered = constantsOf("emerald"), constantsOf("firered")
local function classIn(name)
  local own = firered.trainer_classes.byName[name]
  return own and (emerald.trainer_classes.byName[name] or own + 1000)
end
local rows = {
  { id = "kanto", game = "firered", trainerClass = classIn,
    ownTrainer = function(id)
      local own = id and id - MOVED
      return firered.trainers.byId.TRAINER_[own] and own or nil
    end },
  { id = "hoenn", game = "emerald", trainerClass = function(name) return emerald.trainer_classes.byName[name] end,
    ownTrainer = function(id) return id and id < MOVED and id or nil end },
}
local installed, drawn, badges = true, nil, nil
local regions = Regions.new(function(id)
  if id ~= "adv_across_the_sea" or not installed then return nil end
  return { exports = { badges = badges, regions = function() return rows end,
    drawnRegions = drawn and function() return drawn end } }
end)

local row, own = regions:trainer(8414)
t.check(row == rows[1] and own == 414, "Brock's number is Kanto's")
row, own = regions:trainer(265)
t.check(row == rows[2] and own == 265, "Roxanne's is Hoenn's")
t.check(#regions:rows() == 2, "two regions")

local b = Bosses.join(regions, constantsOf)
local function kanto(name) return MOVED + firered.trainers.byName[name] end
local early, boss = classIn("TRAINER_CLASS_RIVAL_EARLY"), classIn("TRAINER_CLASS_BOSS")
t.check(early > 1000 and boss > 1000, "Emerald has no such classes")
t.check(b:isBoss(kanto("TRAINER_LEADER_BROCK"), classIn("TRAINER_CLASS_LEADER")), "Brock")
t.check(b:isBoss(kanto("TRAINER_RIVAL_ROUTE22_EARLY_SQUIRTLE"), early), "the Route 22 rival")
t.check(b:isBoss({ id = kanto("TRAINER_BOSS_GIOVANNI"), class = boss }), "Giovanni, as a row")
t.check(b:untouched(kanto("TRAINER_RIVAL_OAKS_LAB_SQUIRTLE")), "Oak's lab untouched")
t.check(not b:isBoss(kanto("TRAINER_RIVAL_OAKS_LAB_SQUIRTLE"), early), "and not a boss")
t.check(not b:isBoss(kanto("TRAINER_YOUNGSTER_BEN"), classIn("TRAINER_CLASS_YOUNGSTER")), "not a Youngster")
t.check(b:isBoss(emerald.trainers.byName.TRAINER_WALLY_VR_1, 0), "Wally, in Hoenn")
t.check(not b:isBoss(MOVED + emerald.trainers.byName.TRAINER_WALLY_VR_1, 0), "nobody of his number in Kanto")
local rival = emerald.trainer_classes.byName.TRAINER_CLASS_RIVAL
t.check(b:isBoss(15001, rival) and not b:untouched(15001), "the rival of both regions, from neither")
t.check(not b:isBoss(15001, classIn("TRAINER_CLASS_YOUNGSTER")), "not anyone from neither")
t.check(not b:isBoss(emerald.trainers.byName.TRAINER_RED, rival), "nor Hoenn's others of his class")
t.check(b:keepsBag(emerald.trainers.byName.TRAINER_WALLY_MAUVILLE), "Wally's bag")
t.check(b:isLeader(classIn("TRAINER_CLASS_LEADER")) and not b:isLeader(boss), "leaders by class")
t.check(b:trainerName(8414) == "TRAINER_LEADER_BROCK", "names")

-- That mod's own bosses, of no region, by their names.
local NAMES = { [8901] = "JESSIE", [8902] = "GRUNT", [414] = "JESSIE" }
local named = Bosses.join(regions, constantsOf, function(id) return NAMES[id] end)
local grunt = classIn("TRAINER_CLASS_TEAM_ROCKET")
t.check(named:isOwn(8901) and named:isBoss(8901, grunt) and not named:untouched(8901), "JESSIE, of no region")
t.check(not named:isOwn(8902) and not named:isBoss(8902, grunt), "not a GRUNT")
t.check(not named:isOwn(8903) and not named:isOwn(414), "nor who has no name, or somebody of a game's")
t.check(named:staysAs(8901, "MEOWTH") and not named:staysAs(8901, "EKANS") and not named:staysAs(8902, "MEOWTH")
  and not b:staysAs(8901, "MEOWTH") and not Bosses.new(emerald):staysAs(1, "MEOWTH"), "only her MEOWTH never evolves")
t.check(not b:isOwn(8901) and not Bosses.new(emerald):isOwn(8901), "nor without names or that mod")

-- One read from no game says who its trainers are.
local DRAWN = { [1] = { boss = true, untouched = true }, [2] = { boss = false, key = "guard1" },
  [3] = { boss = true } }
local isThere = false
drawn = { { id = "johto", here = function() return isThere end, trainer = function(id) return DRAWN[id - 12000] end } }
t.check(b:isBoss(12003, 1024) and not b:untouched(12003), "a leader of it")
t.check(not b:isBoss(12002, classIn("TRAINER_CLASS_LEADER")), "not whoever it says is not")
t.check(b:untouched(12001) and not b:isBoss(12001, rival), "its first rival battle untouched")
t.check(regions:drawnTrainer(12003).region == "johto" and regions:drawnTrainer(8414) == nil, "and which region's")
t.check(regions:drawnTrainer(12002).key == "guard1" and regions:drawnTrainer(12003).key == nil,
  "and what they are called")
t.check(b:trainerName(12003) == false and not b:keepsBag(12003), "no name")
t.check(#regions:rows() == 2 and regions:all()[3].id == "johto", "not among the rows, after them")
isThere = true
t.check(regions:all()[1].id == "johto" and regions:all()[2] == rows[1], "first when the player is there")

t.check(regions:badgeCount() == nil, "a version that does not count the badges")
badges = { count = function() return 11 end }
t.check(regions:badgeCount() == 11, "the badges of every region")

local had = { rows[1].badges, rows[2].badges }
rows[1].badges, rows[2].badges = function() return 2 end, function() return 8 end
drawn[1].badges = function() return 5 end
t.check(regions:mostBadges() == 8, "the most of one region")
rows[1].badges, rows[2].badges = had[1], had[2]

t.check(regions:anyLeague() == false, "no League won")
drawn[1].league = function() return true end
t.check(regions:anyLeague() == true, "Johto's counts")

installed = false
t.check(regions:anyLeague() == nil, "nobody to say without the mod")
t.check(regions:badgeCount() == nil and regions:mostBadges() == nil, "none without the mod")
row, own = regions:trainer(265)
t.check(#regions:rows() == 0 and row == nil and own == 265, "without the mod: no regions")
t.check(#regions:all() == 0 and #Regions.new(nil):rows() == 0, "nor without mod.find")
t.finish()
