-- Driver: every boss's team as the battle gets it, by difficulty and
-- badges, on a real boot (tools/driver.sh):
--
--   VERSION=emerald|ruby|sapphire|firered|leafgreen tools/driver.sh adv_difficulty/tests/drivers/boss_report.lua
--
-- For each boss of the game (src/shared/Bosses.lua) at NORMAL, and at HARD and
-- ULTRA with 0, 2 and 8 badges, the team goes through the real `trainer.party`
-- hook and is written to SHOT_DIR/boss_report-<game>.tsv: species, level,
-- nature, ability, item, IVs, EVs, moves and the stats it ends with.
-- Checks:
--   * NORMAL and an untouched battle leave the ROM's team as it is;
--   * on HARD and ULTRA every spread is legal and at its share, the IVs at
--     theirs, the nature the rule's (or the written one), the gender and
--     the ability the ROM's;
--   * every row of the game's boss table passes src/Legal.lua (the moves the
--     ROM gives that same Pokemon are always fine);
--   * as many hold an item as the share says, none three times in a team
--     (but for the ROM's own);
--   * every new move of adv_moves in a team is one the Pokemon can have, a
--     taught one within the badges (src/Known.lua);
--   * a boss with extras has six Pokemon on ULTRA and its `hard` ones on HARD;
--   * one real battle on ULTRA starts with the trained team.
-- Prints PASS/FAIL lines and quits with the count.
--
-- With A Tale Across the Sea given after the driver, Kanto's bosses are held
-- to FireRed's tables, and Johto's to theirs, which goes by name.
--
-- ADV_TRAINER_DEX=national does it with TRAINER DEX on NATIONAL
-- (src/National.lua), to boss_report-<game>-national.tsv, and checks every
-- Pokemon's moves too.
local DEX = os.getenv("ADV_TRAINER_DEX") or "regional"
local SUFFIX = DEX == "national" and "-national" or ""
local VERSION = os.getenv("ADV_DRIVER_VERSION") or "?"
local SHOTS = os.getenv("POKEPORT_SHOT_DIR") or "/tmp"

return function(game)
  local fails, checks = 0, 0
  local function check(cond, msg)
    checks = checks + 1
    if not cond then fails = fails + 1; print("FAIL " .. VERSION .. ": " .. msg) end
    return cond
  end
  local function finish()
    print(("%s: %d/%d checks passed"):format(VERSION, checks - fails, checks))
    love.event.quit(fails == 0 and 0 or 1)
  end
  local U = require("tests.drivers.util")
  local function untilTrue(fn, limit)
    for _ = 1, limit or 1500 do
      if fn() then return true end
      U.wait(1)
    end
    return false
  end

  local ok, err = xpcall(function()
    local Runtime = require("src.core.game3.runtime")
    if not check(untilTrue(function() return game.phase == "boot" and game.boot end), "boot reached") then return end
    game:_handleBootAction({ action = "new_game", name = "MAY", gender = 1 })
    if not check(untilTrue(function() return Runtime.getSession() and game.phase == "field" end),
      "field reached") then return end
    U.wait(60)

    local ex = dofile(os.getenv("ADV_MODS_ROOT") .. "/shared/tests/pack.lua")(game)
    if not check(ex and ex.gameData and ex.setOption, "adv_difficulty exports") then return end
    local data = ex.gameData()
    local D, Teams, Legal, Bosses = ex.Difficulty, ex.Teams, ex.Legal, ex.bosses()
    check(data.game() == VERSION, "game id " .. tostring(data.game()))

    local ModRuntime = require("src.mods.Runtime")
    local G3 = require("src.mods.Gen3Compat")
    local Trainers = require("src.core.game3.scripting.trainers")
    local Pokemon = require("src.core.game3.pokemon")
    local Space = require("src.core.game3.scripting.space")

    local function setBadges(n)
      local Flags = require("src.core.game3.scripting.flags")
      for i = 1, 8 do Flags.setBadge(Space.getStore(), i, i <= n) end
      return data.badges() == n
    end
    ex.setOption("trainerDex", DEX)
    check(setBadges(3), "badges read from the flags")

    -- The team the battle would get: built from the ROM (where the
    -- difficulty trains it), then the `trainer.party` hook, as
    -- battle_bridge calls it.  The ROM's own team is the one built on
    -- NORMAL, kept for the comparisons.
    local romTeams = {}
    local function built(id)
      local foe = Trainers.foeFromId(id)
      local named = G3.partyNames(foe.party)
      local out = ModRuntime.call("trainer.party", function(_, _, party) return party end,
        foe.trainerClass, id, named)
      if ex.option("difficulty") == "normal" and not romTeams[id] then romTeams[id] = G3.partyNames(foe.party) end
      return out, romTeams[id], foe
    end

    local ids = {}
    for id in pairs(Trainers.pack().trainers) do ids[#ids + 1] = id end
    table.sort(ids)
    local bosses, untouched = {}, {}
    for _, id in ipairs(ids) do
      local t = Trainers.get(id)
      if t and #t.party > 0 and Bosses:isBoss(id, t.class) then
        if Bosses:untouched(id) then untouched[#untouched + 1] = id else bosses[#bosses + 1] = id end
      end
    end
    check(#bosses > 0, #bosses .. " bosses, " .. #untouched .. " untouched")

    -- What is wrong with a boss's bag (src/BossBag.lua), or nil.  The
    -- record's own list is the ROM's, whatever was built before.
    local romBags = {}
    for _, id in ipairs(ids) do romBags[id] = table.concat(Trainers.get(id).items or {}, " ") end
    local function bagProblem(id, foe, difficulty, badges)
      local Bag, items = ex.BossBag, foe.items or {}
      if table.concat(Trainers.get(id).items or {}, " ") ~= romBags[id] then return "the ROM's bag changed" end
      if difficulty == "normal" or Bosses:untouched(id) or Bosses:keepsBag(id) then
        return table.concat(items, " ") ~= romBags[id] and "not the ROM's bag" or nil
      end
      local top, heals, taken = 0, 0, 0
      for _, mon in ipairs(foe.party) do top = math.max(top, mon.level) end
      for _, item in ipairs(items) do
        if item ~= 0 then taken = taken + 1 end
        if Bag.RANK[item] then
          heals = heals + 1
          if Bag.RANK[item] < Bag.RANK[Bag.potionFor(top)] then return "a weak potion, " .. item end
        end
      end
      if #items ~= Bag.SLOTS then return #items .. " slots" end
      if heals < Bag.count(difficulty, badges) and taken < Bag.SLOTS then return heals .. " heals" end
    end

    -- The ROM's Pokemon behind a team's slot, nil for an extra: the last one
    -- stays last (src/Teams.lua).
    local function romSlot(rom, size, slot)
      if slot == size then return rom[#rom] end
      return slot < #rom and rom[slot] or nil
    end

    -- The game a boss's written rows are in and their number there: with A
    -- Tale Across the Sea, Kanto's have others in Emerald.
    local regions = dofile(os.getenv("ADV_MODS_ROOT") .. "/shared/Regions.lua").new(function(id)
      return { exports = game.mods.exports[id] }
    end)
    local function homeOf(id)
      local region, own = regions:trainer(id)
      local drawn = not region and regions:drawnTrainer(id)
      if drawn then
        local t = Trainers.get(id)
        return drawn.region, Teams.keyOf(drawn.region, t.name, t.party)
      end
      if Bosses:isOwn(id) then
        local t = Trainers.get(id)
        return "rocket", Teams.ownKey(t.name, t.party, G3.speciesName)
      end
      return region and region.game or VERSION, own
    end

    -- The size the boss should have, from its ROM team and its table rows.
    local function expectedSize(id, rom, difficulty)
      if difficulty == "normal" then return #rom end
      local size = math.max(#rom, #(Teams.of(homeOf(id)) or {}))
      for _, row in ipairs(Teams.extrasOf(homeOf(id)) or {}) do
        if difficulty == "ultra" or row.hard then size = size + 1 end
      end
      return math.min(size, Teams.SIX)
    end

    local STATS = D.STATS
    local function line(list)
      local out = {}
      for _, k in ipairs(STATS) do out[#out + 1] = tostring(list and list[k] or "-") end
      return table.concat(out, "/")
    end
    local f = io.open(SHOTS .. "/boss_report-" .. VERSION .. SUFFIX .. ".tsv", "w")
    f:write("trainer\tclass\tname\tdifficulty\tbadges\tslot\tspecies\tlevel\tnature\tability\titem"
      .. "\tivs\tevs\tmoves\tstats\n")

    local romIllegal = 0
    -- NATIONAL: four moves (fewer only when it can have no more), each one
    -- its own in the game or legal, and a taught one within the badges.
    local function nationalProblem(id, mon, rom, badges)
      local own, moves = {}, data.moves(mon)
      local home, romId = homeOf(id)
      local tm = ex.National.leaderTm({ game = home, tableOf = Teams.tableOf }, romId)
      for _, r in ipairs(rom) do
        for _, move in ipairs(r.species == mon.species and data.moves(r) or {}) do own[move] = true end
      end
      if #moves < 3 then return #moves .. " moves" end
      for _, move in ipairs(moves) do
        local how = Legal.how(mon.species, mon.level, move, data)
        if not how and not own[move] and (mon.adv_row or {}).early ~= move then return "cannot have " .. move end
        if how ~= "level" and not own[move] and move ~= tm
          and not ex.Known.allowed(move, { data = data, badges = badges }) then
          return move .. " too strong for " .. badges .. " badges"
        end
      end
    end
    -- A new move it cannot have at that fight, or nil.  `newMoves` counts
    -- the Pokemon with one.
    local withNew = 0
    local function newMoveProblem(mon, badges)
      local env, some = { data = data, badges = badges }, false
      for _, move in ipairs(data.moves(mon)) do
        if ex.NewMoves.IS[move] then
          some = true
          local how = Legal.how(mon.species, mon.level, move, data)
          if not how or (how ~= "level" and not ex.Known.allowed(move, env)) then return "cannot have " .. move end
        end
      end
      withNew = withNew + (some and 1 or 0)
    end
    local function sameAsRom(out, rom)
      if #out ~= #rom then return false end
      for i, mon in ipairs(out) do
        local r = rom[i]
        if mon.species ~= r.species or mon.level ~= r.level or mon.personality ~= r.personality then return false end
        for _, k in ipairs(STATS) do
          if (mon.evs and mon.evs[k] or 0) ~= 0 then return false end
        end
      end
      return true
    end

    for _, difficulty in ipairs({ "normal", "hard", "ultra" }) do
      ex.setOption("difficulty", difficulty)
      for _, badges in ipairs(difficulty == "normal" and { 0 } or { 0, 2, 8 }) do
        setBadges(badges)
        local share = D.share(difficulty, badges)
        local bad = {}
        for _, id in ipairs(bosses) do
          local t = Trainers.get(id)
          local out, rom, foe = built(id)
          local bag = bagProblem(id, foe, difficulty, badges)
          if bag then bad[#bad + 1] = ("%s %d badges %d: bag: %s"):format(difficulty, badges, id, bag) end
          if difficulty == "normal" and not sameAsRom(out, rom) then bad[#bad + 1] = "normal " .. id end
          local size = expectedSize(id, rom, difficulty)
          if #out ~= size then bad[#bad + 1] = ("%s %d has %d of %d"):format(difficulty, id, #out, size) end
          if share > 0 then
            local held, seen = 0, {}
            for _, mon in ipairs(rom) do
              if mon.heldItem then seen[mon.heldItem] = -Teams.SIX end
            end
            for _, mon in ipairs(out) do
              local item = mon.heldItem
              if item then
                held = held + 1
                seen[item] = (seen[item] or 0) + 1
                if seen[item] > ex.BossItems.SUITED or not data.itemExists(item) then
                  bad[#bad + 1] = ("%s %d badges %d: item %s"):format(difficulty, badges, id, item)
                end
              end
            end
            if held < ex.BossItems.count(#out, share) then
              bad[#bad + 1] = ("%s %d badges %d: %d items"):format(difficulty, badges, id, held)
            end
          end
          if difficulty == "ultra" and badges == 8 and #out < Teams.SIX then
            print(("[info] %d %s has %d on ULTRA"):format(id, t.name, #out))
          end
          for slot, mon in ipairs(out) do
            local sp = G3.speciesId(mon.species)
            local ivs = mon.ivs or {}
            local stats = mon.evs and Pokemon.calcStats(sp, mon.level, ivs, mon.evs, mon.personality or 0)
            local ability = mon.ability or Pokemon.abilityId(sp, mon.personality or 0)
            f:write(table.concat({ id, t.class, t.name, difficulty, badges, slot, mon.species, mon.level,
              mon.personality and D.NATURES[mon.personality % 25] or "random",
              mon.adv_later or Pokemon.abilityName(ability) or "-",
              tostring(mon.heldItem or "-"), line(ivs), line(mon.evs),
              table.concat(data.moves(mon), ","),
              stats and line({ hp = stats.maxHp or stats.hp, atk = stats.attack or stats.atk,
                def = stats.defense or stats.def, spe = stats.speed or stats.spe, spa = stats.spAtk or stats.spa,
                spd = stats.spDef or stats.spd }) or "-" }, "\t") .. "\n")
            if share > 0 then
              local r = romSlot(rom, #out, slot)
              local tag = ("%s %d badges %d/%d %s"):format(difficulty, badges, id, slot, mon.species)
              if D.evProblem(mon.evs) then bad[#bad + 1] = tag .. ": " .. D.evProblem(mon.evs) end
              local total = 0
              for _, k in ipairs(STATS) do total = total + (mon.evs[k] or 0) end
              if share == 3 and total ~= 510 then bad[#bad + 1] = tag .. ": " .. total .. " EVs at full share" end
              if difficulty == "ultra" then
                for _, k in ipairs(STATS) do
                  if ivs[k] ~= 31 then bad[#bad + 1] = tag .. ": IV " .. k .. " " .. tostring(ivs[k]) end
                end
              end
              local row = mon.adv_row or {}
              local newProblem = newMoveProblem(mon, badges)
              if newProblem then bad[#bad + 1] = tag .. ": " .. newProblem end
              if row.want then
                local problem = nationalProblem(id, mon, rom, badges)
                if problem then bad[#bad + 1] = tag .. ": " .. problem end
              end
              if r and r.personality and not row.ability and mon.personality % 256 ~= r.personality % 256 then
                bad[#bad + 1] = tag .. ": gender byte changed"
              end
              if not row.nature and not row.evs then
                local base = data.base(mon.species)
                local side = ex.Side.of(mon, data)
                if mon.personality % 25 ~= D.natureFor(side, D.fullSpread(base, side)) then
                  bad[#bad + 1] = tag .. ": nature not the rule's"
                end
              end
            end
            if difficulty == "normal" and badges == 0 then
              local p = Legal.problems({ species = mon.species, moves = mon.moves }, mon.level, data)
              if #p > 0 then romIllegal = romIllegal + 1; print("[info] ROM team " .. id .. ": " .. p[1]) end
            end
          end
        end
        check(#bad == 0, ("%s with %d badges: every boss as the rules say%s"):format(difficulty, badges,
          #bad > 0 and (" (" .. #bad .. " problems, first: " .. bad[1] .. ")") or ""))
      end
      -- Untouched battles stay the ROM's at every difficulty.
      local bad = 0
      for _, id in ipairs(untouched) do
        local out, rom, foe = built(id)
        if not (rom and sameAsRom(out, rom)) or bagProblem(id, foe, difficulty, 8) then bad = bad + 1 end
      end
      check(bad == 0, difficulty .. ": untouched battles keep the ROM's team and bag")
    end
    f:close()
    local Moves = game.mods.exports.adv_movesets or game.mods.exports.adv_moves
    print(("[info] %d boss Pokemon with a new move"):format(withNew))
    local on = Moves ~= nil and Moves.newMoves ~= nil and Moves.newMoves()
    check((withNew > 0) == on, "new moves with adv_moves and its NEW MOVES on, and only then")
    print(("[info] %d ROM boss Pokemon with a move Legal.lua does not find"):format(romIllegal))

    -- Every written row of this game's table is legal at its slot's level,
    -- and of the ones that go by name, for whoever is here.
    local tname = Teams.tableOf(VERSION)
    local tdata = { teams = {}, extras = {}, swaps = {} }
    for part, into in pairs(tdata) do
      for id, list in pairs((Teams.TABLES[tname] or {})[part] or {}) do into[id] = list end
      for _, id in ipairs(bosses) do
        local home, name = homeOf(id)
        if type(name) == "string" then into[id] = Teams.TABLES[Teams.tableOf(home)][part][name] end
      end
    end
    local rows, illegal = 0, {}
    -- The ROM's own learnsets, read from the import: with adv_moves on, the
    -- engine's hold its new lists.
    local romLearnsets = assert(loadstring(Pokemon._cache:read(
      require("src.core.game3.cache_paths").CACHE_ROOT .. "/pokemon/learnsets.lua")))()
    local function romMoves(mon)
      local current = Pokemon._learnsets
      Pokemon._learnsets = romLearnsets
      local moves = data.moves(mon)
      Pokemon._learnsets = current
      return moves
    end
    -- A row without the moves the ROM already gives that Pokemon.
    local function newMoves(row, mon)
      if not mon or mon.species ~= row.species then return row end
      local own, moves = {}, {}
      for _, name in ipairs(romMoves(mon)) do own[name] = true end
      for _, name in ipairs(row.moves or {}) do
        if not own[name] then moves[#moves + 1] = name end
      end
      return setmetatable({ moves = moves }, { __index = row })
    end
    for id, list in pairs(tdata.teams) do
      local t = Trainers.get(id)
      for slot, row in ipairs(list) do
        local level = t and t.party[math.min(slot, #t.party)] and t.party[math.min(slot, #t.party)].level or 100
        for _, one in ipairs(row.oneOf or { row }) do
          rows = rows + 1
          for _, p in ipairs(Legal.problems(newMoves(one, (romTeams[id] or {})[slot]), level, data)) do
            illegal[#illegal + 1] = id .. ": " .. p
          end
        end
      end
    end
    for id, list in pairs(tdata.extras) do
      local t = Trainers.get(id)
      local lowest = 100
      for _, m in ipairs(t and t.party or {}) do lowest = math.min(lowest, tonumber(m.level) or 100) end
      for _, row in ipairs(list) do
        rows = rows + 1
        for _, p in ipairs(Legal.problems(row, lowest, data)) do illegal[#illegal + 1] = id .. " extra: " .. p end
      end
    end
    -- A swap's row, at the levels of the Pokemon it takes the place of.
    ex.setOption("difficulty", "normal")
    for id, swaps in pairs(tdata.swaps) do
      local party = G3.partyNames(Trainers.foeFromId(id).party)
      local env = { game = VERSION, evolutions = data.evolutions, evolvesAt = data.evolvesAt, build = data.build }
      Teams.apply(id, party, env)
      Teams.fill(id, party, env, false)
      if Teams.swap(id, party, env) ~= #swaps then illegal[#illegal + 1] = id .. ": a swap finds nobody" end
      for _, entry in ipairs(swaps) do
        rows = rows + 1
        for _, mon in ipairs(party) do
          for _, p in ipairs(mon.adv_row == entry[2] and Legal.problems(entry[2], mon.level, data) or {}) do
            illegal[#illegal + 1] = id .. " swap: " .. p
          end
        end
      end
    end
    check(#illegal == 0, ("%d written rows of the %s table legal%s"):format(rows, tostring(tname),
      #illegal > 0 and (" (" .. table.concat(illegal, "; ") .. ")") or ""))

    -- One real battle on ULTRA with 8 badges: the battle's foe party is the
    -- trained one.
    ex.setOption("difficulty", "ultra")
    setBadges(8)
    local BattleBridge = require("src.core.game3.battle_bridge")
    local Battle = require("src.core.game3.battle")
    local session = Runtime.getSession()
    session.party = {}
    require("src.core.game3.party").giveMon(session, G3.speciesId(VERSION == "emerald" and "SWAMPERT" or "VENUSAUR"),
      60, "PLAYER")
    -- A boss whose bag is not the ROM's, and who brings more Pokemon than
    -- there, so that the battle's show whose.
    local id = bosses[#bosses]
    for _, boss in ipairs(bosses) do
      local rom = romTeams[boss]
      if expectedSize(boss, rom, "ultra") > #rom
        and table.concat(Trainers.foeFromId(boss).items, " ") ~= romBags[boss] then id = boss end
    end
    -- With LEVEL SCALING on BOSSES too: raised first, then trained.
    ex.setOption("levelScaling", "bosses")
    local romLevel = romTeams[id] and romTeams[id][1] and romTeams[id][1].level or 0
    local foe = Trainers.foeFromId(id)
    local started, why = BattleBridge.start(Runtime._mod, game, foe, { wild = false, trainerId = id })
    check(started == true, "battle with trainer " .. id .. " started " .. tostring(why or ""))
    if started and untilTrue(function() return Battle.isActive() and Battle.getState() end, 3000) then
      local st = Battle.getState()
      local mon = st.foeParty and st.foeParty[1]
      local total = 0
      for _, k in ipairs(STATS) do total = total + (mon and mon.evs and mon.evs[k] or 0) end
      check(total == 510, "the battle's lead has 510 EVs: " .. total)
      check(mon and mon.ivs and mon.ivs.spe == 31, "the battle's lead has IVs 31")
      check(mon and mon.nature == mon.personality % 25, "its nature follows its personality")
      check(mon and mon.level >= romLevel,
        ("scaled first: level %s (ROM %s)"):format(tostring(mon and mon.level), romLevel))
      local bag = table.concat(st.trainerItems or {}, " ")
      check(bag == table.concat(foe.items, " ") and bag ~= romBags[id],
        ("the battle has the boss's bag: %s (ROM %s)"):format(bag, romBags[id]))
      local balls = 0
      for _, step in ipairs(require("src.core.game3.battle.intro_seq")._steps or {}) do
        for _, ball in ipairs(step.kind == "partybar" and step.data.enemyBalls or {}) do
          if ball ~= "empty" then balls = balls + 1 end
        end
      end
      check(balls == #st.foeParty and balls > #romTeams[id],
        ("a ball for each Pokemon it brings: %d of %d (ROM %d)"):format(balls, #st.foeParty, #romTeams[id]))
      U.shot(game, SHOTS .. "/boss_report-" .. VERSION .. SUFFIX .. "-battle.png")
      BattleBridge.finishPending("win")
      U.wait(60)
    else
      check(false, "battle became active")
    end
    ex.setOption("difficulty", "normal")
    ex.setOption("levelScaling", "off")
  end, debug.traceback)
  if not ok then check(false, "driver error: " .. tostring(err)) end
  finish()
end
