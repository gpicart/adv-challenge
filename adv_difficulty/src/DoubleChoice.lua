-- A trainer's move and target in a double battle (docs/dev/doubles-ai-plan.md).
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
--   * else the best score, at random among equals, as the game does; an
--     attack gives way to one that scores the same and hurts the other of the
--     two more, as the scripts give nothing for a super effective move.
--
-- On SHARP the two play as a team besides (src/Teamwork.lua): the first to
-- choose is told apart by what it answered this same turn.
--
-- Whoever fights beside the player (STEVEN in Emerald, LANCE in A Tale Across
-- the Sea) chooses in the same way against the two foes, and as a team with
-- the player from IMPROVED up: the player has chosen by then.  It never knows
-- what the foes will do, nor they what the player's side will.
--
-- On Emerald's rules the partner is scored too, by the scripts alone (Skill
-- Swap, a Fire move into Flash Fire), and only counts from 100 up.
--
-- The engine keeps everything else: a locked move, a switch, an item.  When
-- something fails its own choice plays, and DoubleChoice.lastError tells.
local DoubleChoice = {}

-- Bits of a move's target (battle/ai.lua, pret's MOVE_TARGET_*).
local SELF, BOTH = 0x12, 0x08

DoubleChoice.stats = { chosen = 0, changed = 0, finished = 0, aimed = 0 }

function DoubleChoice.resetStats() DoubleChoice.stats = { chosen = 0, changed = 0, finished = 0, aimed = 0 } end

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
-- and `both` for a sure knock-out and `joint` for one with the partner's
-- help; nil for a partner nothing is good for.
local function against(env, st, user, id, target, bad, team)
  local partner = target.side == user.side
  local scores = env.scores(st, user, target, bad, partner)
  if team and not partner then team.adjust(st, user, target, scores) end
  local joint = team and not partner and not scores.ko and team.join(st, user, target, scores, bad) or nil
  local slot = scores.ko or joint or anyOf(env, highest(usable(user, bad), function(s) return scores[s] or 0 end))
  if partner and scores[slot] < 100 then return nil end
  return { id = id, slot = slot, score = scores[slot], scores = scores, ko = scores.ko, both = scores.both,
    joint = joint, target = target }
end

local function options(env, st, id, user, bad, team)
  local out = {}
  for other = 0, 3 do
    local target = other ~= id and st.battlers[other]
    local there = target and not (st.absent and st.absent[other]) and hp(target) > 0
    if there and (target.side ~= user.side or env.scoresPartner(st)) then
      out[#out + 1] = against(env, st, user, other, target, bad, team)
    end
  end
  return out
end

-- The knock-outs of a list of options, the best ones only: `kind` is "ko" or
-- "joint".
local function knockOuts(env, st, user, list, kind)
  local out = {}
  for _, o in ipairs(list) do if o[kind] then out[#out + 1] = o end end
  out = highest(out, function(o) return o.both and 1 or 0 end)
  return highest(out, function(o) return env.danger(st, o.target, user) end)
end

-- The attacks of the user on an option's target that score at least `least`,
-- as options with the `share` of the HP left that they take.
local function attacksOn(env, st, user, option, least)
  local out = {}
  for _, slot in ipairs(usable(user)) do
    local score = option.scores[slot] or 0
    local damage = score >= least and env.damage(st, user, option.target, user.mon.moves[slot]) or 0
    if damage > 0 then
      out[#out + 1] = { id = option.id, slot = slot, score = score, scores = option.scores, target = option.target,
        share = damage / math.max(1, hp(option.target)) }
    end
  end
  return out
end

-- An attack on one of the other side, or an attack on the other one that
-- scores no less and takes more of its HP.  A move that does no damage, one
-- that reaches both and one on its own partner stay as they were.
local function hurtsMore(env, st, user, list, option)
  local num = user.mon.moves[option.slot]
  local damage = env.damage(st, user, option.target, num)
  if damage <= 0 or option.target.side == user.side or has(env.targetByte(num), BOTH) then return option end
  local best, most = option, damage / math.max(1, hp(option.target))
  for _, other in ipairs(list) do
    if other ~= option and other.target.side ~= user.side then
      for _, attack in ipairs(attacksOn(env, st, user, other, option.score)) do
        if attack.share > most then best, most = attack, attack.share end
      end
    end
  end
  if best ~= option then DoubleChoice.stats.aimed = DoubleChoice.stats.aimed + 1 end
  return best
end

-- The option a foe takes, or nil.
function DoubleChoice.pick(env, st, id, user, bad)
  if #usable(user, bad) == 0 then return nil end
  local team = env.team and env.team(st, id)
  local list = options(env, st, id, user, bad, team)
  if team then list = team.leave(st, user, list) end
  for _, kind in ipairs({ "ko", "joint" }) do
    local kos = knockOuts(env, st, user, list, kind)
    if #kos > 0 then
      DoubleChoice.stats.finished = DoubleChoice.stats.finished + 1
      return anyOf(env, kos)
    end
  end
  return hurtsMore(env, st, user, list, anyOf(env, highest(list, function(o) return o.score end)))
end

-- Where the engine wants a move aimed (battle/ai.lua, choose_move_core).
local function aim(st, id, at, byte)
  local first = 1 - id % 2
  if has(byte, BOTH) then return st.absent and st.absent[first] and first + 2 or first end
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

-- Is this a move a foe, or the player's ally, was free to choose?
local function ours(env, st, id, act)
  if type(st) ~= "table" or not st.double or type(st.battlers) ~= "table" then return false end
  if type(act) ~= "table" or act.kind ~= "move" or not act.slot then return false end
  local user = st.battlers[id]
  if not user or not user.mon or user.expLockedMove or user.expMustRecharge then return false end
  if user.side == "enemy" then return not env.brain(st) end
  return env.ally(st, id)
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
local function scorer(Ai, ModBattle, Sides, rng)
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
        userSide = Sides.own(st, user), targetSide = Sides.own(st, target),
        scores = scores, simulatedRNG = simulated, rng = rng })
    end
    if not partner then ModBattle.applyLayers(st, user, target, rng, scores, bad) end
    return scores
  end
end

-- What the partner of `id` answered this turn: { user, num, target }, nil when
-- it has not, or it is no move.  `chosen` is what the player chose.
local function firstOf(st, id, chosen)
  local mate = (id + 2) % 4
  local row = (st._advActs or {})[mate]
  if mate == 0 then row = chosen and { turn = st.turn, act = chosen } end
  local num = row and row.turn == st.turn and row.act.kind == "move" and tonumber(row.act.move)
  local user = num and st.battlers[mate]
  if not user or hp(user) <= 0 or st.absent and st.absent[mate] then return nil end
  return { user = user, num = num, target = row.act.target }
end

local function remember(st, id, act)
  if type(st) ~= "table" or not st.double or type(act) ~= "table" then return end
  st._advActs = st._advActs or {}
  st._advActs[id] = { turn = st.turn, act = act }
end

-- env.team on the engine: src/Teamwork.lua's rules with what the first one is
-- going to do, on SHARP; nil when each plays by itself.  The player's ally
-- (id 2) always plays with the player, whose choice `chosen()` gives.
function DoubleChoice.teams(Teamwork, env, sharpFor, chosen)
  return function(st, id)
    local ally = id == 2
    if not ally and not sharpFor(st) then return nil end
    local first = firstOf(st, id, ally and chosen())
    return {
      adjust = function(s, user, target, scores) Teamwork.adjust(env, s, user, target, scores, first) end,
      join = function(s, user, target, scores, bad) return Teamwork.join(env, s, user, target, scores, bad, first) end,
      leave = function(s, user, list) return Teamwork.leave(env, s, user, list, first) end,
    }
  end
end

-- What the player chose this turn for its own Pokemon beside an ally's.
function DoubleChoice.playerChose()
  local Battle = require("src.core.game3.battle.init")
  return Battle._dblSel and Battle._dblSel.chosen[0]
end

-- What the choice reads, on the engine; `base` is Weather.env's, `team` what
-- DoubleChoice.teams gives, `Sides` src/Sides.lua.
function DoubleChoice.env(Ai, ModBattle, base, team, Sides)
  local Kinds = require("src.core.game3.battle.kinds")
  local BattleProfile = require("src.core.game3.battle.profile")
  local Moves = require("src.core.game3.battle.moves")
  local rng = require("src.core.game3.rng").compat
  return {
    roll = rng,
    team = team,
    scores = scorer(Ai, ModBattle, Sides, rng),
    ally = function(st, id) return Kinds.controllerOf(st, id) == "aiPartner" end,
    limits = base.limits,
    damage = base.damage,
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

-- Wraps the engine's Ai.chooseAction, which the turns of the foes and of the
-- player's ally go through:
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
    if ours(env, st, id, act) and raisedFor(st) then
      local ok, mine = pcall(DoubleChoice.apply, env, st, id, act)
      if ok then act = mine else DoubleChoice.lastError = mine end
    end
    remember(st, id, act)
    return act
  end
  return true
end

return DoubleChoice
