-- Set-up moves that are not worth their turn (docs/dev/challenge-plan.md,
-- "AI").
--
-- SETUP_FIRST_TURN, which SHARP gives every trainer, adds 2 points to any
-- set-up move on the first turn, two times in three, and the scripts take a
-- point or two off an attack that is resisted or is not the strongest.  So
-- a Machop facing a Ralts nearly always opened with Focus Energy.  On
-- IMPROVED and SHARP a set-up loses 10, what the scripts take off a bad
-- move, when attacking at once is better:
--
--   * Focus Energy, on any turn, while the user has an attack that hurts:
--     one critical hit in four in place of one in sixteen is a sixth more
--     damage, which needs seven attacks to pay for the turn;
--   * a one-stage rise of its own Attack or Sp. Atk (Howl, Growth) and a
--     drop of the target's Defense or Sp. Def (Leer, Screech), unless the
--     target falls in fewer turns with it, itself counted.
--
-- Two-stage rises (Swords Dance) and those of two stats (Bulk Up, Calm Mind)
-- last for the player's next Pokemon too, so the scripts judge the first
-- ones.  But the scripts hardly ever say when to stop: Curse gains up to 3
-- points until Defense is at +4 and loses none after, so a Slowpoke whose
-- attacks Exeggcute resists used nothing else until it fell.  So any rise of
-- the user's own stats loses 10 too, while the user has an attack that
-- hurts, when it has had enough of them (SetUps.enough):
--
--   * one of the stats it raises is at +2 or more;
--   * the user is under half its HP;
--   * a move the player's Pokemon has shown would knock it out.
local SetUps = {}

local FOCUS_ENERGY = 47
-- Effect -> the stage it moves: `own` the user's, else the target's.
local STAGES = {
  [10] = { own = true, stat = "attack", by = 1 }, [13] = { own = true, stat = "spAtk", by = 1 },
  [19] = { stat = "defense", by = -1 }, [22] = { stat = "spDef", by = -1 },
  [59] = { stat = "defense", by = -2 }, [62] = { stat = "spDef", by = -2 },
}
local MOST = 6 -- a stage's limit, up and down
-- Effect -> the user's own stats it raises.  Belly Drum is not here: it goes
-- to +6 at once, and the scripts know when.
local RISES = {
  [10] = { "attack" }, [11] = { "defense" }, [12] = { "speed" }, [13] = { "spAtk" }, [14] = { "spDef" },
  [15] = { "accuracy" }, [16] = { "evasion" },
  [50] = { "attack" }, [51] = { "defense" }, [52] = { "speed" }, [53] = { "spAtk" }, [54] = { "spDef" },
  [55] = { "accuracy" }, [56] = { "evasion" },
  [108] = { "evasion" }, -- Minimize
  [109] = { "attack", "defense" }, -- Curse, but a Ghost's
  [156] = { "defense" }, -- Defense Curl
  [206] = { "defense", "spDef" }, -- Cosmic Power
  [208] = { "attack", "defense" }, -- Bulk Up
  [211] = { "spAtk", "spDef" }, -- Calm Mind
  [212] = { "attack", "speed" }, -- Dragon Dance
}
SetUps.RISES = RISES
local CURSE, GHOST = 109, 7

SetUps.BAD = 10
SetUps.ENOUGH = 2 -- the stage at which a stat needs no more
SetUps.stats = { lowered = 0 }

function SetUps.resetStats() SetUps.stats = { lowered = 0 } end

local function hp(b) return tonumber(b and b.mon and b.mon.hp) or 0 end

-- The most the user's attacks take from the target, at the lowest roll.
local function strongest(env, st, user, target)
  local most = 0
  for _, num in ipairs(env.ownAttacks(user)) do most = math.max(most, env.damage(st, user, target, num)) end
  return most
end

-- The same with the stage moved, which is put back.
local function strongestAfter(env, st, user, target, change)
  local b = change.own and user or target
  local before = b.stages
  local stages = {}
  for stat, stage in pairs(before or {}) do stages[stat] = stage end
  stages[change.stat] = math.max(-MOST, math.min(MOST, (tonumber(stages[change.stat]) or 0) + change.by))
  b.stages = stages
  local ok, most = pcall(strongest, env, st, user, target)
  b.stages = before
  if not ok then error(most, 0) end
  return most
end

-- Does the user do better to attack than to use a set-up of this effect?
function SetUps.wasted(env, st, user, target, effect)
  local change = STAGES[effect]
  if not change and effect ~= FOCUS_ENERGY then return false end
  local now = strongest(env, st, user, target)
  if now <= 0 then return false end
  if not change then return true end
  local after = strongestAfter(env, st, user, target, change)
  return 1 + math.ceil(hp(target) / after) >= math.ceil(hp(target) / now)
end

-- Would a move the target has shown knock the user out?
local function falls(env, st, user, target)
  for _, num in ipairs(env.shownMoves(st, target)) do
    if env.damage(st, target, user, num) >= hp(user) then return true end
  end
  return false
end

-- Has the user had enough rises of this effect, and an attack to use?
function SetUps.enough(env, st, user, target, effect)
  local stats = RISES[effect]
  if not stats or (effect == CURSE and (user.type1 == GHOST or user.type2 == GHOST)) then return false end
  if strongest(env, st, user, target) <= 0 then return false end
  if hp(user) * 2 < (tonumber(user.mon.maxHp) or 0) then return true end
  for _, stat in ipairs(stats) do
    if (tonumber(user.stages and user.stages[stat]) or 0) >= SetUps.ENOUGH then return true end
  end
  return falls(env, st, user, target)
end

-- Rescores the enemy's moves (the engine's `scores`, slots 1..4) in place.
function SetUps.apply(env, st, user, target, scores, bad)
  if hp(user) <= 0 or hp(target) <= 0 then return end
  for slot = 1, 4 do
    local num = tonumber(user.mon.moves and user.mon.moves[slot]) or 0
    if num ~= 0 and not (bad and bad[slot]) and (scores[slot] or 0) > 0 then
      local effect = env.effect(num)
      if SetUps.wasted(env, st, user, target, effect) or SetUps.enough(env, st, user, target, effect) then
        scores[slot] = math.max(0, scores[slot] - SetUps.BAD)
        SetUps.stats.lowered = SetUps.stats.lowered + 1
      end
    end
  end
end

-- Wraps the engine's layer step, as src/Weather.lua does, with its `env`.
-- `raisedFor` is a function(st) -> true when this battle plays IMPROVED or
-- SHARP.
function SetUps.install(ModBattle, raisedFor, env)
  if type(ModBattle) ~= "table" or type(ModBattle.applyLayers) ~= "function" then return false end
  if ModBattle._advChallengeSetUps then return true end
  local original = ModBattle.applyLayers
  ModBattle._advChallengeSetUps = true
  ModBattle.applyLayers = function(st, b, target, rng, scores, bad)
    original(st, b, target, rng, scores, bad)
    if type(st) ~= "table" or type(scores) ~= "table" or not raisedFor(st) then return end
    local ok, why = pcall(SetUps.apply, env, st, b, target, scores, bad)
    if not ok then SetUps.lastError = why end
  end
  return true
end

return SetUps
