-- The bosses' bags on HARD and ULTRA (docs/dev/challenge-plan.md,
-- "Difficulty"): the healing items the game's AI uses in battle.
--
-- The game gives most leaders two, and none to the rival, the admins,
-- Giovanni outside his gym or Brock.  On HARD and ULTRA (gpicart's pick,
-- Crystal's rule):
--   * the potion follows the team's top level, after LEVEL SCALING: Super
--     Potion up to 19, Hyper Potion 20 to 39, Max Potion 40 to 54, Full
--     Restore from 55.  A weaker one of the game's is lifted to it, a
--     stronger one stays;
--   * HARD brings one up to four badges and two from the fifth; ULTRA one
--     more.  Who already has more keeps them;
--   * the game's other items (Full Heal) stay.  Four in all, the engine's
--     most.  No X items.
--
-- The rule is pure Lua.  The battle reads the bag from the trainer's record
-- (Trainers.info), not from the foe it is given, unless it gets
-- `trainerItems`: BossBag.install hands it the foe's.
local Difficulty = require((...):gsub("BossBag$", "Difficulty"))

local BossBag = {}

-- Item numbers, the same in the five games, by strength.
BossBag.POTION, BossBag.SUPER, BossBag.HYPER, BossBag.MAX, BossBag.FULL = 13, 22, 21, 20, 19
BossBag.RANK = { [13] = 1, [22] = 2, [21] = 3, [20] = 4, [19] = 5 }

BossBag.SLOTS = 4
-- HARD's second heal comes with this many badges.
BossBag.MORE_FROM = 5

function BossBag.potionFor(top)
  if top <= 19 then return BossBag.SUPER end
  if top <= 39 then return BossBag.HYPER end
  if top <= 54 then return BossBag.MAX end
  return BossBag.FULL
end

-- The heals a boss brings at least.
function BossBag.count(difficulty, badges)
  return ((badges or 0) >= BossBag.MORE_FROM and 2 or 1) + (difficulty == Difficulty.ULTRA and 1 or 0)
end

local function topLevel(party)
  local top = 0
  for _, mon in ipairs(party) do top = math.max(top, tonumber(mon.level) or 0) end
  return top
end

-- A new bag from the game's `items` (item numbers, 0 for none), always of
-- four numbers.
function BossBag.fill(items, top, want)
  local potion, out, heals = BossBag.potionFor(top), {}, 0
  for i = 1, BossBag.SLOTS do
    local item = tonumber(items and items[i]) or 0
    local rank = BossBag.RANK[item]
    if rank then
      heals = heals + 1
      if rank < BossBag.RANK[potion] then item = potion end
    end
    if item ~= 0 then out[#out + 1] = item end
  end
  while heals < want and #out < BossBag.SLOTS do
    out[#out + 1], heals = potion, heals + 1
  end
  while #out < BossBag.SLOTS do out[#out + 1] = 0 end
  return out
end

-- Gives the foe (Trainers.foeFromId's) its bag; `ctx` is src/BossStep.lua's,
-- plus ctx.keepsBag(trainerId): does this boss keep the game's?
-- The list is a new one: the game's is the trainer's own, for every battle.
function BossBag.onFoe(foe, trainerId, ctx)
  local difficulty, party = Difficulty.normalize(ctx.difficulty), foe and foe.party
  if type(party) ~= "table" or #party == 0 or not Difficulty.raised(difficulty) then return foe end
  if not ctx.isBoss(trainerId, foe.trainerClass) or ctx.keepsBag(trainerId) then return foe end
  if ctx.untouched and ctx.untouched(trainerId, foe.trainerClass) then return foe end
  foe.items = BossBag.fill(foe.items, topLevel(party), BossBag.count(difficulty, ctx.data.badges()))
  return foe
end

-- Wraps Battle.start once: the foe's own bag goes into the battle.  Two
-- trainers at once share the first one's, as in the game.
function BossBag.install(Battle)
  if type(Battle) ~= "table" or type(Battle.start) ~= "function" then return false end
  if Battle._advChallengeStart then return true end
  local original = Battle.start
  Battle._advChallengeStart = original
  Battle.start = function(opts, ...)
    if type(opts) == "table" and not opts.wild and not opts.trainerItems and type(opts.foe) == "table" then
      opts.trainerItems = opts.foe.items
    end
    return original(opts, ...)
  end
  return true
end

return BossBag
