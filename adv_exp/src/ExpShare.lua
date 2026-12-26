-- EXP SHARE (plan PR 13): who a battle pays.
--
--   GAME     the game's own: the fighters split it, the held Exp. Share.
--   GEN 6    every living Pokemon of the party: those that fought get the
--            whole amount each, the rest half, with one line for all of
--            the rest.  The held Exp. Share does nothing.
--   GEN 6 REDUCED  the same, with a quarter for the rest.
--
-- Where: src/core/game3/battle/experience.lua `Experience.awardFoe`.  With
-- GEN 6 or GEN 6 REDUCED it is called once for each Pokemon, as if that one had
-- fought alone, so the amount, the boosts, the EVs, the levels and the
-- `exp.gain` hook are the engine's; the rest's half or quarter is taken in
-- `exp.gain` (ExpShare.fraction).  The rest's line goes in where
-- src/core/game3/battle/exp_seq.lua lines the messages up.  Both wrapped
-- once (permission engine_internals).
local ExpShare = {}

-- What a Pokemon that did not fight gets of a lone fighter's amount.
ExpShare.REST = { gen6 = 1 / 2, reduced = 1 / 4 }
ExpShare.REST_LINE = "The rest of your team gained\nEXP. Points!\\p"
ExpShare.PARTY_SIZE = 6

-- The fraction of the Pokemon being paid now (nil: all of it).
local paying = nil
function ExpShare.fraction() return paying end

-- Who is paid, in order: the fighters, then the rest, as lists of party
-- slots.  `fought` is a set of slots, `canEarn(mon)` leaves out the fainted
-- and the Eggs, `own` is the last slot that is the player's (a partner's
-- Pokemon stand after it).
function ExpShare.plan(party, fought, canEarn, own)
  local fighters, rest = {}, {}
  for slot = 1, ExpShare.PARTY_SIZE do
    local mon = party[slot]
    if mon and canEarn(mon) then
      if fought[slot] then
        fighters[#fighters + 1] = slot
      elseif slot <= (own or ExpShare.PARTY_SIZE) then
        rest[#rest + 1] = slot
      end
    end
  end
  return fighters, rest
end

-- The set of slots that fought `foe`, read as awardFoe reads it.
function ExpShare.fought(st, foe, slots)
  local set = {}
  if slots then
    for _, slot in ipairs(slots) do set[slot] = true end
  elseif foe.participants and next(foe.participants) then
    for slot in pairs(foe.participants) do set[slot] = true end
  elseif st.player then
    set[st.player.partyIndex or 1] = true
  end
  return set
end

-- The first of the rest that gained something, and how many awards come
-- before it; nil when none did.
function ExpShare.firstRest(awards)
  for i, entry in ipairs(awards or {}) do
    if entry.advChallengeRest and entry.result and (entry.result.gained or 0) > 0 then return i end
  end
  return nil
end

-- ------------------------------------------------------------ the engine

-- Runs fn() with `fraction` as the one being paid; an error leaves no
-- fraction behind.
local function withFraction(fraction, fn)
  paying = fraction
  local ok, result = pcall(fn)
  paying = nil
  if not ok then error(result, 0) end
  return result
end

-- The held Exp. Share reads as no effect while `masked()`.  The effect's
-- parameter goes through: the battle reads it for every held item.
function ExpShare.maskHeldShare(HeldItems, masked)
  local effectOf = HeldItems.effectOf
  HeldItems.effectOf = function(...)
    local effect, parameter = effectOf(...)
    if masked() and effect == HeldItems.HOLD.EXP_SHARE then return 0, 0 end
    return effect, parameter
  end
end

local function canEarn(mon)
  local Pokemon = require("src.core.game3.pokemon")
  return (tonumber(mon.hp) or 0) > 0 and not Pokemon.isEgg(mon)
end

-- One award for the whole party: awardFoe's list, the fighters first.
local function payParty(payOne, st, foe, slots, rest)
  local out = {}
  local function pay(slot, fraction)
    for _, entry in ipairs(withFraction(fraction, function() return payOne(slot) end)) do
      if fraction then entry.announce, entry.advChallengeRest = false, true end
      out[#out + 1] = entry
    end
  end
  local fighters, bench = ExpShare.plan(st.playerParty or {}, ExpShare.fought(st, foe, slots),
    canEarn, st.playerHalf)
  for _, slot in ipairs(fighters) do pay(slot, nil) end
  for _, slot in ipairs(bench) do pay(slot, rest) end
  return out
end

local function shareAward(Experience, HeldItems, mode)
  local awardFoe, masked = Experience.awardFoe, false
  ExpShare.maskHeldShare(HeldItems, function() return masked end)
  Experience.awardFoe = function(st, foe, opts)
    local rest = ExpShare.REST[mode()]
    if not rest or not st or not foe then return awardFoe(st, foe, opts) end
    local function payOne(slot)
      local one = {}
      for key, value in pairs(opts or {}) do one[key] = value end
      one.partyIndices = { slot }
      return awardFoe(st, foe, one)
    end
    masked = true
    local ok, out = pcall(payParty, payOne, st, foe, opts and opts.partyIndices, rest)
    masked = false
    if not ok then error(out, 0) end
    return out
  end
end

-- The rest's line, before the first of the rest: the messages of the
-- awards before it are lined up alone first, to know how many there are.
local function sayRest(ExpSeq)
  local begin = ExpSeq.begin
  ExpSeq.begin = function(awards, pushMsg, thenMsgs, opts)
    local first = ExpShare.firstRest(awards)
    if not first then return begin(awards, pushMsg, thenMsgs, opts) end
    local before = {}
    for i = 1, first - 1 do before[i] = awards[i] end
    local at = begin(before, pushMsg, {}, opts) and #ExpSeq._steps or 0
    begin(awards, pushMsg, thenMsgs, opts)
    ExpSeq._steps = ExpSeq._steps or {}
    table.insert(ExpSeq._steps, at + 1, { kind = "msg", data = { text = ExpShare.REST_LINE } })
    return true
  end
end

-- Wraps the engine once.  `mode()` reads EXP SHARE.
function ExpShare.install(mode)
  local Experience = require("src.core.game3.battle.experience")
  if Experience._advChallengeShare then return false end
  Experience._advChallengeShare = true
  shareAward(Experience, require("src.core.game3.battle.held_items"), mode)
  sayRest(require("src.core.game3.battle.exp_seq"))
  return true
end

return ExpShare
