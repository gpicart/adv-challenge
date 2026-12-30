-- The trainer AI simulator's driver (docs/dev/challenge-plan.md, "AI"),
-- run by tools/ai_report.sh through tools/driver.sh on the player's own
-- Emerald, FireRed or LeafGreen ROM.  The Gen 3 counterpart of Crystal's
-- AI audit in gpicart/gleaming-crystal-mods, written again on gen1recomp's
-- Gen 3 battle engine.
--
-- Every single battle trainer of the game, with the team the game builds
-- (through the `trainer.party` hook, so an installed mod's teams count),
-- fights a stock player team at the trainer's top level, once per TRAINER
-- AI level.  Every enemy decision is one TSV row: what it did (move,
-- switch, item), the scores the AI scripts gave its moves, the moves that
-- knocked the player's Pokemon out at the lowest damage roll, and what
-- happened to its move (failed, no effect, missed).  One more row per
-- battle ("end") has the result.
--
-- The player's team: six Pokemon of the level's tier (TIERS), with the
-- moves the game gives them at that level, always using the move with the
-- most expected damage (highest roll times accuracy).  No badges, no
-- items.  A battle ends after MAX_TURNS turns: it stalled.
--
-- Every battle seeds the game's random number generator from DRIVER_SEED
-- and the trainer, so the same trainer meets the same rolls at every AI
-- level up to the first decision that differs.
--
-- With AUDIT_DOUBLES=1 it plays the double battles in place of the single
-- ones (tools/ai_doubles.lua); those not played are counted as "skipped".
--
-- Environment:
--   AUDIT_OUT     the TSV (default /tmp/ai_report.tsv)
--   AUDIT_AI      TRAINER AI levels to run, a comma list of game,
--                 improved, sharp (default game,improved,sharp)
--   AUDIT_ONLY    a Lua pattern on the trainer class name (LEADER...)
--   AUDIT_DOUBLES 1: the trainers who fight double battles
--   AUDIT_DIFFICULTY  normal (default), hard or ultra; the last two play SHARP
--   AUDIT_BADGES  how many badges the player has (default 0)
--   AUDIT_FREE    1: as if the player had all the badges of another region
--   AUDIT_TMS     1: the player's Pokemon have the best attacks they can learn
--                 by level, TM, tutor or egg, of four types
--   AUDIT_LIMIT   at most this many trainers (a quick try)
--   AUDIT_TEAM    the player's Pokemon in place of the stock ones, a comma
--                 list; "RHYDON:LIGHTNING_ROD" is one with that ability, which
--                 may be of the later games with Advance Items
--   AUDIT_FOES    one team for every trainer, at level 50, to try a rule: a
--                 comma list of "BLAZIKEN:SPEED_BOOST:PROTECT+BLAZE_KICK"
--                 (the ability may be empty); any trainer then counts for
--                 AUDIT_DOUBLES
--   DRIVER_SEED   the battles' random stream (default 1)
local VERSION = os.getenv("ADV_DRIVER_VERSION") or "emerald"

-- The player's stock team by the trainer's top level.
local TIERS = {
  { 20, { "COMBUSKEN", "MARSHTOMP", "ELECTRIKE", "TAILLOW", "GEODUDE", "SHROOMISH" } },
  { 40, { "BLAZIKEN", "SWAMPERT", "MANECTRIC", "SWELLOW", "GRAVELER", "BRELOOM" } },
  { 999, { "BLAZIKEN", "SWAMPERT", "MANECTRIC", "SWELLOW", "GOLEM", "GARDEVOIR" } },
}
local MAX_TURNS = 100

-- Moves that take two turns or need a state the damage alone does not
-- show: never counted as a knock-out on offer.
local NOT_A_KO = {
  RAZOR_WIND = true, SOLARBEAM = true, SKULL_BASH = true, SKY_ATTACK = true, FLY = true, DIG = true,
  DIVE = true, BOUNCE = true, FOCUS_PUNCH = true, DREAM_EATER = true, FUTURE_SIGHT = true,
  DOOM_DESIRE = true, SNORE = true, SLEEP_TALK = true, BIDE = true,
  COUNTER = true, MIRROR_COAT = true, FALSE_SWIPE = true, SPIT_UP = true,
}

local AI_SLOT, PLAYER_SLOT = 1, 0

local function say(fmt, ...) print("[ai_audit] " .. fmt:format(...)) end

-- ------------------------------------------------------------ set-up

local function untilTrue(U, fn, limit)
  for _ = 1, limit or 3000 do
    if fn() then return true end
    U.wait(1)
  end
  return false
end

-- Boots a new game up to the field; answers its session.
local function startGame(game)
  local U = require("tests.drivers.util")
  local Runtime = require("src.core.game3.runtime")
  if not untilTrue(U, function() return game.phase == "boot" and game.boot end) then
    error("boot not reached")
  end
  game:_handleBootAction({ action = "new_game", name = "MAY", gender = 1 })
  if not untilTrue(U, function() return Runtime.getSession() and game.phase == "field" end) then
    error("field not reached")
  end
  return Runtime.getSession()
end

local function sayMods(loader)
  local installed = {}
  for id, entry in pairs(loader and loader.mods or {}) do
    if type(entry) == "table" and entry.state == "loaded" then installed[#installed + 1] = id end
  end
  table.sort(installed)
  say("mods %s: %s", VERSION, #installed > 0 and table.concat(installed, ", ") or "none")
end

-- The engine's modules, there once the game has booted.
local function engineModules()
  return {
    Battle = require("src.core.game3.battle.init"),
    Commands = require("src.core.game3.battle.commands"),
    Ui = require("src.core.game3.battle.ui"),
    State = require("src.core.game3.battle.state"),
    Damage = require("src.core.game3.battle.damage"),
    Moves = require("src.core.game3.battle.moves"),
    Engine = require("src.core.game3.battle.engine"),
    Ai = require("src.core.game3.battle.ai"),
    Trainers = require("src.core.game3.scripting.trainers"),
    BattleProfile = require("src.core.game3.battle.profile"),
    Pokemon = require("src.core.game3.pokemon"),
    Party = require("src.core.game3.party"),
    PartyView = require("src.core.game3.battle.party_view"),
    Rng = require("src.core.game3.rng"),
    G3 = require("src.mods.Gen3Compat"),
    ModRuntime = require("src.mods.Runtime"),
  }
end

-- What the run was asked for (the header's environment).
local function readConfig()
  local levels = {}
  for level in (os.getenv("AUDIT_AI") or "game,improved,sharp"):gmatch("[%w_]+") do
    levels[#levels + 1] = level
  end
  local only = os.getenv("AUDIT_ONLY")
  return {
    seed = tonumber(os.getenv("DRIVER_SEED") or "") or 1,
    levels = levels,
    only = only ~= "" and only or nil,
    limit = tonumber(os.getenv("AUDIT_LIMIT") or ""),
    doubles = os.getenv("AUDIT_DOUBLES") == "1",
    difficulty = os.getenv("AUDIT_DIFFICULTY") or "normal",
    badges = tonumber(os.getenv("AUDIT_BADGES") or "") or 0,
    free = os.getenv("AUDIT_FREE") == "1", tms = os.getenv("AUDIT_TMS") == "1",
    team = os.getenv("AUDIT_TEAM"),
    foes = os.getenv("AUDIT_FOES") ~= "" and os.getenv("AUDIT_FOES") or nil,
    out = os.getenv("AUDIT_OUT") or "/tmp/ai_report.tsv",
  }
end

-- ------------------------------------------------------------ the battle read

-- The functions that read a battle, over the engine's modules `eng`.
local function newReader(eng)
  local R = {}
  function R.moveName(num) return eng.G3.moveName(num) or tostring(num) end
  function R.speciesName(sp) return eng.G3.speciesName(sp) or tostring(sp) end
  function R.moveRow(num)
    local ok, m = pcall(eng.Moves.get, num)
    return ok and m or nil
  end
  -- The slots a battler may not use now ({ [slot] = true }).
  function R.badSlots(battler)
    local ok, limits = pcall(eng.Engine.moveLimitations, battler, eng.Battle._adapter)
    return ok and type(limits) == "table" and limits or {}
  end
  -- In a double battle a move at both of a side does half to each.
  local function halved(st, defender, m)
    return st.double and tonumber(m.target) == 8 and eng.State.countPresentOnSide(st, defender.side) == 2
  end
  -- `high`: the highest roll, else the lowest.  0 for a move of NOT_A_KO.
  function R.damage(st, attacker, defender, num, high)
    local m = R.moveRow(num)
    if not m or (m.power or 0) == 0 or NOT_A_KO[m.id] then return 0 end
    local ok, d = pcall(eng.Damage.calc, attacker, defender, num, {
      forceCrit = false, forceRoll = high and 100 or 85,
      rng = function(lo, hi) return high and (hi or lo) or lo end,
      adapter = eng.Battle._adapter, st = st, spread = halved(st, defender, m),
    })
    return ok and tonumber(d) or 0
  end
  -- The highest roll times the accuracy.
  function R.expected(st, attacker, defender, num)
    local m = R.moveRow(num)
    local accuracy = m and (m.accuracy or 0) > 0 and math.min(100, m.accuracy) or 100
    return R.damage(st, attacker, defender, num, true) * accuracy / 100
  end
  return R
end

local function hpOf(b) return tonumber(b and b.mon and b.mon.hp) or 0 end
local function maxHpOf(b) return math.max(1, tonumber(b and b.mon and b.mon.maxHp) or 1) end
local function pct(b) return math.floor(100 * hpOf(b) / maxHpOf(b)) end

local function alive(party)
  local n = 0
  for _, m in ipairs(party or {}) do
    if (tonumber(m.hp) or 0) > 0 and not m.isEgg and (tonumber(m.species) or 0) ~= 0 then n = n + 1 end
  end
  return n
end

-- The player's HP lost over the battle, in whole Pokemon.
local function hpLost(party)
  local lost = 0
  for _, m in ipairs(party) do
    local maxHp = math.max(1, tonumber(m.maxHp) or 1)
    lost = lost + (maxHp - math.max(0, tonumber(m.hp) or 0)) / maxHp
  end
  return lost
end

-- The names of a Pokemon's moves.
local function moveNames(R, mon)
  local out = {}
  for i = 1, 4 do
    local num = mon and mon.moves and mon.moves[i]
    if num and num ~= 0 then out[#out + 1] = R.moveName(num) end
  end
  return out
end

-- The moves of the enemy that knock the player's Pokemon out at the
-- lowest roll, as names.
local function koMoves(R, st, enemy, player)
  if not (enemy and player and enemy.mon and player.mon) then return {} end
  local out, bad = {}, R.badSlots(enemy)
  for i = 1, 4 do
    local num = enemy.mon.moves and enemy.mon.moves[i]
    if num and num ~= 0 and not bad[i] and R.damage(st, enemy, player, num, false) >= hpOf(player) then
      out[#out + 1] = R.moveName(num)
    end
  end
  return out
end

-- The player's move: the most expected damage.
local function playerSlot(R, st)
  local p, e = st.player, st.enemy
  local bestSlot, best = 1, -1
  local bad = R.badSlots(p)
  for i = 1, 4 do
    local num = p.mon.moves and p.mon.moves[i]
    if num and num ~= 0 and not bad[i] then
      local d = R.expected(st, p, e, num)
      if d > best then bestSlot, best = i, d end
    end
  end
  return bestSlot
end

-- What a log line says of the move used before it, nil when nothing.
local function outcomeOf(text)
  if text:find("failed", 1, true) then return "failed" end
  if text:find("doesn't affect", 1, true) or text:find("unaffected", 1, true) then return "noeffect" end
  if text:find("missed", 1, true) or text:find("avoided", 1, true) then return "missed" end
  return nil
end

-- What happened to the enemy's first move since log line `from`: "hit",
-- "failed", "noeffect" or "missed"; "" when it used none.
local function enemyOutcome(log, from)
  local current
  for i = from, #log do
    local text = log[i]
    if type(text) == "table" then text = text.text or "" end
    text = tostring(text or ""):gsub("\n", " ")
    if text:find(" used ", 1, true) or text:match(" used$") then
      if current then return current end
      current = text:sub(1, 4) == "Foe " and "hit" or nil
    elseif current then
      current = outcomeOf(text) or current
    end
  end
  return current or ""
end

-- ------------------------------------------------------------ the teams

-- The names of the player's Pokemon at a level, "SPECIES" or "SPECIES:ABILITY".
local function teamNames(run, level)
  local out = {}
  for name in (run.config.team or ""):gmatch("[^,%s]+") do out[#out + 1] = name end
  if #out > 0 then return out end
  for _, tier in ipairs(TIERS) do if level <= tier[1] then return tier[2] end end
end

-- Gives a Pokemon of the player's one of its species' abilities, by name.
local function giveAbility(run, mon, species, name)
  if run.abilities and run.abilities.give(mon, species, name) then return end
  for _, number in ipairs(run.eng.Pokemon.abilities(species)) do
    if require("src.core.game3.battle.adapter").ABILITY_BY_ID[number] == name then
      mon.ability, mon.abilityId = number, number
      return
    end
  end
  error(name .. " is no ability of number " .. species)
end

-- The four best attacks a Pokemon can have, each of another type.
local function bestAttacks(run, species, level)
  local ex, name = run.challenge, run.eng.G3.speciesName(species)
  local data, mon, list, types = ex.gameData(), { species = name, level = level }, {}, {}
  for move in pairs(ex.Known.of(mon, { data = data, badges = 8 })) do
    list[#list + 1] = { move = move, worth = ex.Sets.worth(mon, move, data) }
  end
  table.sort(list, function(a, b) return a.worth > b.worth or a.worth == b.worth and a.move < b.move end)
  local out = {}
  for _, row in ipairs(list) do
    local kind = data.move(row.move).type
    if row.worth > 0 and not types[kind] and #out < 4 then
      out[#out + 1], types[kind] = run.eng.G3.moveId(row.move), true
    end
  end
  return out
end

local function teachTms(run, mon, species, level)
  mon.moves = bestAttacks(run, species, level)
  mon.pp = {}
  for i in ipairs(mon.moves) do mon.pp[i] = 15 end
end

local function playerTeam(run, level)
  local eng, session = run.eng, run.session
  session.party = {}
  for i, entry in ipairs(teamNames(run, level)) do
    local name, ability = entry:match("^([^:]+):?(.*)$")
    local sp = eng.Pokemon.speciesFromName(name)
    assert(sp, "no species " .. name)
    eng.Party.giveMon(session, sp, level)
    if ability ~= "" then giveAbility(run, session.party[i], sp, ability) end
    if run.config.tms then teachTms(run, session.party[i], sp, level) end
  end
  return (eng.PartyView.fromSession(session.party, nil))
end

-- As src/core/game3/battle_bridge.lua hooked_trainer_party does.
local function withHookedParty(eng, foe, trainerId)
  if not eng.ModRuntime.wantsHook("trainer.party") then return foe end
  local named = eng.G3.partyNames(foe.party)
  local out = eng.ModRuntime.call("trainer.party", function(_, _, party) return party end,
    foe.trainerClass, trainerId, named)
  if type(out) ~= "table" or #out == 0 then return foe end
  local copy = {}
  for k, v in pairs(foe) do copy[k] = v end
  copy.party = eng.G3.partyNums(out)
  return copy
end

local function topLevel(party)
  local top = 0
  for _, m in ipairs(party) do top = math.max(top, tonumber(m.level) or 0) end
  return math.max(5, math.min(100, top))
end

-- ------------------------------------------------------------ the TSV

local COLUMNS = { "game", "ai", "trainer", "class", "name", "romFlags", "flags", "turn", "act",
  "eSpecies", "eLevel", "eHp", "pSpecies", "pHp", "chosen", "power", "moves", "scores", "koMoves",
  "outcome", "result", "pFainted", "eFainted", "eAlive", "into", "pHpLost" }

-- Writes one row; `row` goes by column name, a column without a value
-- stays empty.
local function writeRow(out, row, columns)
  local cells = {}
  for i, name in ipairs(columns or COLUMNS) do
    cells[i] = tostring(row[name] == nil and "" or row[name]):gsub("[\t\n]", " ")
  end
  out:write(table.concat(cells, "\t"), "\n")
end

local function openTsv(path, columns)
  local out = assert(io.open(path, "w"))
  out:write(table.concat(columns, "\t"), "\n")
  return out
end

-- ------------------------------------------------------------ one battle

-- A row with the battle's own columns filled.
local function newRow(fight)
  local row = {}
  for k, v in pairs(fight.base) do row[k] = v end
  return row
end

-- The columns of the enemy's decision.
local function fillDecision(R, st, row, act)
  if not act then row.act = "none"; return end
  row.act = act.kind
  if act.kind == "move" then
    local m = act.move and R.moveRow(act.move)
    row.chosen = act.move and R.moveName(m and m.numId or act.move) or ""
    row.power = m and m.power or 0
    row.scores = act.scores and table.concat(act.scores, ",") or ""
  elseif act.kind == "item" then
    row.chosen = tostring(act.item)
  elseif act.kind == "switch" then
    local into = st and st.foeParty and st.foeParty[act.slot]
    row.into = into and R.speciesName(into.species) or ""
  end
end

-- The enemy decides when the turn opens: once it has (or at the battle's
-- end), its columns go in.
local function noteDecision(run, fight)
  if not (fight.pending and fight.undecided) then return end
  fillDecision(run.R, fight.st, fight.pending, run.last)
  fight.undecided = false
end

-- Writes the turn's row, once the turn's log is in.
local function flushTurn(run, fight)
  local row = fight.pending
  if not row then return end
  row.outcome = enemyOutcome(run.eng.Ui.log() or {}, fight.logFrom)
  writeRow(run.out, row)
  fight.pending = nil
end

-- Opens a turn: its row as the battle stands, and the player's command.
local function openTurn(run, fight)
  local eng, R, st = run.eng, run.R, fight.st
  fight.turn = fight.turn + 1
  fight.logFrom = #(eng.Ui.log() or {}) + 1
  local enemy, player = eng.State.battler(st, AI_SLOT), eng.State.battler(st, PLAYER_SLOT)
  local enemyMon, playerMon = enemy and enemy.mon, player and player.mon
  local row = newRow(fight)
  row.turn = fight.turn
  row.eSpecies, row.eLevel = enemyMon and R.speciesName(enemyMon.species), enemyMon and enemyMon.level
  row.pSpecies = playerMon and R.speciesName(playerMon.species)
  row.eHp, row.pHp = pct(enemy), pct(player)
  row.moves = table.concat(moveNames(R, enemyMon), ",")
  row.koMoves = table.concat(koMoves(R, st, enemy, player), ",")
  run.last = nil
  eng.Ui._pendingCommand = eng.Commands.playerAction(st, 1, playerSlot(R, st))
  fight.pending, fight.undecided = row, true
end

-- The player's menu is open: the command; true when the battle stalled.
local function command(run, fight)
  if run.doubles then return run.doubles.command(run, fight) end
  flushTurn(run, fight)
  if fight.turn >= MAX_TURNS then return true end
  openTurn(run, fight)
  return false
end

-- Runs the battle turn by turn; answers true when it stalled.
local function playTurns(run, fight)
  local Battle, Ui = run.eng.Battle, run.eng.Ui
  for _ = 1, 20000 do
    if not Battle.isActive() then return false end
    Battle.update(0, nil)
    fight.st = Battle.getState()
    local st = fight.st
    if Battle._phase == "command" and st and not Ui._pendingCommand and not st.over then
      if command(run, fight) then return true end
    elseif run.last then
      noteDecision(run, fight)
    end
  end
  return false
end

-- The battle's last row: who won and what was left.
local function writeEnd(run, fight, party, foe)
  local st = fight.st
  local mine, theirs = st and st.playerParty or party, st and st.enemyParty or foe.party
  local row = newRow(fight)
  row.turn, row.act = fight.turn, "end"
  row.result = tostring(run.eng.Battle.getResult())
  row.pFainted = #mine - alive(mine)
  row.eFainted, row.eAlive = #(theirs or {}) - alive(theirs), alive(theirs)
  row.pHpLost = ("%.3f"):format(hpLost(mine))
  writeRow(run.out, row, run.columns)
end

local function startBattle(run, foe, trainerId, party)
  run.eng.Ui.reset({ headless = true })
  return run.eng.Battle.start({ headless = true, autoFight = false, playerParty = party,
    foe = foe, trainerId = trainerId, double = foe.doubleBattle or nil, aiFlags = foe.aiFlags, session = run.session,
    trainerName = foe.trainerName, trainerClass = foe.trainerClass,
    trainerClassName = foe.trainerClassName, playerGender = 1, trainerItems = foe.items })
end

-- The team of AUDIT_FOES in place of the trainer's.
local LAB_LEVEL, LAB_STATS = 50, { "hp", "atk", "def", "spe", "spa", "spd" }

local function labRow(run, entry)
  local name, ability, moves = entry:match("^([^:]+):?([^:]*):?(.*)$")
  local species = assert(run.eng.Pokemon.speciesFromName(name), "no species " .. name)
  local row = { species = species, level = LAB_LEVEL, moves = {}, personality = 0x88, iv = 31, ivs = {}, evs = {} }
  for _, stat in ipairs(LAB_STATS) do row.ivs[stat], row.evs[stat] = 31, 84 end
  for move in moves:gmatch("[^+]+") do
    row.moves[#row.moves + 1] = assert(run.eng.G3.moveId(move), "no move " .. move)
  end
  if ability ~= "" then giveAbility(run, row, species, ability) end
  return row
end

local function labFoe(run, foe)
  local out = {}
  for key, value in pairs(foe) do out[key] = value end
  out.party, out.items, out.doubleBattle = {}, {}, run.config.doubles
  for entry in run.config.foes:gmatch("[^,%s]+") do out.party[#out.party + 1] = labRow(run, entry) end
  for key, value in pairs(out.party[1]) do out[key] = value end
  return out
end

local function playBattle(run, level, trainerId, info, foe)
  local eng, counts, seed = run.eng, run.counts, run.config.seed
  foe = run.config.foes and labFoe(run, foe) or withHookedParty(eng, foe, trainerId)
  eng.Rng.SeedRng((seed * 7919 + trainerId * 104729) % 65536)
  math.randomseed(seed * 100003 + trainerId)
  local party = playerTeam(run, topLevel(foe.party))
  local started, why = startBattle(run, foe, trainerId, party)
  if not started then
    counts.errors = counts.errors + 1
    say("ERROR trainer %d did not start: %s", trainerId, tostring(why))
    return
  end
  counts.battles = counts.battles + 1
  local st = eng.Battle.getState()
  local fight = { st = st, turn = 0, logFrom = 1, base = {
    game = VERSION, ai = level, trainer = trainerId, class = info.className, name = info.name,
    romFlags = info.aiFlags, flags = st and st.aiFlags,
  } }
  run.fight = fight
  if playTurns(run, fight) then counts.stalled = counts.stalled + 1 end
  noteDecision(run, fight)
  flushTurn(run, fight)
  if eng.Battle.isActive() then eng.Battle.abort() end
  writeEnd(run, fight, party, foe)
end

-- ------------------------------------------------------------ the run

local function setLevel(challenge, level, difficulty)
  if not challenge then return level == "game" end
  challenge.setOption("difficulty", difficulty)
  challenge.setOption("trainerAi", level)
  return challenge.aiLevel() == level
end

local function setBadges(count)
  if count == 0 then return end
  local Flags = require("src.core.game3.scripting.flags")
  local store = require("src.core.game3.scripting.space").getStore()
  for i = 1, 8 do Flags.setBadge(store, i, i <= count) end
end

local function resetStats(challenge)
  local reset = challenge and (challenge.resetAiStats or challenge.resetSwitchStats)
  if reset then reset() end
end

-- Every trainer once at `level`.  `first`: the run's first level, the one
-- that counts the skipped.
local function playLevel(run, level, first)
  local Trainers, config, counts = run.eng.Trainers, run.config, run.counts
  local done = 0
  for trainerId = 1, run.trainers - 1 do
    local info = Trainers.info(trainerId)
    local foe = info and Trainers.foeFromId(trainerId)
    if not foe then
      if first then counts.empty = counts.empty + 1 end
    elseif not config.foes and (foe.doubleBattle and true or false) ~= config.doubles then
      if first then counts.skipped = counts.skipped + 1 end
    elseif (not config.only or tostring(info.className):match(config.only))
      and (not config.limit or done < config.limit) then
      done = done + 1
      playBattle(run, level, trainerId, info, foe)
    end
  end
end

-- adv_difficulty's own counters for the level, when it is installed.
local function sayStats(challenge, level)
  local function stats(name) return challenge and challenge[name] and challenge[name]() end
  local sw, hs, sc = stats("switchStats"), stats("healStats"), stats("screenStats")
  if sw then
    say("stats switches %s: threat %d, no touch %d, stuck %d, replacements %d (%d other than the game's)", level,
      sw.threat or 0, sw.notouch or 0, sw.stuck or 0, sw.replaced or 0, sw.changed or 0)
  end
  if hs then
    say("stats heals %s: kept to finish %d, kept as wasted %d", level, hs.finish or 0, hs.wasted or 0)
  end
  if sc then say("stats screens %s: moves set to 0 %d", level, sc.zeroed or 0) end
  local fa = stats("foeAbilityStats")
  if fa then say("stats abilities %s: hidden %d, lowered %d, drawn %d", level, fa.hidden, fa.lowered, fa.drawn) end
  local own = stats("ownAbilityStats")
  if own then
    say("stats own abilities %s: protects %d, lowered %d, rests %d", level, own.protects, own.lowered,
      sw.rest)
  end
  local db = stats("doubleStats")
  if db then
    say("stats doubles %s: chosen %d, other than the game's %d, to finish %d", level,
      db.chosen, db.changed, db.finished)
  end
  local team = stats("teamStats")
  if team then
    say("stats team %s: partner spared %d, left to the first %d, joined it %d, repeats %d", level,
      team.spared, team.left, team.joined, team.repeated)
  end
end

-- An error in the mod's rules only shows here: the game's choice plays on.
local function countAiErrors(run)
  local errors = run.challenge and run.challenge.aiErrors and run.challenge.aiErrors() or {}
  for name, why in pairs(errors) do
    say("AI error in %s: %s", name, tostring(why))
    run.counts.errors = run.counts.errors + 1
  end
end

local function sayTotals(run)
  countAiErrors(run)
  local c = run.counts
  say("stats battles %d, stalled %d, errors %d, skipped %s %d, no team %d", c.battles, c.stalled,
    c.errors, run.config.doubles and "singles" or "doubles", c.skipped, c.empty)
  say("game %s, profile %s", VERSION, tostring(run.eng.BattleProfile.get(run.session).gameId))
  say((c.errors > 0 or c.battles == 0) and "FAIL" or "PASS")
end

-- The decisions: Ai.chooseAction is what the battle asks for the enemy's
-- action (src/core/game3/battle/commands.lua); run.last is the newest.
local function watchDecisions(run)
  local Ai = run.eng.Ai
  local chooseAction = Ai.chooseAction
  Ai.chooseAction = function(st, id, opts)
    local act = chooseAction(st, id, opts)
    if run.doubles and act then run.doubles.note(run, st, id, act) end
    if (id or 1) == AI_SLOT and act then run.last = act end
    return act
  end
end

-- tools/ai_doubles.lua with the pieces of this file, when it was asked for.
local function doublesOf(config)
  if not config.doubles then return nil end
  return dofile(os.getenv("ADV_MODS_ROOT") .. "/tools/ai_doubles.lua")({
    MAX_TURNS = MAX_TURNS, hpOf = hpOf, pct = pct, moveNames = moveNames,
    newRow = newRow, fillDecision = fillDecision, writeRow = writeRow,
  })
end

local function newRun(game)
  local session = startGame(game)
  sayMods(game.mods)
  local eng, config = engineModules(), readConfig()
  local doubles = doublesOf(config)
  return {
    doubles = doubles, columns = doubles and doubles.COLUMNS or COLUMNS,
    eng = eng, R = newReader(eng), config = config, session = session,
    abilities = game.mods.exports.adv_items and game.mods.exports.adv_items.abilities,
    challenge = dofile(os.getenv("ADV_MODS_ROOT") .. "/shared/tests/pack.lua")(game),
    trainers = tonumber(eng.Trainers.pack().trainerCount) or 0,
    counts = { battles = 0, stalled = 0, errors = 0, skipped = 0, empty = 0 },
  }
end

local function audit(game)
  local run = newRun(game)
  local config, challenge = run.config, run.challenge
  watchDecisions(run)
  run.out = openTsv(config.out, run.columns)
  setBadges(config.badges)
  if config.free and challenge then
    challenge.gameData().moveBadges = function() return challenge.Sets.FREE_BADGES end
  end
  say("trainers %d, levels %s, seed %d", run.trainers, table.concat(config.levels, ","), config.seed)
  for i, level in ipairs(config.levels) do
    if not setLevel(challenge, level, config.difficulty) then
      error("TRAINER AI " .. level .. " can't be set (is adv_difficulty installed?)")
    end
    resetStats(challenge)
    playLevel(run, level, i == 1)
    sayStats(challenge, level)
  end
  run.out:close()
  sayTotals(run)
end

return function(game)
  local ok, err = xpcall(function() audit(game) end, debug.traceback)
  if not ok then print("[ai_audit] ERROR " .. tostring(err)) end
  love.event.quit(ok and 0 or 1)
end
