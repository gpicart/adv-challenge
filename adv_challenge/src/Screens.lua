-- SHARP's screens and stat drops by moves (docs/dev/challenge-plan.md,
-- "AI", PR 4).
--
-- The game's scripts judge Reflect, Light Screen and the stat drops by the
-- TARGET's types (pret's PhysicalTypeList / SpecialTypeList), not by the
-- moves: Reflect against a Psychic type that only ever used Psychic, Leer
-- with nothing physical to follow it.  With Advance Moves' split on a type
-- says even less.  On SHARP (and so on HARD and ULTRA) a move from the list
-- below scores 0 when the moves say it can't help:
--
--   * Reflect, Attack drops: the player's Pokemon has nothing physical;
--   * Light Screen, Sp. Atk drops: nothing special;
--   * Defense drops: the enemy itself has no physical attack;
--   * Sp. Def drops: the enemy itself has no special attack;
--   * Tickle: both of the first and third.
--
-- What the AI knows of the player's Pokemon is what the switches read
-- (src/Switches.lua): the moves it used this battle, and one move of each
-- of its types.  That move's category is the type's when the split is off,
-- else the one of its higher attack stat.
--
-- Categories are read at battle time through env.category (Advance Moves'
-- when it is there, so new moves, types and categories count too).
local Screens = {}

local E = {
  REFLECT = 65, LIGHT_SCREEN = 35,
  ATTACK_DOWN = 18, ATTACK_DOWN_2 = 58,
  SPECIAL_ATTACK_DOWN = 21, SPECIAL_ATTACK_DOWN_2 = 61,
  DEFENSE_DOWN = 19, DEFENSE_DOWN_2 = 59,
  SPECIAL_DEFENSE_DOWN = 22, SPECIAL_DEFENSE_DOWN_2 = 62,
  TICKLE = 205,
}
Screens.EFFECT = E

-- What each effect needs: { who = "player" | "enemy", cat = category }.
-- A list means any one of them is enough.
Screens.NEEDS = {
  [E.REFLECT] = { { who = "player", cat = "physical" } },
  [E.ATTACK_DOWN] = { { who = "player", cat = "physical" } },
  [E.ATTACK_DOWN_2] = { { who = "player", cat = "physical" } },
  [E.LIGHT_SCREEN] = { { who = "player", cat = "special" } },
  [E.SPECIAL_ATTACK_DOWN] = { { who = "player", cat = "special" } },
  [E.SPECIAL_ATTACK_DOWN_2] = { { who = "player", cat = "special" } },
  [E.DEFENSE_DOWN] = { { who = "enemy", cat = "physical" } },
  [E.DEFENSE_DOWN_2] = { { who = "enemy", cat = "physical" } },
  [E.SPECIAL_DEFENSE_DOWN] = { { who = "enemy", cat = "special" } },
  [E.SPECIAL_DEFENSE_DOWN_2] = { { who = "enemy", cat = "special" } },
  [E.TICKLE] = { { who = "player", cat = "physical" }, { who = "enemy", cat = "physical" } },
}

Screens.stats = { zeroed = 0 }

function Screens.resetStats() Screens.stats = { zeroed = 0 } end

local function num(ref) return tonumber(ref) or 0 end

local function stat(mon, a, b)
  return tonumber(mon and (mon[a] or mon[b])) or 0
end

-- The categories the player's Pokemon is known to hit with:
-- { physical = bool, special = bool }.
function Screens.playerCats(env, st, p)
  local cats = {}
  for _, mv in ipairs(env.threatMoves(st, p)) do
    local cat
    if type(mv) == "table" then
      if env.splitOn() then
        local mon = p.mon
        cat = stat(mon, "attack", "atk") >= stat(mon, "spAtk", "spa") and "physical" or "special"
      else
        cat = env.isPhysical(mv.type) and "physical" or "special"
      end
    else
      cat = env.category(mv)
    end
    if cat then cats[cat] = true end
  end
  return cats
end

-- The categories of the enemy's own attacks with PP left.
function Screens.enemyCats(env, b)
  local cats = {}
  for i = 1, 4 do
    local mv = b.mon and b.mon.moves and b.mon.moves[i]
    local pp = b.mon and b.mon.pp and tonumber(b.mon.pp[i])
    if num(mv) ~= 0 and (pp == nil or pp > 0) then
      local cat = env.category(num(mv))
      if cat then cats[cat] = true end
    end
  end
  return cats
end

-- True when the move with this effect can't help, given what each side has.
function Screens.useless(effect, playerCats, enemyCats)
  local needs = Screens.NEEDS[effect]
  if not needs then return false end
  for _, need in ipairs(needs) do
    local cats = need.who == "player" and playerCats or enemyCats
    if cats[need.cat] then return false end
  end
  return true
end

-- Rescores the enemy's moves (the engine's `scores`, slots 1..4) in place.
function Screens.apply(env, st, b, scores, bad)
  local p = st.player
  if st.double or not p or not p.mon or not b or not b.mon then return end
  local playerCats, enemyCats
  for slot = 1, 4 do
    local mv = num(b.mon.moves and b.mon.moves[slot])
    if mv ~= 0 and not (bad and bad[slot]) and (scores[slot] or 0) > 0 then
      local effect = env.effect(mv)
      if Screens.NEEDS[effect] then
        playerCats = playerCats or Screens.playerCats(env, st, p)
        enemyCats = enemyCats or Screens.enemyCats(env, b)
        if Screens.useless(effect, playerCats, enemyCats) then
          scores[slot] = 0
          Screens.stats.zeroed = Screens.stats.zeroed + 1
        end
      end
    end
  end
end

-- The engine pieces: `category(moveNum)` -> "physical" | "special" |
-- "status" and `splitOn()` come from main.lua (Advance Moves or the type).
function Screens.env(category, splitOn, threatMoves)
  local Moves = require("src.core.game3.battle.moves")
  local Types = require("src.core.game3.battle.types")
  return {
    category = category,
    splitOn = splitOn,
    threatMoves = threatMoves,
    isPhysical = function(t) return Types.isPhysical(t) end,
    effect = function(mv)
      local ok, m = pcall(Moves.get, mv)
      return ok and m and tonumber(m.effect) or 0
    end,
  }
end

-- Wraps the engine's layer step (src/core/game3/battle/mod_registries.lua
-- ModBattle.applyLayers, called for every enemy move choice after the
-- scripts): no hook reaches the scores, hence the patch.
function Screens.install(ModBattle, sharpFor, env)
  if type(ModBattle) ~= "table" or type(ModBattle.applyLayers) ~= "function" then return false end
  Screens.sharpFor, Screens.envNow = sharpFor, env
  if ModBattle._advChallengeScreens then return true end
  local original = ModBattle.applyLayers
  ModBattle._advChallengeScreens = true
  ModBattle.applyLayers = function(st, b, target, rng, scores, bad)
    original(st, b, target, rng, scores, bad)
    if type(st) ~= "table" or type(scores) ~= "table" or not Screens.sharpFor(st) then return end
    pcall(Screens.apply, Screens.envNow, st, b, scores, bad)
  end
  return true
end

return Screens
