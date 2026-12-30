-- The four moves of an ordinary trainer's Pokemon on HARD and ULTRA
-- (docs/dev/challenge-plan.md, "Difficulty"), as on Crystal: from what it,
-- or a species it evolved from, learns by level up to its level, and from
-- the second badge one attack by TM or HM at most, no stronger than the
-- badges allow.
--
--   1. its best attack;
--   2. the best one of another type;
--   3. one of a third type, when it is worth half the first at least;
--   4. one status move that helps (Sets.STATUS, the best first);
--   5. what is left with the attacks of a type not there yet, then with the
--      moves it knows anyway, then with any other attack.
--
-- Pure Lua: no engine module.  Everything the game knows comes in `env`:
--   env.badges
--   env.moves(mon)            the moves it has at its level
--   env.levelMoves(species)   { { level, move }, ... }
--   env.preEvolutions(species), env.machineMoves(species)
--   env.move(move)            { type, power, accuracy, effect }
--   env.types(species), env.base(species), env.categoryOf(move)
local NewMoves = require((...):gsub("Sets$", "NewMoves"))

local Sets = {}

-- Badges from which a TM attack is in, and the most power it may have.
Sets.TM_BADGES = 2
Sets.CAPS = { { 5, 60 }, { 8, 80 } }
-- All of one region's badges: from there on no trainer of any has a cap.
Sets.FREE_BADGES = 8

-- `env` from src/shared/GameData.lua's table.
function Sets.env(data, badges, seed)
  return {
    badges = badges, seed = seed, moves = data.moves, levelMoves = data.levelMoves,
    preEvolutions = data.preEvolutions, machineMoves = data.machineMoves, move = data.move,
    moveType = data.moveType, types = data.types, base = data.base, categoryOf = data.categoryOf,
  }
end

function Sets.cap(badges)
  for _, row in ipairs(Sets.CAPS) do
    if (badges or 0) < row[1] then return row[2] end
  end
  return math.huge
end

local function set(...)
  local out = {}
  for _, v in ipairs({ ... }) do out[v] = true end
  return out
end

-- Effects by the ROM's number (pret's battle_move_effects.h; the engine's
-- src/core/game3/battle/effect_ids.lua).  Never taken: explosions, one-hit
-- knock-outs, fixed or odd damage, evasion up and accuracy down, a
-- turn lost to recharge, and moves the AI does nothing good with.
Sets.NEVER = set(
  7, 8, 9, 16, 23, 26, 34, 38, 40, 41,       -- Explosion, Dream Eater, Mirror Move, evasion, accuracy, Bide...
  56, 57, 63, 80, 81, 82, 83, 85, 88, 89, 92,  -- Double Team, Transform, Hyper Beam, Mimic, Metronome, Counter...
  95, 97, 99, 101, 108, 121, 122, 123, 130,  -- Sketch, Sleep Talk, Flail, Minimize, Return, Present, Sonic Boom...
  135, 144, 153, 154, 160, 161, 162, 168,    -- Hidden Power, Mirror Coat, Teleport, Beat Up, Stockpile, Memento...
  170, 173, 180, 184, 189)                   -- Focus Punch, Nature Power, Assist, Recycle, Endeavor

-- What a move is worth against its power: several hits, a turn lost, damage
-- to itself.
Sets.FACTOR = {
  [29] = 3, [44] = 2, [77] = 2,                                -- 2-5 hits, two hits
  [39] = 0.5, [75] = 0.5, [145] = 0.5, [151] = 0.5,            -- a turn to charge
  [148] = 0.6, [119] = 0.6, [117] = 0.5,           -- Future Sight, Fury Cutter, Rollout
  [155] = 0.8, [27] = 0.85, [45] = 0.85, [48] = 0.9, [198] = 0.8, -- Fly, Thrash, Jump Kick, recoil
  [182] = 0.8, [204] = 0.8, [42] = 0.9,                        -- Superpower, Overheat, Wrap
}
Sets.POWER = { [104] = 47, [126] = 71 }                        -- Triple Kick, Magnitude
Sets.BY_LEVEL = { [87] = 1.5 }                                 -- Seismic Toss, Night Shade

-- Known moves that help little: only when nothing else is left.
Sets.WEAK = set(18, 19, 20, 46, 47, 58, 59, 60, 86, 94, 100, 106, 113, 116, 143, 156, 11,
  174, 176, 172, 193, 194, 195, 201, 210, 213)

Sets.STATUS = {
  "SPORE", "SLEEP_POWDER", "LOVELY_KISS", "HYPNOSIS", "SING", "GRASSWHISTLE",
  "THUNDER_WAVE", "GLARE", "STUN_SPORE", "WILL_O_WISP", "CONFUSE_RAY", "TOXIC", "LEECH_SEED",
  "DRAGON_DANCE", "SWORDS_DANCE", "BULK_UP", "NASTY_PLOT", "CALM_MIND", "TAIL_GLOW", "BELLY_DRUM", "CURSE", "AMNESIA",
  "RECOVER", "SOFTBOILED", "MILK_DRINK", "SLACK_OFF", "ROOST", "MOONLIGHT", "MORNING_SUN", "SYNTHESIS",
  "REFLECT", "LIGHT_SCREEN",
}
-- Set-up moves only for who attacks on that side.
Sets.FOR_SIDE = { DRAGON_DANCE = "atk", SWORDS_DANCE = "atk", BULK_UP = "atk", BELLY_DRUM = "atk",
  CURSE = "atk", CALM_MIND = "spa", NASTY_PLOT = "spa", TAIL_GLOW = "spa" }

local function has(list, value)
  for _, v in ipairs(list or {}) do
    if v == value then return true end
  end
  return false
end

-- A move no set takes, and one it takes only when nothing else is left.
local function never(move, def) return Sets.NEVER[def.effect] or NewMoves.NEVER[move] end
local function weak(move, def) return Sets.WEAK[def.effect] or NewMoves.WEAK[move] end

-- What an attack is worth to the Pokemon; 0 for one it should not have.
function Sets.worth(mon, move, env)
  local def = env.move(move)
  if not def or never(move, def) then return 0 end
  if Sets.BY_LEVEL[def.effect] then return mon.level * Sets.BY_LEVEL[def.effect] end
  if (def.power or 0) <= 1 then
    if not Sets.POWER[def.effect] then return 0 end
  end
  local value = Sets.POWER[def.effect] or def.power * (NewMoves.FACTOR[move] or Sets.FACTOR[def.effect] or 1)
  if (def.accuracy or 0) > 0 then value = value * def.accuracy / 100 end
  if has(env.types(mon.species), def.type) then value = value * 1.5 end
  local base = env.base(mon.species) or {}
  local best = math.max(base.atk or 0, base.spa or 0)
  if best == 0 then return value end
  return value * ((env.categoryOf(move) == "special" and base.spa or base.atk) or best) / best
end

-- Where it can take each move from: { [move] = "known"|"level"|"machine" }.
function Sets.candidates(mon, env)
  local out = {}
  local function add(move, how)
    local def = env.move(move)
    if def and not out[move] and not never(move, def) then out[move] = how end
  end
  for _, move in ipairs(env.moves(mon)) do add(move, "known") end
  local line = { mon.species }
  for _, pre in ipairs(env.preEvolutions(mon.species) or {}) do line[#line + 1] = pre end
  for _, species in ipairs(line) do
    for _, row in ipairs(env.levelMoves(species) or {}) do
      if row[1] <= mon.level then add(row[2], "level") end
    end
  end
  if (env.badges or 0) < Sets.TM_BADGES then return out end
  local cap = Sets.cap(env.badges)
  for _, species in ipairs(line) do
    for move in pairs(env.machineMoves(species) or {}) do
      local power = (env.move(move) or {}).power or 0
      if power > 1 and NewMoves.capPower(move, power) <= cap then add(move, "machine") end
    end
  end
  return out
end

-- The attacks among them, the best first.
local function ranked(mon, from, env)
  local out = {}
  for move in pairs(from) do
    local value = Sets.worth(mon, move, env)
    if value > 0 then out[#out + 1] = { move = move, value = value, type = env.move(move).type } end
  end
  table.sort(out, function(a, b)
    if a.value ~= b.value then return a.value > b.value end
    return a.move < b.move
  end)
  return out
end

-- The set being made: at most four moves, one of them by TM.
local function newSet(from)
  local picked = { list = {}, used = {}, types = {} }
  function picked.take(move, kind)
    if #picked.list >= 4 or not from[move] or picked.used[move] then return false end
    if from[move] == "machine" then
      if picked.machine then return false end
      picked.machine = true
    end
    picked.list[#picked.list + 1], picked.used[move] = move, true
    if kind then picked.types[kind] = true end
    return true
  end
  -- The best attack of a type it has none of yet, worth `least` or more.
  function picked.newType(attacks, least)
    for _, a in ipairs(attacks) do
      if a.value >= least and not picked.types[a.type] and picked.take(a.move, a.type) then return true end
    end
    return false
  end
  return picked
end

local function takeStatus(picked, side)
  for _, move in ipairs(Sets.STATUS) do
    local wants = Sets.FOR_SIDE[move]
    if (not wants or wants == side) and picked.take(move) then return end
  end
end

-- The moves it knows anyway: the ones that help little only with `all`.
local function takeKnown(picked, known, env, all)
  for _, move in ipairs(known) do
    local def = env.move(move)
    if def and (all or not weak(move, def)) then picked.take(move, def.power > 1 and def.type or nil) end
  end
end

-- The set for a Pokemon ({ species, level }), or nil when it has no attack
-- to choose (Abra, Wobbuffet, Ditto): then it keeps its own.
function Sets.build(mon, env)
  local from = Sets.candidates(mon, env)
  local attacks = ranked(mon, from, env)
  if not attacks[1] then return nil end
  local picked = newSet(from)
  local side = env.categoryOf(attacks[1].move) == "special" and "spa" or "atk"
  picked.newType(attacks, 0)
  picked.newType(attacks, 0)
  picked.newType(attacks, attacks[1].value / 2)
  takeStatus(picked, side)
  picked.newType(attacks, 0)
  local known = env.moves(mon)
  takeKnown(picked, known, env, false)
  for _, a in ipairs(attacks) do picked.take(a.move, a.type) end
  takeKnown(picked, known, env, true)
  return picked.list
end

return Sets
