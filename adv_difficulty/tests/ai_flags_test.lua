-- TRAINER AI's script flags (src/AiFlags.lua) against the engine's own AI
-- bits and Ai.battleStart (.upstream/src/core/game3/battle/): run from the
-- repository's root with luajit adv_difficulty/tests/ai_flags_test.lua.
local ENGINE = os.getenv("ENGINE") or ".upstream"
package.path = "./?.lua;" .. ENGINE .. "/?.lua;" .. ENGINE .. "/?/init.lua;" .. package.path
local AiFlags = require("adv_difficulty.src.AiFlags")
local BattleProfile = require("src.core.game3.battle.profile")
local EngineAi = require("src.core.game3.battle.ai")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- The two bit layouts: FireRed/LeafGreen/Ruby/Sapphire and Emerald.
local FRLG = BattleProfile.DEFAULTS
local EMERALD = { gameId = "emerald", aiFlagBits = require("src.core.game3.profiles.emerald.battle").aiFlagBits }
local function bits(profile) return function(name) return BattleProfile.aiBit(profile, name) end end

-- Levels and the difficulty's pull.
local function options(t) return function(key) return t[key] end end
check(AiFlags.level(options({ trainerAi = "game", difficulty = "normal" })) == "game", "GAME on NORMAL")
check(AiFlags.level(options({ trainerAi = "improved", difficulty = "normal" })) == "improved", "IMPROVED")
check(AiFlags.level(options({ trainerAi = "sharp", difficulty = "normal" })) == "sharp", "SHARP")
check(AiFlags.level(options({ trainerAi = "game", difficulty = "hard" })) == "sharp", "HARD plays SHARP")
check(AiFlags.level(options({ trainerAi = "improved", difficulty = "ultra" })) == "sharp", "ULTRA plays SHARP")
check(AiFlags.level(options({ trainerAi = "bogus", difficulty = "normal" })) == "improved", "unknown -> IMPROVED")

-- Masks: 1|2|4 in both layouts (the two middle bits swap names), +8 for SHARP.
check(AiFlags.mask("improved", bits(FRLG)) == 7, "IMPROVED mask FRLG = 7")
check(AiFlags.mask("improved", bits(EMERALD)) == 7, "IMPROVED mask Emerald = 7")
check(AiFlags.mask("sharp", bits(EMERALD)) == 15, "SHARP mask = 15")
check(AiFlags.mask("game", bits(FRLG)) == 0, "GAME mask = 0")
check(BattleProfile.aiBit(EMERALD, "TRY_TO_FAINT") == 2 and BattleProfile.aiBit(FRLG, "TRY_TO_FAINT") == 4,
  "TRY_TO_FAINT bit differs: Emerald 2, FireRed 4")

-- Raised, never lowered: RISKY (16) and DOUBLE_BATTLE (128) stay.
local function trainer(t) t.kinds = t.kinds or { trainer = true }; return t end
check(AiFlags.raise(trainer({ aiFlags = 1 }), "improved", bits(FRLG)) == 7, "1 -> 7")
check(AiFlags.raise(trainer({ aiFlags = 16 + 128 }), "sharp", bits(FRLG)) == 16 + 128 + 15, "RISKY kept")
check(AiFlags.raise(trainer({ aiFlags = 7 }), "improved", bits(FRLG)) == 7, "a leader stays 7")
check(AiFlags.raise(trainer({ aiFlags = 1 }), "game", bits(FRLG)) == 1, "GAME leaves the ROM's")
check(AiFlags.raise(trainer({ aiFlags = 0x80000000 + 1 }), "improved", bits(FRLG)) == 0x80000000 + 7,
  "bit 31 survives the OR")

-- Battles that keep the game's AI.
local kept = {
  { wild = true }, { link = true }, { trainerTower = true }, { eReader = true }, { battleTower = true },
  { secretBase = true }, { kinds = { frontier = true } }, { kinds = { trainerHill = true } },
  { kinds = { factory = true } }, { kinds = { firstBattle = "oak" } }, { kinds = { tutorial = "wally" } },
  { pokedude = true }, { oldManTutorial = true }, { facility = {} }, { frontierTrainer = true },
  { kinds = { recordedLink = true } }, { earlyRival = true, rivalFlags = 3 },
}
for i, t in ipairs(kept) do
  t.aiFlags = 1
  check(AiFlags.raise(t, "sharp", bits(FRLG)) == 1, "kept battle " .. i)
end
check(AiFlags.eligible(trainer({ earlyRival = true, rivalFlags = 1 })), "an early rival without the tutorial bit")
check(AiFlags.eligible(trainer({ kinds = { trainer = true, twoOpponents = true } })), "two trainers at once")

-- The wrap on the engine's own module.
check(type(EngineAi.battleStart) == "function", "engine Ai.battleStart exists")
local seen
local fakeAi = { battleStart = function(st) seen = st.aiFlags end }
local level = { trainerAi = "improved", difficulty = "normal" }
local profileOf = { of = function() return EMERALD end, aiBit = BattleProfile.aiBit }
check(AiFlags.install(fakeAi, profileOf, options(level)), "installed")
fakeAi.battleStart(trainer({ aiFlags = 1, trainerId = 12 }))
check(seen == 7, "battle starts with 7, got " .. tostring(seen))
check(AiFlags.last.rom == 1 and AiFlags.last.flags == 7 and AiFlags.last.level == "improved", "last battle noted")
level.difficulty = "hard"
fakeAi.battleStart(trainer({ aiFlags = 1 }))
check(seen == 15, "HARD: 15, got " .. tostring(seen))
fakeAi.battleStart({ aiFlags = 0, wild = true })
check(seen == 0, "wild battle untouched")
local first = fakeAi.battleStart
check(AiFlags.install(fakeAi, profileOf, options({ trainerAi = "game", difficulty = "normal" })), "second install")
check(fakeAi.battleStart == first, "no second wrap")
fakeAi.battleStart(trainer({ aiFlags = 1 }))
check(seen == 1, "second install's options read: GAME")

-- The first-turn count (src/TurnCount.lua) on the engine's own command.
local TurnCount = require("adv_difficulty.src.TurnCount")
local AiCmds = require("src.core.game3.battle.ai_cmds")
check(TurnCount.install(AiCmds), "turn count fix installed")
check(TurnCount.install(AiCmds), "a second install is harmless")
local function turnCount(st)
  local vm = { st = st, ip = 1, funcResult = nil }
  AiCmds.CMD.get_turn_count(vm, { op = "get_turn_count" })
  return vm.funcResult
end
check(turnCount({ turn = 1 }) == 0, "single battle, first turn reads 0")
check(turnCount({ turn = 4 }) == 3, "single battle, fourth turn reads 3")
check(turnCount({ turn = 0, double = true }) == 0, "double battle, first turn reads 0 as it was")
check(turnCount({ turn = 2, double = true }) == 2, "double battle untouched")
check(turnCount({ turn = 0 }) == 0, "never below 0")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
