-- SHARP's switches (docs/dev/challenge-plan.md, "AI", PR 3).
--
-- The game's own switch code (src/core/game3/battle/ai_switch.lua, pret's
-- battle_ai_switch_items.c) only switches for Perish Song, Wonder Guard,
-- an ability that absorbs the last hit, Natural Cure, or a type that the
-- last hit did nothing or little to, each on a dice roll.  It never leaves a
-- Pokemon that is about to be knocked out or that can't hurt the foe.  Its
-- pick after a knock-out (GetMostSuitableMonToSwitchInto) reads only types:
-- the foe's types against the bench's, then any move of the bench that is
-- super effective, else the bench move with the best type match, every move
-- counted as power 2.
--
-- On SHARP (and so on HARD and ULTRA) this module adds:
--
--   * THREAT: the player's Pokemon is faster and one of its moves knocks
--     the enemy out at the lowest roll: switch to a bench Pokemon that takes
--     under half its HP from it.
--   * NO TOUCH: every attack of the enemy does a quarter of the player's HP
--     or less: switch to a bench Pokemon that does twice as much, at least a
--     third, and takes under half its HP.
--   * STUCK: no attack it can use now does a twentieth of the player's HP
--     (the types, an ability, or a Choice Band's lock on the wrong move):
--     switch to a bench Pokemon that takes a quarter and is not knocked out
--     on its way in.
--   * REPLACEMENT: after a knock-out (and when the game's own rules switch
--     without naming whom), the bench Pokemon with the best trade: the share
--     of the player's HP it takes minus the share of its own HP it loses,
--     with a sure knock-out from a faster Pokemon first.
--
-- What the AI knows of the player's Pokemon: its types (a power-80 move of
-- each, as the game's own pick reads types) and the moves it has used this
-- battle.  Never its unused moves.
--
-- Guards: it finishes first (no switch when the enemy is at least as fast
-- and can knock the player out), a Pokemon that came in stays a turn, at
-- most two switches against each of the player's Pokemon, never when
-- trapped.
--
-- The engine pieces come in through `env` (see Switches.env), so the
-- tests can hand stand-ins.
local Switches = {}

-- src/Heals.lua, beside this file (main.lua sets it too).
do
  local name = (...)
  local ok, Heals = pcall(require, type(name) == "string" and (name:gsub("Switches$", "Heals")) or "")
  Switches.Heals = ok and Heals or nil
end

Switches.STAB_POWER = 80
Switches.MAX_PER_FOE = 2
Switches.STUCK = 20

function Switches.resetStats()
  Switches.stats = { threat = 0, notouch = 0, stuck = 0, replaced = 0, changed = 0 }
end
Switches.resetStats()

-- Abilities by Gen 3 id (a battler holds the id or the name).
local ABILITY_NAMES = { [23] = "SHADOW_TAG", [26] = "LEVITATE", [42] = "MAGNET_PULL", [71] = "ARENA_TRAP" }
local STEEL, FLYING = 8, 2

-- The engine modules the rules read.
function Switches.env()
  return {
    State = require("src.core.game3.battle.state"),
    Damage = require("src.core.game3.battle.damage"),
    Moves = require("src.core.game3.battle.moves"),
    Engine = require("src.core.game3.battle.engine"),
    AiSwitch = require("src.core.game3.battle.ai_switch"),
    field = Switches.Field and Switches.Field.env(),
    -- The slots a battler may not use now (no PP, a Choice Band's lock,
    -- Taunt, Disable...): { [slot] = true }.
    limits = function(b, adapter)
      return require("src.core.game3.battle.engine").moveLimitations(b, adapter)
    end,
    -- The running battle's adapter (weather, abilities), when there is one.
    adapter = function()
      local Battle = package.loaded["src.core.game3.battle.init"]
      return Battle and Battle._adapter or nil
    end,
  }
end

local function hp(b) return tonumber(b and b.mon and b.mon.hp) or 0 end

local function moveRow(env, num)
  local ok, m = pcall(env.Moves.get, num)
  return ok and m or nil
end

-- Damage at the lowest (high = false) or highest roll, no critical hit, with
-- the weather, the screens and the abilities that stop it (src/Field.lua).
-- `move` is a move id, or { power, type } for an assumed move.
function Switches.damage(env, st, attacker, defender, move, high)
  local num, opts = move, {
    forceCrit = false, forceRoll = high and 100 or 85, st = st, adapter = env.adapter and env.adapter(),
    rng = function(lo, hi) if high then return hi or lo end return lo end,
  }
  local row = move
  if type(move) == "table" then
    num = 33 -- TACKLE: power and type come from opts
    opts.power, opts.moveType = move.power, move.type
  else
    row = moveRow(env, move)
    if not row or (tonumber(row.power) or 0) == 0 then return 0 end
  end
  if env.field and opts.adapter then
    local Field, known = Switches.Field, row ~= move and num or nil
    if Field.stopped(env.field, opts.adapter, defender, known, tonumber(row.type)) then return 0 end
    Field.fill(env.field, st, opts.adapter, defender, opts, row)
  end
  local ok, d = pcall(env.Damage.calc, attacker, defender, num, opts)
  return ok and tonumber(d) or 0
end

-- A Pokemon of the battle, by its side and party slot.
local function shownKey(b) return (b.side or "player") .. (b.partyIndex or 1) end

local function noteLast(shown, b)
  local num = b and b.mon and tonumber(b.lastMoveId or b.lastMove) or 0
  if num == 0 then return end
  local row = shown[shownKey(b)] or {}
  shown[shownKey(b)] = row
  row[num] = true
end

-- The moves the battle has shown, by Pokemon, kept on the battle: the
-- player's in a single one, those of all four in a double one.
function Switches.note(st)
  st._advShown = st._advShown or {}
  if not st.double then return noteLast(st._advShown, st.player) end
  for id = 0, 3 do
    if not (st.absent and st.absent[id]) then noteLast(st._advShown, (st.battlers or {})[id]) end
  end
end

-- The moves a Pokemon has used this battle, sorted.
function Switches.shownMoves(st, p)
  local out = {}
  for num in pairs((st._advShown or {})[shownKey(p)] or {}) do out[#out + 1] = num end
  table.sort(out)
  return out
end

-- What the AI fears from the player's Pokemon: the moves it showed and a
-- power-80 move of each of its types.
function Switches.threatMoves(st, p)
  local out = Switches.shownMoves(st, p)
  local seen = {}
  for _, t in ipairs({ p.type1, p.type2 }) do
    if t and not seen[t] then
      seen[t] = true
      out[#out + 1] = { power = Switches.STAB_POWER, type = t }
    end
  end
  return out
end

-- The most a list of moves takes off `defender` at a roll.
local function best(env, st, attacker, defender, moves, high)
  local most = 0
  for _, mv in ipairs(moves) do
    local d = Switches.damage(env, st, attacker, defender, mv, high)
    if d > most then most = d end
  end
  return most
end

function Switches.ownAttacks(b)
  local out = {}
  for i = 1, 4 do
    local num = b.mon and b.mon.moves and tonumber(b.mon.moves[i])
    local pp = b.mon and b.mon.pp and tonumber(b.mon.pp[i])
    if num and num ~= 0 and (pp == nil or pp > 0) then out[#out + 1] = num end
  end
  return out
end
local ownAttacks = Switches.ownAttacks

-- Those the enemy's Pokemon in battle may use this turn.
local function usableAttacks(env, b)
  local ok, bad = pcall(env.limits or ownAttacks, b, env.adapter and env.adapter())
  if not env.limits or not ok or type(bad) ~= "table" then return ownAttacks(b) end
  local out = {}
  for i = 1, 4 do
    local num = tonumber(b.mon.moves and b.mon.moves[i]) or 0
    if num ~= 0 and not bad[i] then out[#out + 1] = num end
  end
  return out
end

-- Who strikes first: the higher number.  Under adv_moves' Trick Room (the
-- battle's advTrickRoom) the slower one does, so the number turns negative.
function Switches.speed(env, st, b)
  local ok, s = pcall(env.Engine.speedOf, b, st, env.adapter and env.adapter())
  s = ok and tonumber(s) or tonumber(b.mon and (b.mon.speed or b.mon.spe)) or 0
  return Switches.twisted(st) and -s or s
end

function Switches.twisted(st) return (tonumber(st and st.advTrickRoom) or 0) > 0 end

local function ability(b)
  local a = b and b.ability
  return ABILITY_NAMES[tonumber(a) or -1] or (type(a) == "string" and a:upper()) or ""
end

local function trapped(e, p)
  if e.expTrapped or e.escapePrevention or (tonumber(e.expTrapTurns) or 0) > 0 or e.expIngrain or e.rooted then
    return true
  end
  local a = ability(p)
  if a == "SHADOW_TAG" then return true end
  if a == "ARENA_TRAP" and e.type1 ~= FLYING and e.type2 ~= FLYING and ability(e) ~= "LEVITATE" then
    return true
  end
  if a == "MAGNET_PULL" and (e.type1 == STEEL or e.type2 == STEEL) then return true end
  return false
end
Switches.trapped = trapped

-- One bench Pokemon against the player's: what it takes and loses, as
-- shares of HP (0..1), and whether it is faster.
function Switches.trade(env, st, mon, slot, p)
  local b = env.State.makeBattler(mon, "enemy", { id = 1, partyIndex = slot, st = st })
  local pHp, mHp = math.max(1, hp(p)), math.max(1, hp(b))
  local takes = math.min(1, best(env, st, b, p, ownAttacks(b), false) / pHp)
  local loses = math.min(1, best(env, st, p, b, Switches.threatMoves(st, p), true) / mHp)
  return takes, loses, Switches.speed(env, st, b) > Switches.speed(env, st, p)
end

local function score(takes, loses, faster)
  if takes >= 1 and faster then return 2 + (1 - loses) end
  return takes - loses
end

-- The bench slots the enemy may send (the engine's own check).
local function bench(env, st, id)
  local out = {}
  for i = 1, 6 do
    if env.AiSwitch.validSlot(st, id, i) then out[#out + 1] = i end
  end
  return out
end

-- The best bench slot by trade, with an optional filter(takes, loses).
function Switches.bestBench(env, st, id, filter)
  local p = st.player
  local bestSlot, bestScore
  for _, i in ipairs(bench(env, st, id)) do
    local takes, loses, faster = Switches.trade(env, st, st.foeParty[i], i, p)
    if not filter or filter(takes, loses, faster) then
      local s = score(takes, loses, faster)
      if not bestScore or s > bestScore then bestSlot, bestScore = i, s end
    end
  end
  return bestSlot
end

-- May SHARP think of a switch this turn?  Returns the battle's memory of
-- its switches and the player's slot, or nil.
local function mayLeave(st, e, p)
  if st.double or not e or not p or not e.mon or not p.mon or hp(e) <= 0 or hp(p) <= 0 then return nil end
  local mem = st._advSwitch or { count = {} }
  st._advSwitch = mem
  if mem.active ~= e.partyIndex then mem.active, mem.since = e.partyIndex, st.turn or 0 end
  if (st.turn or 0) - (mem.since or 0) < 1 then return nil end
  local foe = p.partyIndex or 1
  if (mem.count[foe] or 0) >= Switches.MAX_PER_FOE or trapped(e, p) then return nil end
  return mem, foe
end

-- For a Pokemon that hardly hurts: a clearly better one that takes the hit
-- well; for one that does nothing at all, any that hurts and lives.
local function outOfWeak(env, st, low, high, pHp)
  local slot = Switches.bestBench(env, st, 1, function(takes, loses)
    return loses < 0.5 and takes >= 1 / 3 and takes >= 2 * low / pHp
  end)
  if slot then return slot, "notouch" end
  if high * Switches.STUCK > pHp then return nil end
  return Switches.bestBench(env, st, 1, function(takes, loses) return loses < 1 and takes >= 1 / 4 end), "stuck"
end

local function choose(env, st, e, p)
  local eFaster = Switches.speed(env, st, e) >= Switches.speed(env, st, p)
  local attacks = usableAttacks(env, e)
  local low = best(env, st, e, p, attacks, false)
  if eFaster and low >= hp(p) then return nil end -- finish first
  if not eFaster and best(env, st, p, e, Switches.threatMoves(st, p), false) >= hp(e) then
    return Switches.bestBench(env, st, 1, function(_, loses) return loses < 0.5 end), "threat"
  end
  local high = best(env, st, e, p, attacks, true)
  if high * 4 <= hp(p) then return outOfWeak(env, st, low, high, hp(p)) end
end

-- The switch SHARP makes this turn, or nil: { slot, reason }.
function Switches.decide(env, st)
  local e, p = st.enemy, st.player
  local mem, foe = mayLeave(st, e, p)
  if not mem then return nil end
  local slot, reason = choose(env, st, e, p)
  if not slot then return nil end
  mem.count[foe] = (mem.count[foe] or 0) + 1
  Switches.stats[reason] = Switches.stats[reason] + 1
  return { slot = slot, reason = reason }
end

-- The replacement on SHARP; nil leaves the game's own pick.
function Switches.replacement(env, st, id)
  if st.double or (id % 2) ~= 1 or not st.player or not st.player.mon or hp(st.player) <= 0 then return nil end
  if st.monToSwitchInto and st.monToSwitchInto[id] then return nil end
  return Switches.bestBench(env, st, id)
end

-- What Heals.why reads, on the engine.
function Switches.healEnv(env)
  return {
    damage = function(st, a, d, mv) return Switches.damage(env, st, a, d, mv, false) end,
    speed = function(st, b) return Switches.speed(env, st, b) end,
    limits = function(b) return env.limits(b, env.adapter()) end,
    ownAttacks = Switches.ownAttacks,
    shownMoves = Switches.shownMoves,
    param = function(item)
      local AiItems = env.AiItems or require("src.core.game3.battle.ai_items")
      local e = AiItems.effect(item)
      return e and AiItems.hpParam(e) or 0
    end,
  }
end

-- Installs both on the engine (and SHARP's heal rule, src/Heals.lua):
--   hooks     mod.hooks (battle.enemy_switch_or_item)
--   Engine    src/core/game3/battle/engine.lua (mostSuitableMon, by field)
--   sharpFor  function(st) -> true when this battle plays SHARP
function Switches.install(hooks, Engine, sharpFor, env)
  env = env or Switches.env()
  hooks:wrap("battle.enemy_switch_or_item", function(nextFn, st, ...)
    local sharp = type(st) == "table" and sharpFor(st)
    if not sharp then return nextFn(st, ...) end
    Switches.note(st)
    local Heals = Switches.Heals
    local bag = Heals and Heals.snapshot(st)
    local native = nextFn(st, ...)
    if Heals then
      local okHeal, why = pcall(Heals.why, Switches.healEnv(env), st, native, st.enemy, st.player)
      if okHeal and why then
        Heals.restore(st, bag)
        Heals.stats[why] = Heals.stats[why] + 1
        native = false
      end
    end
    if native then return native end
    local ok, pick = pcall(Switches.decide, env, st)
    if ok and pick then return { kind = "switch", slot = pick.slot } end
    return native
  end)
  if type(Engine) ~= "table" or type(Engine.mostSuitableMon) ~= "function" then return false end
  Switches.sharpFor = sharpFor
  if Engine._advChallengeReplace then return true end
  local original = Engine.mostSuitableMon
  Engine._advChallengeReplace = true
  Engine.mostSuitableMon = function(st, adapter, side)
    local pick = original(st, adapter, side)
    local id = (type(side) == "number") and side or (side == "enemy" and 1) or (type(side) == "table" and side.id)
    if type(st) ~= "table" or id ~= 1 or not Switches.sharpFor(st) then return pick end
    local ok, mine = pcall(Switches.replacement, env, st, id)
    if not ok or not mine then return pick end
    Switches.stats.replaced = Switches.stats.replaced + 1
    if mine ~= pick then Switches.stats.changed = Switches.stats.changed + 1 end
    return mine
  end
  return true
end

return Switches
