-- Driver: every ordinary trainer's team as the battle gets it, on a real
-- boot (tools/driver.sh):
--
--   VERSION=emerald|ruby|sapphire|firered|leafgreen tools/driver.sh adv_difficulty/tests/drivers/ordinary_report.lua
--
-- At NORMAL, and at HARD and ULTRA with 0, 1, 4 and 8 badges, each team is
-- built where the engine builds it (Trainers.foeFromId) and written to
-- SHOT_DIR/ordinary_report-<game>.tsv.  Checks:
--   * NORMAL, and HARD and ULTRA with no badge, leave the ROM's team as it is;
--   * at most one more Pokemon, first; each map reaches its average and is
--     not taken past it; a rematch gets none;
--   * levels stay; each species is the ROM's or grown from its line;
--   * none is out of the game's own dex before the National Dex, but for the
--     ROM's (and a second one of the same);
--   * moves: legal, four at most, one by TM at most and none before the
--     second badge, within the badges' power; the ROM's own ones stay;
--   * everyone holds an item that exists, none of luck but the ROM's;
--   * EVs at the share, IVs raised by it, a nature that fits;
--   * a real battle starts with a team that got one more.
-- Prints PASS/FAIL lines and quits with the count.
local VERSION = os.getenv("ADV_DRIVER_VERSION") or "?"
local SHOTS = os.getenv("POKEPORT_SHOT_DIR") or "/tmp"
local LUCK = { QUICK_CLAW = true, KINGS_ROCK = true, BRIGHTPOWDER = true, FOCUS_BAND = true, SCOPE_LENS = true }

local fails, checks, bad = 0, 0, {}
local function check(cond, msg)
  checks = checks + 1
  if not cond then fails = fails + 1; print("FAIL " .. VERSION .. ": " .. msg) end
  return cond
end
-- A rule over every Pokemon: counted, told once with its first case.
local function rule(cond, name, where)
  bad[name] = bad[name] or { n = 0 }
  if not cond then bad[name].n, bad[name].first = bad[name].n + 1, bad[name].first or where end
end

-- ADV_TRAINER_DEX=national: TRAINER DEX on NATIONAL (src/Foreign.lua), to
-- ordinary_report-<game>-national.tsv.
local NATIONAL = os.getenv("ADV_TRAINER_DEX") == "national"

local function boot(game, U, Runtime)
  local function untilTrue(fn)
    for _ = 1, 1500 do
      if fn() then return true end
      U.wait(1)
    end
    return false
  end
  if not check(untilTrue(function() return game.phase == "boot" and game.boot end), "boot reached") then return end
  game:_handleBootAction({ action = "new_game", name = "MAY", gender = 1 })
  if not check(untilTrue(function() return Runtime.getSession() and game.phase == "field" end), "field reached") then
    return
  end
  U.wait(60)
  return dofile(os.getenv("ADV_MODS_ROOT") .. "/shared/tests/pack.lua")(game)
end

local function setBadges(n)
  local store = require("src.core.game3.scripting.space").getStore()
  local Flags = require("src.core.game3.scripting.flags")
  for i = 1, 8 do Flags.setBadge(store, i, i <= n) end
end

-- The ordinary trainers' ids, in order.
local function ordinaryIds(Trainers, bosses)
  local ids = {}
  for id in pairs(Trainers.pack().trainers) do
    local t = Trainers.get(id)
    if t and #t.party > 0 and not bosses:isBoss(id, t.class) and not bosses:untouched(id) then ids[#ids + 1] = id end
  end
  table.sort(ids)
  return ids
end

local function sameTeam(a, b)
  if #a ~= #b then return false end
  for i, mon in ipairs(a) do
    if mon.species ~= b[i].species or mon.level ~= b[i].level or mon.heldItem ~= b[i].heldItem
      or table.concat(mon.moves or {}, ",") ~= table.concat(b[i].moves or {}, ",")
      or (mon.evs and mon.evs.hp or 0) ~= 0 then
      return false
    end
  end
  return true
end

local function checkMoves(ex, mon, own, badges, where)
  local data, machines = ex.gameData(), 0
  if own then
    rule(table.concat(mon.moves or {}, ",") == table.concat(own, ","), "the ROM's moves stay", where)
    return
  end
  local moves = data.moves(mon)
  rule(#moves >= 1 and #moves <= 4, "one to four moves", where)
  for _, move in ipairs(moves) do
    local how = ex.Legal.how(mon.species, mon.level, move, data)
    rule(how ~= nil, "legal moves", where .. " " .. move)
    if how == "machine" then
      machines = machines + 1
      rule(data.move(move).power <= ex.Sets.cap(badges), "TM power by badges", where .. " " .. move)
    end
  end
  rule(machines <= (badges >= 2 and 1 or 0), "one TM attack at most", where)
end

-- A Pokemon of another region in the place of one of theirs: some species
-- of its line is out of the game's dex.
local function isForeign(ex, mon, rom)
  if not NATIONAL or (rom.moves and #rom.moves > 0) then return false end
  local zones = ex.zones()
  if not zones.inRegional(mon.species) then return true end
  for _, pre in ipairs(ex.gameData().preEvolutions(mon.species)) do
    if not zones.inRegional(pre) then return true end
  end
  return false
end

local function checkMon(ex, mon, rom, state, where)
  local data, D = ex.gameData(), ex.Difficulty
  local line = {}
  for _, pre in ipairs(data.preEvolutions(mon.species)) do line[pre] = true end
  local ownLine = not rom or mon.species == rom.species or line[rom.species]
  if not ownLine then state.changed = state.changed + 1 end
  rule(ownLine or isForeign(ex, mon, rom), "its own line, or one of another region", where)
  rule(not rom or mon.level == rom.level, "its own level", where)
  rule(NATIONAL or ex.zones().inDex(mon.species) or (state.lead == mon.species or (rom and rom.species == mon.species)),
    "in the dex", where)
  checkMoves(ex, mon, rom and rom.moves, state.badges, where)
  rule(mon.heldItem and data.itemExists(mon.heldItem), "holds an item", where)
  rule(not LUCK[mon.heldItem or ""] or (rom and rom.heldItem == mon.heldItem), "no item of luck", where)
  local side = ex.Side.of(mon, data)
  local full, first = D.fullSpread(data.base(mon.species), side)
  local share = D.ordinaryShare(state.difficulty, state.badges)
  local want = D.atShare(full, share, first)
  local ivs = D.raiseIvs(rom and rom.ivs, rom and rom.iv, share)
  for _, key in ipairs(D.STATS) do
    rule(mon.evs[key] == want[key], "EVs at the share", where)
    rule(rom and mon.ivs[key] == ivs[key] or not rom and mon.ivs[key] >= ivs[key], "IVs raised by the share", where)
  end
  rule(mon.personality and mon.personality % 25 == D.natureFor(side, full), "a nature that fits", where)
end

local function writeTeam(file, id, t, state, map, party, extra, data)
  for i, mon in ipairs(party) do
    local evs = {}
    for _, key in ipairs({ "hp", "atk", "def", "spe", "spa", "spd" }) do evs[#evs + 1] = mon.evs[key] end
    file:write(table.concat({ id, t.className, t.name, map or "-", state.difficulty, state.badges, i,
      (extra and i == 1) and "extra" or "rom", mon.species, mon.level, mon.heldItem or "-",
      table.concat(evs, "/"), table.concat(data.moves(mon), ",") }, "\t"), "\n")
  end
end

-- Each map's average, from the sizes the teams came out with.
local function checkMaps(ex, sizes, state)
  local target, added = ex.Extras.TARGET[state.difficulty], 0
  for map, trainers in pairs(ex.zones().maps) do
    local rom, now = 0, 0
    for _, t in ipairs(trainers) do rom, now = rom + t.size, now + sizes[t.id] end
    rule(now == math.max(rom, math.ceil(target * #trainers)), "each map at its average",
      ("%s %s %d->%d of %d"):format(state.difficulty, map, rom, now, #trainers))
    added = added + now - rom
  end
  print(("%s %s %d badges: %d Pokemon added, %d changed"):format(VERSION, state.difficulty, state.badges, added,
    state.changed))
  rule((state.changed > 0) == NATIONAL, "changed on NATIONAL only", state.difficulty)
end

-- The teams of one difficulty with so many badges.
local function reportState(run, difficulty, badges)
  local ex, state, sizes = run.ex, { difficulty = difficulty, badges = badges, changed = 0 }, {}
  setBadges(badges)
  for _, id in ipairs(run.ids) do
    local party, was = run.team(id), run.rom[id]
    local more = #party - #was
    sizes[id] = #party
    if badges == 0 then
      rule(sameTeam(party, was), "no badge: the ROM's team", "#" .. id)
    else
      rule(more == 0 or (more == 1 and run.mapOf[id]), "one more at most, on a map", "#" .. id)
      state.lead = was[1].species
      for i, mon in ipairs(party) do
        checkMon(ex, mon, was[i - more], state, ("#%d %s %d %s"):format(id, difficulty, badges, mon.species))
      end
      writeTeam(run.file, id, run.Trainers.get(id), state, run.mapOf[id], party, more == 1, ex.gameData())
      if more == 1 then run.withExtra = id end
    end
  end
  if badges > 0 then checkMaps(ex, sizes, state) end
end

local function mapsById(zones)
  local mapOf = {}
  for map, trainers in pairs(zones.maps) do
    for _, t in ipairs(trainers) do mapOf[t.id] = map end
  end
  return mapOf
end

-- A real battle against a trainer who brings one more.
local function realBattle(run, game, U)
  local Battle, Bridge = require("src.core.game3.battle"), require("src.core.game3.battle_bridge")
  local id, session = run.withExtra, run.Runtime.getSession()
  require("src.core.game3.party").giveMon(session, 6, 50, "A")
  require("src.core.game3.party").giveMon(session, 9, 50, "B")
  local foe = run.Trainers.foeFromId(id)
  Bridge.start(run.Runtime._mod, game, foe, { wild = false, trainerId = id })
  for _ = 1, 600 do
    if Battle.isActive() then break end
    U.wait(1)
  end
  local st = Battle.getState()
  local got = st and st.foeParty or {}
  check(#got == #foe.party and #got == #run.rom[id] + 1, "the battle has the extra: " .. #got)
  for i, mon in ipairs(got) do
    local want = foe.party[i]
    check(tonumber(mon.species) == want.species and mon.level == want.level, "battle species " .. i)
    local first = mon.moves and mon.moves[1]
    -- One with no attack to choose (Abra) keeps its level moves.
    check(not want.moves or tonumber(type(first) == "table" and first.id or first) == want.moves[1],
      "battle moves " .. i)
  end
end

local function report(ex, game, U, Runtime)
  local G3, Trainers = require("src.mods.Gen3Compat"), require("src.core.game3.scripting.trainers")
  local run = { ex = ex, Runtime = Runtime, Trainers = Trainers, rom = {}, ids = ordinaryIds(Trainers, ex.bosses()) }
  check(#run.ids > 300, #run.ids .. " ordinary trainers")
  function run.team(id) return G3.partyNames(Trainers.foeFromId(id).party) end

  setBadges(8, Runtime)
  ex.setOption("trainerDex", NATIONAL and "national" or "regional")
  ex.setOption("difficulty", "normal")
  for _, id in ipairs(run.ids) do
    run.rom[id] = run.team(id)
    rule(sameTeam(run.rom[id], G3.partyNames(Trainers.get(id).party)), "NORMAL", "#" .. id)
  end
  run.file = io.open(SHOTS .. "/ordinary_report-" .. VERSION .. (NATIONAL and "-national" or "") .. ".tsv", "w")
  run.file:write("trainer\tclass\tname\tmap\tdifficulty\tbadges\tslot\tfrom\tspecies\tlevel\titem\tevs\tmoves\n")
  for _, difficulty in ipairs({ "hard", "ultra" }) do
    ex.setOption("difficulty", difficulty)
    run.mapOf = mapsById(ex.zones())
    for _, badges in ipairs({ 0, 1, 4, 8 }) do reportState(run, difficulty, badges) end
  end
  run.file:close()
  for name, r in pairs(bad) do check(r.n == 0, ("%s: %d, first %s"):format(name, r.n, tostring(r.first))) end
  realBattle(run, game, U)
end

return function(game)
  local U = require("tests.drivers.util")
  local ok, err = xpcall(function()
    local Runtime = require("src.core.game3.runtime")
    local ex = boot(game, U, Runtime)
    if check(ex and ex.zones, "adv_difficulty exports") then report(ex, game, U, Runtime) end
  end, debug.traceback)
  if not ok then check(false, "driver error: " .. tostring(err)) end
  print(("%s: %d/%d checks passed"):format(VERSION, checks - fails, checks))
  love.event.quit(fails == 0 and 0 or 1)
end
