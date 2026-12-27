-- Two of a side who play as a team (docs/dev/doubles-ai-plan.md).
--
-- On SHARP (and so on HARD and ULTRA), in double battles, over the choice of
-- src/DoubleChoice.lua.  Either of the two:
--
--   * drops a move that reaches everybody (Earthquake, Explosion...) when it
--     may knock out its own partner, or takes more from it than from those in
--     front together.
--
-- And the second one to choose, who knows what the first is going to do:
--
--   * leaves a Pokemon that the first surely knocks out before it moves, when
--     it has something useful for the other;
--   * joins the first when the two together knock one out and neither would
--     alone;
--   * does not repeat what one of them is enough for: a status or the like on
--     the same Pokemon, a weather, a screen.
local Teamwork = {}

local BOTH, EVERYBODY = 8, 32
Teamwork.USEFUL = 90 -- a score at or under it: the scripts call the move bad
Teamwork.BAD = 80 -- the most a move that hurts the team scores
Teamwork.LOWEST = 85 -- the lowest roll, in percent of the highest

-- Move effects (battle/effects) one of the two is enough for: those on one
-- Pokemon, alike when they share a group, and those on a side or the field.
local ON_ONE = {
  [1] = "status", [33] = "status", [66] = "status", [67] = "status", [167] = "status", [187] = "status",
  [49] = "confusion", [118] = "confusion", [166] = "confusion",
  [84] = "seed", [86] = "disable", [90] = "encore", [106] = "trap", [120] = "attract", [165] = "torment",
  [175] = "taunt",
}
local ON_ALL = {
  [115] = "weather", [136] = "weather", [137] = "weather", [164] = "weather",
  [65] = "reflect", [35] = "light screen", [46] = "mist", [124] = "safeguard",
  [25] = "haze", [112] = "spikes", [114] = "perish song",
}
-- adv_moves', all of effect 0.
local NAMED = { TRICK_ROOM = "trick room", TOXIC_SPIKES = "toxic spikes" }

function Teamwork.resetStats() Teamwork.stats = { spared = 0, left = 0, joined = 0, repeated = 0 } end
Teamwork.resetStats()

local function hp(b) return tonumber(b and b.mon and b.mon.hp) or 0 end

local function count(stat) Teamwork.stats[stat] = Teamwork.stats[stat] + 1 end

-- The share of its HP a move takes, 1 at the most.
local function share(env, st, user, target, num, percent)
  if hp(target) <= 0 then return 0 end
  return math.min(1, env.damage(st, user, target, num) * 100 / percent / hp(target))
end

-- Does the move cost the team more than it brings?
function Teamwork.hurtsPartner(env, st, user, num)
  if env.moveRow(num).target ~= EVERYBODY then return false end
  local mate = env.partner(st, user)
  if not mate then return false end
  local cost, gain = share(env, st, user, mate, num, Teamwork.LOWEST), 0
  for _, foe in ipairs(env.foes(st, user)) do gain = gain + share(env, st, user, foe, num, 100) end
  return cost >= 1 or cost > gain
end

-- Does the first one's move reach this Pokemon?
local function reaches(env, first, target)
  local byte = env.moveRow(first.num).target
  return byte == BOTH or byte == EVERYBODY or first.target == target.id
end

-- Is one of the two enough for what both would do?
function Teamwork.repeats(env, first, target, num)
  local mine, its = env.moveRow(num), env.moveRow(first.num)
  local field = NAMED[mine.name] or ON_ALL[mine.effect]
  if field then return field == (NAMED[its.name] or ON_ALL[its.effect]) end
  local one = ON_ONE[mine.effect]
  return one ~= nil and one == ON_ONE[its.effect] and reaches(env, first, target)
end

-- Lowers in `scores`, against one target, the moves that do the team no good.
-- `first` is what the other one is going to do ({ user, num, target }), nil
-- when nobody has chosen yet.
function Teamwork.adjust(env, st, user, target, scores, first)
  for slot = 1, 4 do
    local num = tonumber(user.mon.moves[slot]) or 0
    if num ~= 0 and (scores[slot] or 0) > 0 then
      if first and Teamwork.repeats(env, first, target, num) then
        scores[slot] = 0
        count("repeated")
      elseif scores[slot] > Teamwork.BAD and Teamwork.hurtsPartner(env, st, user, num) then
        scores[slot] = Teamwork.BAD
        count("spared")
      end
    end
  end
end

-- The slot that knocks the target out together with the first one's hit.
function Teamwork.join(env, st, user, target, scores, bad, first)
  if not first or not reaches(env, first, target) then return nil end
  local hit = env.hits(st, first.user, target, first.num)
  if hit <= 0 or hit >= hp(target) then return nil end
  local hurt = setmetatable({ hp = hp(target) - hit }, { __index = target.mon })
  local slot = env.finish(st, user, setmetatable({ mon = hurt }, { __index = target }), scores, bad)
  if slot then count("joined") end
  return slot
end

-- Is the first one sure to knock the target out before it moves?
local function falls(env, st, first, target)
  if not reaches(env, first, target) then return false end
  if env.hits(st, first.user, target, first.num) < hp(target) then return false end
  return env.moveRow(first.num).priority > 0 or env.speed(st, first.user) > env.speed(st, target)
end

-- The options without those on a Pokemon the first one knocks out, when
-- another one in front has something for it.
function Teamwork.leave(env, st, user, list, first)
  local out, useful = {}, false
  for _, option in ipairs(list) do
    local target = option.target
    local foe = target.side ~= user.side
    if not (first and foe and falls(env, st, first, target)) then
      out[#out + 1] = option
      useful = useful or foe and option.score > Teamwork.USEFUL
    end
  end
  if not useful or #out == #list then return list end
  count("left")
  return out
end

-- What the rules read, on the engine: `base` is Finish.env's.
function Teamwork.env(Finish, base)
  local env = setmetatable({}, { __index = base })
  -- The least a move takes this turn, 0 when it is not sure to land.
  function env.hits(st, user, target, num) return Finish.hits(base, st, user, target, num) end
  function env.finish(st, user, target, scores, bad)
    return (Finish.takes(base, st, user, target, scores, bad))
  end
  return env
end

return Teamwork
