-- Who is a boss (src/Bosses.lua), against the engine's own constant tables
-- of the three games (.upstream, ENGINE): run from the repository's root
-- with luajit adv_challenge/tests/bosses_test.lua.
local ENGINE = os.getenv("ENGINE") or ".upstream"
package.path = "./?.lua;" .. ENGINE .. "/?.lua;" .. ENGINE .. "/?/init.lua;" .. package.path
local Bosses = require("adv_challenge.src.Bosses")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

local function constants(game)
  return {
    trainer_classes = require("src.core.game3.constants." .. game .. ".trainer_classes"),
    trainers = require("src.core.game3.constants." .. game .. ".trainers"),
  }
end

local function ids(set, game)
  return function(name) return set.trainers.byName[name] or error(game .. " has no " .. name) end
end

local function classOf(set, name) return set.trainer_classes.byName[name] end

for _, game in ipairs({ "emerald", "ruby", "firered" }) do
  local set = constants(game)
  local b = Bosses.new(set)
  local n = 0
  for _ in pairs(b:bossClasses()) do n = n + 1 end
  check(n >= 4, game .. ": boss classes found: " .. n)
  check(b:isBoss(1, classOf(set, "TRAINER_CLASS_LEADER")), game .. ": a leader is a boss")
  check(b:isBoss(1, classOf(set, "TRAINER_CLASS_ELITE_FOUR")), game .. ": the Elite Four are bosses")
  check(b:isBoss({ id = 1, class = classOf(set, "TRAINER_CLASS_CHAMPION") }), game .. ": a row works too")
  check(not b:isBoss(1, classOf(set, "TRAINER_CLASS_HIKER")), game .. ": a Hiker is not")
end

-- Emerald.
do
  local set = constants("emerald")
  local b, id = Bosses.new(set), ids(set, "emerald")
  local rival = classOf(set, "TRAINER_CLASS_RIVAL")
  check(b:isBoss(id("TRAINER_MAY_ROUTE_110_MUDKIP"), rival), "Emerald: May on Route 110 is a boss")
  check(b:isBoss(id("TRAINER_BRENDAN_LILYCOVE_TORCHIC"), rival), "Emerald: Brendan in Lilycove")
  check(b:isBoss(id("TRAINER_WALLY_VR_1"), rival), "Emerald: Wally")
  check(b:isBoss(id("TRAINER_STEVEN"), rival), "Emerald: Steven")
  check(not b:isBoss(id("TRAINER_RED"), rival), "Emerald: the unused Red is not")
  check(b:isBoss(id("TRAINER_ARCHIE"), classOf(set, "TRAINER_CLASS_AQUA_LEADER")), "Emerald: Archie")
  check(b:isBoss(id("TRAINER_TABITHA_MT_CHIMNEY"), classOf(set, "TRAINER_CLASS_MAGMA_ADMIN")), "Emerald: Tabitha")
  for _, name in ipairs({ "TRAINER_MAY_ROUTE_103_MUDKIP", "TRAINER_BRENDAN_ROUTE_103_TORCHIC",
      "TRAINER_MAY_PLACEHOLDER" }) do
    check(b:untouched(id(name)), "Emerald: " .. name .. " untouched")
    check(not b:isBoss(id(name), rival), "Emerald: " .. name .. " not a boss")
  end
  check(not b:untouched(id("TRAINER_MAY_ROUTE_110_MUDKIP")), "Emerald: the second rival battle is not untouched")
  check(b:keepsBag(id("TRAINER_WALLY_MAUVILLE")) and not b:keepsBag(id("TRAINER_WALLY_VR_1")),
    "Emerald: Wally keeps his bag in Mauville only")
end

-- Ruby/Sapphire: the rival numbered.
do
  local set = constants("ruby")
  local b, id = Bosses.new(set), ids(set, "ruby")
  check(b:untouched(id("TRAINER_MAY_1")) and b:untouched(id("TRAINER_BRENDAN_7")), "Ruby: Route 103 untouched")
  check(b:keepsBag(id("TRAINER_WALLY_2")) and not b:keepsBag(id("TRAINER_WALLY_1")),
    "Ruby: Wally keeps his bag in Mauville only")
  check(b:isBoss(id("TRAINER_MAY_2"), 0) and not b:untouched(id("TRAINER_MAY_2")), "Ruby: May 2 is a boss")
  check(b:isBoss(id("TRAINER_WALLY_1"), 0), "Ruby: Wally")
end

-- FireRed/LeafGreen.
do
  local set = constants("firered")
  local b, id = Bosses.new(set), ids(set, "firered")
  local early = classOf(set, "TRAINER_CLASS_RIVAL_EARLY")
  check(b:untouched(id("TRAINER_RIVAL_OAKS_LAB_SQUIRTLE")), "FireRed: Oak's lab untouched")
  check(not b:isBoss(id("TRAINER_RIVAL_OAKS_LAB_SQUIRTLE"), early), "FireRed: and not a boss")
  check(b:isBoss(id("TRAINER_RIVAL_ROUTE22_EARLY_SQUIRTLE"), early), "FireRed: Route 22 rival is a boss")
  check(b:isBoss(id("TRAINER_BOSS_GIOVANNI"), classOf(set, "TRAINER_CLASS_BOSS")), "FireRed: Giovanni")
  check(not b:isBoss(id("TRAINER_YOUNGSTER_BEN"), classOf(set, "TRAINER_CLASS_YOUNGSTER")), "FireRed: a Youngster")
end

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
