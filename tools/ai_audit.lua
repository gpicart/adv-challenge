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
-- Double battles are skipped: the player's side has no stand-in for them
-- yet (they are counted in the "skipped" line).
--
-- Environment:
--   AUDIT_OUT     the TSV (default /tmp/ai_report.tsv)
--   AUDIT_AI      TRAINER AI levels to run, a comma list of game,
--                 improved, sharp (default game,improved,sharp)
--   AUDIT_ONLY    a Lua pattern on the trainer class name (LEADER...)
--   AUDIT_LIMIT   at most this many trainers (a quick try)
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

return function(game)
  local U = require("tests.drivers.util")
  local function say(fmt, ...) print("[ai_audit] " .. fmt:format(...)) end
  local function untilTrue(fn, limit)
    for _ = 1, limit or 3000 do
      if fn() then return true end
      U.wait(1)
    end
    return false
  end

  local ok, err = xpcall(function()
    local Runtime = require("src.core.game3.runtime")
    if not untilTrue(function() return game.phase == "boot" and game.boot end) then
      error("boot not reached")
    end
    local loader = game.mods
    local challenge = loader and loader.exports and loader.exports.adv_challenge
    game:_handleBootAction({ action = "new_game", name = "MAY", gender = 1 })
    if not untilTrue(function() return Runtime.getSession() and game.phase == "field" end) then
      error("field not reached")
    end
    local session = Runtime.getSession()

    local installed = {}
    for id, entry in pairs(loader and loader.mods or {}) do
      if type(entry) == "table" and entry.state == "loaded" then installed[#installed + 1] = id end
    end
    table.sort(installed)
    say("mods %s: %s", VERSION, #installed > 0 and table.concat(installed, ", ") or "none")

    local Battle = require("src.core.game3.battle.init")
    local Commands = require("src.core.game3.battle.commands")
    local Ui = require("src.core.game3.battle.ui")
    local State = require("src.core.game3.battle.state")
    local Damage = require("src.core.game3.battle.damage")
    local Moves = require("src.core.game3.battle.moves")
    local Engine = require("src.core.game3.battle.engine")
    local EngineAi = require("src.core.game3.battle.ai")
    local Trainers = require("src.core.game3.scripting.trainers")
    local BattleProfile = require("src.core.game3.battle.profile")
    local Pokemon = require("src.core.game3.pokemon")
    local Party = require("src.core.game3.party")
    local PartyView = require("src.core.game3.battle.party_view")
    local Rng = require("src.core.game3.rng")
    local G3 = require("src.mods.Gen3Compat")
    local ModRuntime = require("src.mods.Runtime")

    local seed = tonumber(os.getenv("DRIVER_SEED") or "") or 1
    local levels = {}
    for level in (os.getenv("AUDIT_AI") or "game,improved,sharp"):gmatch("[%w_]+") do
      levels[#levels + 1] = level
    end
    local only = os.getenv("AUDIT_ONLY")
    if only == "" then only = nil end
    local limit = tonumber(os.getenv("AUDIT_LIMIT") or "")

    local function setLevel(level)
      if level == "game" and not challenge then return true end
      if not challenge then return false end
      challenge.setOption("difficulty", "normal")
      challenge.setOption("trainerAi", level)
      return challenge.aiLevel() == level
    end

    -- The decisions: Ai.chooseAction is what the battle asks for the
    -- enemy's action (src/core/game3/battle/commands.lua).
    local last
    local chooseAction = EngineAi.chooseAction
    EngineAi.chooseAction = function(st, id, opts)
      local act = chooseAction(st, id, opts)
      if (id or 1) == 1 and act then last = act end
      return act
    end

    local function moveName(num) return G3.moveName(num) or tostring(num) end
    local function speciesName(sp) return G3.speciesName(sp) or tostring(sp) end
    local function moveRow(num)
      local okM, m = pcall(Moves.get, num)
      return okM and m or nil
    end
    local function rollAt(r) return function(lo, hi) if r == "lo" then return lo end return hi or lo end end
    local function damage(st, attacker, defender, num, high)
      local m = moveRow(num)
      if not m or (m.power or 0) == 0 or NOT_A_KO[m.id] then return 0 end
      local okD, d = pcall(Damage.calc, attacker, defender, num, {
        forceCrit = false, forceRoll = high and 100 or 85, rng = rollAt(high and "hi" or "lo"),
        adapter = Battle._adapter, st = st,
      })
      return okD and tonumber(d) or 0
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

    -- The moves of the enemy that knock the player's Pokemon out at the
    -- lowest roll, as names.
    local function koMoves(st, enemy, player)
      local out = {}
      local bad = {}
      local okL, lim = pcall(Engine.moveLimitations, enemy, Battle._adapter)
      if okL and type(lim) == "table" then bad = lim end
      for i = 1, 4 do
        local num = enemy.mon.moves and enemy.mon.moves[i]
        if num and num ~= 0 and not bad[i] and damage(st, enemy, player, num, false) >= hpOf(player) then
          out[#out + 1] = moveName(num)
        end
      end
      return out
    end

    -- The player's move: the most expected damage.
    local function playerSlot(st)
      local p, e = st.player, st.enemy
      local bestSlot, best = 1, -1
      local bad = {}
      local okL, lim = pcall(Engine.moveLimitations, p, Battle._adapter)
      if okL and type(lim) == "table" then bad = lim end
      for i = 1, 4 do
        local num = p.mon.moves and p.mon.moves[i]
        if num and num ~= 0 and not bad[i] then
          local m = moveRow(num)
          local acc = m and (m.accuracy or 0) > 0 and math.min(100, m.accuracy) or 100
          local d = damage(st, p, e, num, true) * acc / 100
          if d > best then bestSlot, best = i, d end
        end
      end
      return bestSlot
    end

    local function playerTeam(level)
      session.party = {}
      local species
      for _, tier in ipairs(TIERS) do if level <= tier[1] then species = tier[2] break end end
      for _, name in ipairs(species) do
        local sp = Pokemon.speciesFromName(name)
        assert(sp, "no species " .. name)
        Party.giveMon(session, sp, level)
      end
      return (PartyView.fromSession(session.party, nil))
    end

    -- As src/core/game3/battle_bridge.lua hooked_trainer_party does.
    local function withHookedParty(foe, trainerId)
      if not ModRuntime.wantsHook("trainer.party") then return foe end
      local named = G3.partyNames(foe.party)
      local out = ModRuntime.call("trainer.party", function(_, _, party) return party end,
        foe.trainerClass, trainerId, named)
      if type(out) ~= "table" or #out == 0 then return foe end
      local copy = {}
      for k, v in pairs(foe) do copy[k] = v end
      copy.party = G3.partyNums(out)
      return copy
    end

    -- What happened to the enemy's moves since log line `from`: a list of
    -- "hit", "failed", "noeffect", "missed" in the order it used them.
    local function outcomes(from)
      local log, out, current = Ui.log() or {}, {}, nil
      for i = from, #log do
        local text = log[i]
        if type(text) == "table" then text = text.text or "" end
        text = tostring(text or ""):gsub("\n", " ")
        if text:find(" used ", 1, true) or text:match(" used$") then
          if current then out[#out + 1] = current end
          current = text:sub(1, 4) == "Foe " and "hit" or nil
        elseif current then
          if text:find("failed", 1, true) then current = "failed"
          elseif text:find("doesn't affect", 1, true) or text:find("unaffected", 1, true) then current = "noeffect"
          elseif text:find("missed", 1, true) or text:find("avoided", 1, true) then current = "missed"
          end
        end
      end
      if current then out[#out + 1] = current end
      return out
    end

    local out = assert(io.open(os.getenv("AUDIT_OUT") or "/tmp/ai_report.tsv", "w"))
    local COLUMNS = 26
    local function row(t)
      for i = 1, COLUMNS do t[i] = tostring(t[i] == nil and "" or t[i]):gsub("[\t\n]", " ") end
      out:write(table.concat(t, "\t"), "\n")
    end
    row({ "game", "ai", "trainer", "class", "name", "romFlags", "flags", "turn", "act", "eSpecies", "eLevel",
      "eHp", "pSpecies", "pHp", "chosen", "power", "moves", "scores", "koMoves", "outcome",
      "result", "pFainted", "eFainted", "eAlive", "into", "pHpLost" })

    local pack = Trainers.pack()
    local count = tonumber(pack.trainerCount) or 0
    local profile = BattleProfile.get(session)
    say("trainers %d, levels %s, seed %d", count, table.concat(levels, ","), seed)

    local battles, skipped, errors, stalled = 0, { double = 0, empty = 0 }, 0, 0
    for _, level in ipairs(levels) do
      if not setLevel(level) then error("TRAINER AI " .. level .. " can't be set (is adv_challenge installed?)") end
      if challenge and challenge.resetAiStats then challenge.resetAiStats()
      elseif challenge and challenge.resetSwitchStats then challenge.resetSwitchStats() end
      local done = 0
      for trainerId = 1, count - 1 do
        local info = Trainers.info(trainerId)
        local foe = info and Trainers.foeFromId(trainerId)
        if not foe then
          if level == levels[1] then skipped.empty = skipped.empty + 1 end
        elseif foe.doubleBattle then
          if level == levels[1] then skipped.double = skipped.double + 1 end
        elseif (not only or tostring(info.className):match(only)) and (not limit or done < limit) then
          done = done + 1
          foe = withHookedParty(foe, trainerId)
          local top = 0
          for _, m in ipairs(foe.party) do top = math.max(top, tonumber(m.level) or 0) end
          Rng.SeedRng((seed * 7919 + trainerId * 104729) % 65536)
          math.randomseed(seed * 100003 + trainerId)
          local party = playerTeam(math.max(5, math.min(100, top)))
          Ui.reset({ headless = true })
          local started, why = Battle.start({ headless = true, autoFight = false, playerParty = party,
            foe = foe, trainerId = trainerId, aiFlags = foe.aiFlags, session = session,
            trainerName = foe.trainerName, trainerClass = foe.trainerClass,
            trainerClassName = foe.trainerClassName, playerGender = 1 })
          if not started then
            errors = errors + 1
            say("ERROR trainer %d did not start: %s", trainerId, tostring(why))
          else
            battles = battles + 1
            local st = Battle.getState()
            local romFlags, flags = info.aiFlags, st and st.aiFlags
            local base = { VERSION, level, trainerId, info.className, info.name, romFlags, flags }
            local turn, logFrom, pending = 0, 1, nil
            local function flush()
              if not pending then return end
              local res = outcomes(logFrom)
              pending[20] = res[1] or ""
              row(pending)
              pending = nil
            end
            for _ = 1, 20000 do
              if not Battle.isActive() then break end
              Battle.update(0, nil)
              st = Battle.getState()
              if Battle._phase == "command" and st and not Ui._pendingCommand and not st.over then
                flush()
                if turn >= MAX_TURNS then stalled = stalled + 1; break end
                turn = turn + 1
                logFrom = #(Ui.log() or {}) + 1
                local enemy, player = State.battler(st, 1), State.battler(st, 0)
                local kos = (enemy and player and enemy.mon and player.mon) and koMoves(st, enemy, player) or {}
                local snapshot = {
                  eSpecies = enemy and enemy.mon and speciesName(enemy.mon.species),
                  eLevel = enemy and enemy.mon and enemy.mon.level, eHp = pct(enemy),
                  pSpecies = player and player.mon and speciesName(player.mon.species), pHp = pct(player),
                  moves = {},
                }
                for i = 1, 4 do
                  local num = enemy and enemy.mon and enemy.mon.moves and enemy.mon.moves[i]
                  if num and num ~= 0 then snapshot.moves[#snapshot.moves + 1] = moveName(num) end
                end
                last = nil
                Ui._pendingCommand = Commands.playerAction(st, 1, playerSlot(st))
                -- The enemy decides when the turn opens; the row is written
                -- at the next command, once the turn's log is in.
                pending = { unpack(base) }
                pending.snapshot, pending.kos = snapshot, kos
                local s = snapshot
                pending[8], pending[10], pending[11], pending[12] = turn, s.eSpecies, s.eLevel, s.eHp
                pending[13], pending[14], pending[17] = s.pSpecies, s.pHp, table.concat(s.moves, ",")
                pending[19] = table.concat(kos, ",")
                pending[21], pending[22], pending[23], pending[24], pending[25] = "", "", "", "", ""
                local function decide()
                  local act = last
                  if not act then pending[9] = "none"; return end
                  pending[9] = act.kind
                  if act.kind == "move" then
                    local m = act.move and moveRow(act.move)
                    pending[15] = act.move and moveName(m and m.numId or act.move) or ""
                    pending[16] = m and m.power or 0
                    pending[18] = act.scores and table.concat(act.scores, ",") or ""
                  elseif act.kind == "item" then
                    pending[15] = tostring(act.item)
                  elseif act.kind == "switch" then
                    local into = st and st.foeParty and st.foeParty[act.slot]
                    pending[25] = into and speciesName(into.species) or ""
                  end
                end
                pending.decide = decide
              elseif pending and pending.decide and last then
                pending.decide()
                pending.decide = nil
              end
            end
            if pending and pending.decide then pending.decide() end
            flush()
            if Battle.isActive() then Battle.abort() end
            local result = Battle.getResult()
            local pParty, eParty = st and st.playerParty or party, st and st.enemyParty or foe.party
            local pFainted = #pParty - alive(pParty)
            local eFainted = #(eParty or {}) - alive(eParty)
            local e = { unpack(base) }
            e[8], e[9] = turn, "end"
            for i = 10, 20 do e[i] = "" end
            -- The player's HP lost over the battle, in whole Pokemon.
            local lost = 0
            for _, m in ipairs(pParty) do
              local maxHp = math.max(1, tonumber(m.maxHp) or 1)
              lost = lost + (maxHp - math.max(0, tonumber(m.hp) or 0)) / maxHp
            end
            e[21], e[22], e[23], e[24], e[25] = tostring(result), pFainted, eFainted, alive(eParty), ""
            e[26] = ("%.3f"):format(lost)
            row(e)
          end
        end
      end
      local sw = challenge and challenge.switchStats and challenge.switchStats()
      if sw then
        say("stats switches %s: threat %d, no touch %d, replacements %d (%d other than the game's)", level,
          sw.threat or 0, sw.notouch or 0, sw.replaced or 0, sw.changed or 0)
      end
      local hs = challenge and challenge.healStats and challenge.healStats()
      if hs then
        say("stats heals %s: kept to finish %d, kept as wasted %d", level, hs.finish or 0, hs.wasted or 0)
      end
      local sc = challenge and challenge.screenStats and challenge.screenStats()
      if sc then say("stats screens %s: moves set to 0 %d", level, sc.zeroed or 0) end
    end
    out:close()
    say("stats battles %d, stalled %d, errors %d, skipped doubles %d, no team %d", battles, stalled, errors,
      skipped.double, skipped.empty)
    say("game %s, profile %s", VERSION, tostring(profile.gameId))
    if errors > 0 or battles == 0 then say("FAIL") else say("PASS") end
  end, debug.traceback)
  if not ok then print("[ai_audit] ERROR " .. tostring(err)) end
  love.event.quit(ok and 0 or 1)
end
