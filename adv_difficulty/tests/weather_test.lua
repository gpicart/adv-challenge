-- SHARP's weather rule (src/Weather.lua): run from the repository's root
-- with luajit adv_difficulty/tests/weather_test.lua.
package.path = "./?.lua;" .. package.path
local Weather = require("adv_difficulty.src.Weather")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- Moves by number: effect, name, type, damage.
local MOVES = {
  [1] = { 137, "SUNNY_DAY", 10, 0 }, [2] = { 0, "EMBER", 10, 20 }, [3] = { 151, "SOLARBEAM", 12, 20 },
  [4] = { 0, "TACKLE", 0, 10 }, [5] = { 115, "SANDSTORM", 5, 0 }, [6] = { 0, "FIRE_BLAST", 10, 999 },
  [7] = { 136, "RAIN_DANCE", 11, 0 }, [8] = { 164, "HAIL", 15, 0 },
}
local function battler(moves, extra)
  local b = { mon = { hp = 100, maxHp = 100, moves = moves }, type1 = 0, type2 = 0, speed = 50 }
  for k, v in pairs(extra or {}) do b[k] = v end
  return b
end
local env = {
  weather = function(st) return st.weather end,
  effect = function(num) return MOVES[num][1] end,
  move = function(num) return MOVES[num][2], MOVES[num][3] end,
  ability = function(b) return b.ability or "" end,
  team = function(st) return st.team end,
  ownAttacks = function(b)
    local out = {}
    for _, num in ipairs(b.mon.moves) do if MOVES[num][4] > 0 then out[#out + 1] = num end end
    return out
  end,
  threatMoves = function(_, p) return p.mon.moves end,
  damage = function(_, _, _, num) return MOVES[num][4] end,
  speed = function(_, b) return b.speed end,
  foes = function(st, _, p) return st.foes or { p } end,
}
-- The scores after the rule, from 100, 104, 100, 0.
local function scores(user, bench, more)
  local st = { player = battler({ 4 }), team = { user, unpack(bench) } }
  for k, v in pairs(more or {}) do st[k] = v end
  local out = { 100, 104, 100, 0 }
  Weather.apply(env, st, user, st.player, out, st.bad)
  return table.concat(out, " ")
end
local FIRST, SAME = "105 104 100 0", "100 104 100 0"
local function sunny(extra) return battler({ 1, 2 }, extra) end
local fire, plain = battler({ 2 }), battler({ 4 })

check(scores(sunny(), { fire }) == FIRST, "two that gain: Sunny Day goes first")
check(scores(sunny(), { plain }) == SAME, "one alone: as the scripts say")
check(scores(battler({ 1, 4 }), { battler({ 3 }), battler({ 4 }, { ability = "CHLOROPHYLL" }) }) == FIRST,
  "Solar Beam and Chlorophyll gain too")
check(scores(sunny(), { battler({ 2 }, { mon = { hp = 0, maxHp = 100, moves = { 2 } } }) }) == SAME,
  "a fainted one does not count")
check(scores(sunny(), { fire }, { weather = "SUN" }) == SAME, "not when it is on")
check(scores(sunny(), { fire }, { weather = "RAIN" }) == FIRST, "over another weather")
check(scores(sunny(), { fire }, { foes = { battler({ 4 }), battler({ 6 }, { speed = 99 }) } }) == SAME,
  "not with a faster one that knocks it out beside the target")
check(scores(sunny(), { fire }, { foes = { battler({ 4 }), battler({ 4 }) } }) == FIRST, "two that do little: it goes")
check(scores(sunny(), { fire }, { bad = { true } }) == SAME, "not a move it can't use")
check(scores(battler({ 1, 6 }), { fire }) == SAME, "it takes a knock-out first")
check(scores(sunny({ mon = { hp = 49, maxHp = 100, moves = { 1, 2 } } }), { fire }) == SAME, "not under half its HP")
local killer = battler({ 6 }, { speed = 90 })
check(scores(sunny(), { fire }, { player = killer }) == SAME, "not when a faster one knocks it out")
check(scores(sunny({ speed = 99 }), { fire }, { player = killer }) == FIRST, "but it does if it moves before")
local steel, ice = battler({ 4 }, { type2 = 8 }), battler({ 4 }, { type1 = 15 })
check(scores(battler({ 5 }, { type1 = 5 }), { steel }) == FIRST, "sandstorm: the types it does not hurt")
check(scores(battler({ 5 }), { steel }) == SAME, "a Normal type does not gain from it")
check(scores(battler({ 8 }, { type1 = 15 }), { ice }) == FIRST, "hail: Ice")
check(scores(battler({ 7 }), { battler({ 4 }, { ability = "SWIFT_SWIM" }), battler({ 4 }, { ability = "SWIFT_SWIM" }) })
  == FIRST, "rain: Swift Swim")
check(Weather.stats.first == 8, "and it counts them: " .. Weather.stats.first)

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
