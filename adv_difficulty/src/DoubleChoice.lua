-- A foe's move and target in a double battle (docs/dev/doubles-ai-plan.md).
--
-- The game chooses with its scripts alone: Emerald the best score over the
-- other three, the other games a random one of the player's two and then the
-- move for it.  The rules of this mod hang on ModBattle.applyLayers, which
-- Emerald never calls in doubles.  On IMPROVED and SHARP each foe scores its
-- moves against each of the player's Pokemon, with the game's scripts and
-- then the rules, and takes:
--
--   * a sure knock-out (src/Finish.lua) before anything else: one that takes
--     both, then the one on the Pokemon that would hurt it most;
--   * else the best score, at random among equals, as the game does.
--
-- On Emerald's rules the partner is scored too, by the scripts alone (Skill
-- Swap, a Fire move into Flash Fire), and only counts from 100 up.
--
-- The engine keeps everything else: a locked move, a switch, an item.  When
-- something fails its own choice plays, and DoubleChoice.lastError tells.
local DoubleChoice = {}

-- Bits of a move's target (battle/ai.lua, pret's MOVE_TARGET_*).
local SELF, BOTH = 0x12, 0x08

DoubleChoice.stats = { chosen = 0, changed = 0, finished = 0 }

function DoubleChoice.resetStats() DoubleChoice.stats = { chosen = 0, changed = 0, finished = 0 } end

local function hp(b) return tonumber(b and b.mon and b.mon.hp) or 0 end

local function has(byte, bits)
  while byte > 0 and bits > 0 do
    if byte % 2 == 1 and bits % 2 == 1 then return true end
    byte, bits = math.floor(byte / 2), math.floor(bits / 2)
  end
  return false
end

-- Of a list, those with the highest value(item), when there is any.
local function highest(list, value)
  local out, top = {}, nil
  for _, item in ipairs(list) do
    local v = value(item)
    if not top or v > top then out, top = {}, v end
    if v == top then out[#out + 1] = item end
  end
  return out
end

local function anyOf(env, list) return list[env.roll(1, #list)] end

-- The slots it may use now.
local function usable(user, bad)
  local out = {}
  for slot = 1, 4 do
    if (tonumber(user.mon.moves[slot]) or 0) ~= 0 and not (bad and bad[slot]) then out[#out + 1] = slot end
  end
  return out
end

-- The best move against one battler: { id, slot, score, scores }, with `ko`
-- and `both` for a sure knock-out; nil for a partner nothing is good for.
local function against(env, st, user, id, target, bad)
  local partner = target.side == user.side
  local scores = env.scores(st, user, target, bad, partner)
  local slot = scores.ko or anyOf(env, highest(usable(user, bad), function(s) return scores[s] or 0 end))
  if partner and scores[slot] < 100 then return nil end
  return { id = id, slot = slot, score = scores[slot], scores = scores, ko = scores.ko, both = scores.both,
    target = target }
end

local function options(env, st, id, user, bad)
  local out = {}
  for other = 0, 3 do
    local target = other ~= id and st.battlers[other]
    local there = target and not (st.absent and st.absent[other]) and hp(target) > 0
    if there and (target.side ~= user.side or env.scoresPartner(st)) then
      out[#out + 1] = against(env, st, user, other, target, bad)
    end
  end
  return out
end

-- The knock-outs of a list of options, the best ones only.
local function knockOuts(env, st, user, list)
  local out = {}
  for _, o in ipairs(list) do if o.ko then out[#out + 1] = o end end
  out = highest(out, function(o) return o.both and 1 or 0 end)
  return highest(out, function(o) return env.danger(st, o.target, user) end)
end

-- The option a foe takes, or nil.
function DoubleChoice.pick(env, st, id, user, bad)
  if #usable(user, bad) == 0 then return nil end
  local list = options(env, st, id, user, bad)
  local kos = knockOuts(env, st, user, list)
  if #kos > 0 then
    DoubleChoice.stats.finished = DoubleChoice.stats.finished + 1
    return anyOf(env, kos)
  end
  return anyOf(env, highest(list, function(o) return o.score end))
end

-- Where the engine wants a move aimed (battle/ai.lua, choose_move_core).
local function aim(st, id, at, byte)
  if has(byte, BOTH) then return st.absent and st.absent[0] and 2 or 0 end
  return has(byte, SELF) and id or at
end

-- The action with our move and target in place of the game's.
function DoubleChoice.apply(env, st, id, act)
  local user = st.battlers[id]
  local pick = DoubleChoice.pick(env, st, id, user, env.limits(user))
  if not pick then return act end
  local move = user.mon.moves[pick.slot]
  local target = aim(st, id, pick.id, env.targetByte(move))
  local stats = DoubleChoice.stats
  stats.chosen = stats.chosen + 1
  if act.slot ~= pick.slot or act.target ~= target then stats.changed = stats.changed + 1 end
  local out = {}
  for key, value in pairs(act) do out[key] = value end
  out.move, out.slot, out.target, out.scores = move, pick.slot, target, pick.scores
  return out
end

-- Is this a move the foe was free to choose?
local function ours(env, st, id, act)
  if type(st) ~= "table" or not st.double or type(st.battlers) ~= "table" then return false end
  if type(act) ~= "table" or act.kind ~= "move" or not act.slot then return false end
  local user = st.battlers[id]
  if not user or not user.mon or user.side ~= "enemy" or user.expLockedMove or user.expMustRecharge then
    return false
  end
  return not env.brain(st)
end

-- The game's scripts over the four moves, as the engine's run_scripts does.
local function runScripts(AiVm, pack, flags, opts)
  local bit = 1
  while flags > 0 do
    local script = flags % 2 == 1 and pack.table[bit]
    for slot = 1, script and pack.scripts[script] and 4 or 0 do
      opts.movesetIndex = slot
      AiVm.run(AiVm.new(opts), script)
    end
    flags, bit = math.floor(flags / 2), bit + 1
  end
end

-- env.scores on the engine: the scripts, then the rules (not for a partner).
local function scorer(Ai, ModBattle, rng)
  local AiVm = require("src.core.game3.battle.ai_vm")
  return function(st, user, target, bad, partner)
    local scores, simulated = {}, {}
    for slot = 1, 4 do
      scores[slot] = bad and bad[slot] and 0 or 100
      simulated[slot] = 100 - rng(0, 15)
    end
    local flags = Ai.flagsFor(st)
    if flags ~= 0 then
      runScripts(AiVm, Ai.loadPack(), flags, { pack = Ai.loadPack(), st = st, user = user, target = target,
        userSide = st.enemySide, targetSide = partner and st.enemySide or st.playerSide,
        scores = scores, simulatedRNG = simulated, rng = rng })
    end
    if not partner then ModBattle.applyLayers(st, user, target, rng, scores, bad) end
    return scores
  end
end

-- What the choice reads, on the engine; `base` is Weather.env's.
function DoubleChoice.env(Ai, ModBattle, base)
  local BattleProfile = require("src.core.game3.battle.profile")
  local Moves = require("src.core.game3.battle.moves")
  local rng = require("src.core.game3.rng").compat
  return {
    roll = rng,
    scores = scorer(Ai, ModBattle, rng),
    limits = base.limits,
    targetByte = function(num) return tonumber(Moves.get(num).target) or 0 end,
    scoresPartner = function(st) return BattleProfile.rule(st, "aiDoubles") == "per_target" end,
    -- Another mod's trainer who chooses by itself.
    brain = function(st)
      local record = ModBattle.aiClassFor(st)
      return record ~= nil and record.kind == "brain"
    end,
    -- What the Pokemon would take from the user at its best.
    danger = function(st, foe, user)
      local most = 0
      for _, move in ipairs(base.threatMoves(st, foe)) do
        most = math.max(most, base.damage(st, foe, user, move))
      end
      return most
    end,
  }
end

-- Wraps the engine's Ai.chooseAction, which every foe's turn goes through:
-- no hook reaches the target, hence the patch (permission engine_internals).
-- `raisedFor` is a function(st) -> true when this battle plays IMPROVED or
-- SHARP.
function DoubleChoice.install(Ai, raisedFor, env)
  if type(Ai) ~= "table" or type(Ai.chooseAction) ~= "function" then return false end
  if Ai._advChallengeDoubles then return true end
  local original = Ai.chooseAction
  Ai._advChallengeDoubles = true
  Ai.chooseAction = function(st, id, opts)
    local act = original(st, id, opts)
    if not ours(env, st, id, act) or not raisedFor(st) then return act end
    local ok, mine = pcall(DoubleChoice.apply, env, st, id, act)
    if ok then return mine end
    DoubleChoice.lastError = mine
    return act
  end
  return true
end

return DoubleChoice
