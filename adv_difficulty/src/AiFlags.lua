-- The TRAINER AI levels (docs/dev/challenge-plan.md, "AI"): which of the
-- game's own AI scripts a trainer runs.
--
-- Gen 3 trainers carry a set of AI script flags in the ROM (pret's
-- `gTrainers[].aiFlags`).  Most ordinary trainers only have CHECK_BAD_MOVE:
-- they avoid useless moves, but never look for the knock-out or weigh what
-- a move does.  This module raises the flags at the start of a battle:
--
--   GAME      the ROM's flags, untouched.
--   IMPROVED  CHECK_BAD_MOVE, TRY_TO_FAINT and CHECK_VIABILITY for every
--             trainer: what the ROM gives leaders and the Elite Four.
--   SHARP     IMPROVED plus SETUP_FIRST_TURN.  HARD and ULTRA ask for it,
--             whatever TRAINER AI says.
--
-- Flags are only raised (an OR with the ROM's), never lowered, so a trainer
-- that already has RISKY, PREFER_BATON_PASS or the double battle script
-- keeps it.  The bit of each script differs between the games (Emerald
-- swaps TRY_TO_FAINT and CHECK_VIABILITY), so bits are looked up by name in
-- the game's battle profile.
--
-- Battles that keep the game's own AI at every level: wild battles, link
-- and recorded battles, the Battle Frontier and Battle Tents, the Trainer
-- Hill, the Trainer Tower and e-Reader trainers, secret bases, scripted
-- tutorials (Wally, the old man, the Pokedude) and the first battle.
--
-- Pure Lua: the engine pieces come in as arguments (see install), so the
-- tests run without a ROM.
local AiFlags = {}

AiFlags.LEVELS = { "game", "improved", "sharp" }

-- The scripts each level turns on, by pret's names.
AiFlags.SCRIPTS = {
  game = {},
  improved = { "CHECK_BAD_MOVE", "TRY_TO_FAINT", "CHECK_VIABILITY" },
  sharp = { "CHECK_BAD_MOVE", "TRY_TO_FAINT", "CHECK_VIABILITY", "SETUP_FIRST_TURN" },
}

-- The level that plays: TRAINER AI, except that HARD and ULTRA always play
-- SHARP.  `option` is a function(key) -> value (the mod's settings).
function AiFlags.level(option)
  local difficulty = option("difficulty")
  if difficulty == "hard" or difficulty == "ultra" then return "sharp" end
  local chosen = option("trainerAi")
  if AiFlags.SCRIPTS[chosen] then return chosen end
  return "improved"
end

-- Battle kinds (st.kinds, src/core/game3/battle/kinds.lua) that keep the
-- game's AI.
AiFlags.KEEP_KINDS = {
  "wild", "link", "multi", "unionRoom", "spectate", "recordedLink",
  "trainerTower", "eReader", "battleTower", "secretBase", "frontier", "trainerHill",
  "dome", "palace", "arena", "factory", "pike", "pyramid",
  "safari", "roamer", "pokedude", "oldManTutorial", "firstBattle", "tutorial",
}

-- FireRed's first battle with the rival, in Oak's lab, is a tutorial
-- (pokefirered battle_setup.h RIVAL_BATTLE_TUTORIAL = 2 in the rival flags).
local RIVAL_BATTLE_TUTORIAL = 2

-- Whether this battle's trainer may get raised flags.
function AiFlags.eligible(st)
  if type(st) ~= "table" or st.wild then return false end
  local kinds = st.kinds or {}
  for _, name in ipairs(AiFlags.KEEP_KINDS) do
    if st[name] or kinds[name] then return false end
  end
  if st.facility or st.frontierTrainer then return false end
  if st.earlyRival and math.floor((tonumber(st.rivalFlags) or 0) / RIVAL_BATTLE_TUTORIAL) % 2 == 1 then
    return false
  end
  return true
end

-- a | b on 32-bit flag words, without the bit library (LuaJIT's is signed).
function AiFlags.bitOr(a, b)
  a, b = math.floor(tonumber(a) or 0) % 4294967296, math.floor(tonumber(b) or 0) % 4294967296
  local r, bit = 0, 1
  for _ = 1, 32 do
    if a % 2 == 1 or b % 2 == 1 then r = r + bit end
    a, b, bit = math.floor(a / 2), math.floor(b / 2), bit * 2
  end
  return r
end

-- The flag word for a level in a game: `bitOf(name)` gives 2^bit of a
-- script in this game (BattleProfile.aiBit).
function AiFlags.mask(level, bitOf)
  local mask = 0
  for _, name in ipairs(AiFlags.SCRIPTS[level] or {}) do mask = AiFlags.bitOr(mask, bitOf(name)) end
  return mask
end

-- The battle's flags at the given level (st.aiFlags is the ROM's).
function AiFlags.raise(st, level, bitOf)
  if level == "game" or not AiFlags.eligible(st) then return st.aiFlags end
  return AiFlags.bitOr(st.aiFlags, AiFlags.mask(level, bitOf))
end

-- What the last battles got, for the debug and the AI report.
AiFlags.last = nil

-- Wraps the engine's Ai.battleStart (src/core/game3/battle/ai.lua), which
-- runs once a battle's state, flags included, is built
-- (src/core/game3/battle/init.lua); the move scripts read st.aiFlags from
-- then on (Ai.flagsFor).  No hook reaches the flags, hence the wrap
-- (permission engine_internals).
--   Ai            the engine's AI module
--   BattleProfile src/core/game3/battle/profile.lua
--   option        function(key) -> the mod's option value
-- A second install (the mod loaded again) only swaps the options it reads.
function AiFlags.install(Ai, BattleProfile, option)
  if type(Ai) ~= "table" or type(Ai.battleStart) ~= "function" then return false end
  AiFlags.option = option
  if Ai._advChallengeFlags then return true end
  local battleStart = Ai.battleStart
  Ai._advChallengeFlags = true
  Ai.battleStart = function(st, ...)
    if type(st) == "table" then
      local level = AiFlags.level(AiFlags.option)
      local rom = st.aiFlags
      local profile = BattleProfile.of(st)
      local ok, flags = pcall(AiFlags.raise, st, level, function(name)
        return BattleProfile.aiBit(profile, name)
      end)
      if ok then st.aiFlags = flags end
      AiFlags.last = { level = level, rom = rom, flags = st.aiFlags, trainerId = st.trainerId }
    end
    return battleStart(st, ...)
  end
  return true
end

return AiFlags
