-- Driver: the abilities of the later games on bosses, by difficulty, badges
-- and League (src/BossAbilities.lua), on a real boot (tools/driver.sh), with
-- Advance Items given after the driver or without it:
--
--   VERSION=emerald|... tools/driver.sh adv_difficulty/tests/drivers/boss_abilities.lua [<adv-moves>/adv_items]
--
-- For the run every species that can have one is in the list, so each step
-- shows on every boss.  Then the real list must be of abilities its species
-- have, one real battle must have them out, and each boss must show its
-- signature, with moves it can have there.  Of the ordinary trainers only ACE
-- TRAINERS have one, one each.  Without Advance Items nobody has any.
local VERSION = os.getenv("ADV_DRIVER_VERSION") or "?"
local U = require("tests.drivers.util")
local fails, checks = 0, 0
local G3, Trainers, Flags, store

local function check(cond, msg)
  checks = checks + 1
  if not cond then fails = fails + 1 end
  print((cond and "PASS " or "FAIL ") .. VERSION .. ": " .. msg)
end

local STEPS = {
  { "normal", 8, true, "none" }, { "hard", 5, false, "none" }, { "hard", 6, false, "one" }, { "hard", 8, true, "all" },
  { "ultra", 2, false, "none" }, { "ultra", 3, false, "one" }, { "ultra", 6, false, "all" },
}

local function setWorld(badges, league)
  for i = 1, 8 do Flags.setBadge(store, i, i <= badges) end
  local id = Flags.forVersion(require("src.core.game3.profile").active().id).IDS.FLAG_SYS_GAME_CLEAR
  Flags.setFlag(store, nil, id, league)
end

-- Every species with the first by name of those it can have.
local function everybody(later)
  local list = {}
  for number = 1, 411 do
    local names, species = {}, G3.speciesName(number)
    for name in pairs(species and later(species) or {}) do names[#names + 1] = name end
    table.sort(names)
    if names[1] then list[species] = names[1] end
  end
  return list
end

local function bossIds(bosses)
  local out = {}
  for id in pairs(Trainers.pack().trainers) do
    local row = Trainers.get(id)
    if row and #row.party > 0 and bosses:isBoss(id, row.class) and not bosses:untouched(id) then out[#out + 1] = id end
  end
  table.sort(out)
  return out
end

-- How many of a team have one, and how many could.
local function count(foe, list)
  local have, could = 0, 0
  for _, row in ipairs(foe.party) do
    if row.advHidden or row.advSecond then have = have + 1 end
    if list[G3.speciesName(row.species)] then could = could + 1 end
  end
  return have, could
end

local function steps(ex, ids, list, installed)
  for _, step in ipairs(STEPS) do
    ex.setOption("difficulty", step[1])
    setWorld(step[2], step[3])
    local wrong, total = nil, 0
    for _, id in ipairs(ids) do
      local have, could = count(Trainers.foeFromId(id), list)
      local want = not installed and 0 or ({ none = 0, one = math.min(1, could), all = could })[step[4]]
      total = total + have
      if have ~= want then wrong = ("trainer %d has %d, not %d"):format(id, have, want) end
    end
    check(not wrong, ("%s, %d badges%s: %s, %d in %d bosses%s"):format(step[1], step[2],
      step[3] and " and the League" or "", step[4], total, #ids, wrong and "; " .. wrong or ""))
  end
end

local function battle(game, ids)
  local Bridge, Battle = require("src.core.game3.battle_bridge"), require("src.core.game3.battle")
  local State, slot = require("src.core.game3.battle.state"), game.mods.exports.adv_items.abilities.slot
  local session = require("src.core.game3.runtime").getSession()
  require("src.core.game3.party").giveMon(session, 150, 70)
  local foe = Trainers.foeFromId(ids[#ids])
  assert(Bridge.start(nil, game, foe, { headless = true, autoFight = false, fade = false }))
  local st, out = Battle.getState(), 0
  for i, row in ipairs(foe.party) do
    local own = slot:later({ species = row.species, advHidden = row.advHidden, advSecond = row.advSecond })
    local battler = State.makeBattler(st.foeParty[i], "enemy", { partyIndex = i, st = st })
    if own and battler.ability == own then out = out + 1 end
  end
  local have = count(foe, {})
  check(have > 0 and out == have, ("%d of %d out in a real battle"):format(out, have))
  Bridge.finishPending("win")
end

-- What is wrong with a boss's Pokemon that has a later ability: moves it cannot
-- know there, twice the same, or not four.  Only of those the list gives moves:
-- the others have the ones of their team.
local function badMoves(ex, tableName, row)
  local data, seen, n = ex.gameData(), {}, 0
  local species = G3.speciesName(row.species)
  local entry = ex.BossAbilities.entryFor(species, tableName)
  if type(entry) ~= "table" or entry.only and entry.only ~= tableName then return nil end
  for _, id in ipairs(row.moves) do
    local move = G3.moveName(id)
    if move then
      if seen[move] or not ex.Legal.how(species, row.level, move, data) then return species .. " " .. move end
      seen[move], n = true, n + 1
    end
  end
  return n ~= 4 and species .. " has " .. n or nil
end

-- The real list on the real tables, at 3 badges (one each) and at 8 (all).
local function realList(ex, Teams, ids)
  local evolutions = ex.gameData().evolutions
  ex.setOption("difficulty", "ultra")
  for _, badges in ipairs({ 3, 8 }) do
    setWorld(badges, false)
    local bosses, have, wrong = 0, 0, nil
    for _, id in ipairs(ids) do
      local want, foe = Teams.signatureOf(VERSION, id), Trainers.foeFromId(id)
      local got = {}
      for _, row in ipairs(foe.party) do
        if row.advHidden or row.advSecond then
          got[#got + 1], have = G3.speciesName(row.species), have + 1
          wrong = wrong or badMoves(ex, Teams.tableOf(VERSION), row)
        end
      end
      if want then
        bosses = bosses + 1
        local itsOwn = #got == 1 and Teams.evolvedFrom(evolutions, want, got[1])
        if badges == 3 and not itsOwn then
          wrong = wrong or ("trainer %d: %s, not %s"):format(id, table.concat(got, " "), want)
        end
      end
    end
    check(not wrong and (have > 0) == (bosses > 0), ("the real list, %d badges: %d in %d bosses%s"):format(badges,
      have, bosses, wrong and "; " .. wrong or ""))
  end
end

-- The ACE TRAINERS and the rest of the ordinary ones (src/AceAbility.lua): how
-- many have one, and what is wrong.
local function ordinary(ex)
  local bosses, aces, wrong = ex.bosses(), 0, nil
  for id in pairs(Trainers.pack().trainers) do
    local row = Trainers.get(id)
    if row and #row.party > 0 and not bosses:isBoss(id, row.class) then
      local have = count(Trainers.foeFromId(id), {})
      local ace = ex.AceAbility.CLASSES[ex.zones().className(row.class) or ""]
      if have > (ace and 1 or 0) then wrong = ("trainer %d has %d"):format(id, have) end
      aces = aces + have
    end
  end
  return aces, wrong
end

local function aceSteps(ex, installed)
  for species, name in pairs(installed and ex.AceAbility.WORTH or {}) do
    check(ex.gameData().laterAbilities(species)[name], "ACE TRAINERS: " .. species .. " can have " .. name)
  end
  for _, step in ipairs(STEPS) do
    if step[1] ~= "normal" and (step[4] == "all" or step[2] >= 5) then
      ex.setOption("difficulty", step[1])
      setWorld(step[2], step[3])
      local aces, wrong = ordinary(ex)
      local right = not wrong and (aces > 0) == (installed and step[4] == "all")
      check(right, ("ACE TRAINERS, %s, %d badges%s: %d%s"):format(step[1], step[2],
        step[3] and " and the League" or "", aces, wrong and "; " .. wrong or ""))
    end
  end
end

local function run(game)
  G3, Trainers = require("src.mods.Gen3Compat"), require("src.core.game3.scripting.trainers")
  Flags, store = require("src.core.game3.scripting.flags"), require("src.core.game3.scripting.space").getStore()
  local ex = assert(game.mods.exports.adv_difficulty, "adv_difficulty did not load")
  local data, Abilities, installed = ex.gameData(), ex.BossAbilities, game.mods.exports.adv_items ~= nil
  local real, list, ids = Abilities.WORTH, {}, bossIds(ex.bosses())
  check((data.laterAbilities ~= nil) == installed, "asked only of Advance Items")
  if installed then list = everybody(data.laterAbilities) end
  for species, entry in pairs(installed and real or {}) do
    local name = type(entry) == "table" and entry[1] or entry
    check(data.laterAbilities(species)[name], species .. " can have " .. name)
  end
  local tables, worthIn = Abilities.TABLES, Abilities.WORTH_IN
  Abilities.WORTH_IN = {}
  Abilities.WORTH, Abilities.TABLES = list, setmetatable({}, { __index = function() return true end })
  steps(ex, ids, list, installed)
  if installed then battle(game, ids) end
  Abilities.WORTH, Abilities.TABLES, Abilities.WORTH_IN = real, tables, worthIn
  if installed then realList(ex, ex.Teams, ids) end
  aceSteps(ex, installed)
end

return function(game)
  for _ = 1, 900 do
    if game.phase == "boot" and game.boot then break end
    U.wait(1)
  end
  game:_handleBootAction({ action = "new_game", name = "ADV" })
  U.wait(240)
  local ok, err = xpcall(run, debug.traceback, game)
  if not ok then check(false, "driver error: " .. tostring(err)) end
  print(("%s: %d/%d checks passed"):format(VERSION, checks - fails, checks))
  love.event.quit(fails == 0 and 0 or 1)
end
