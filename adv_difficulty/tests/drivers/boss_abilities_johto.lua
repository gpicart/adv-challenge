-- Driver: Johto's bosses with their abilities of the later games
-- (src/BossAbilities.lua), run from A Tale Across the Sea's repository, on
-- Emerald, with adv_difficulty, adv_scaling and Advance Items after it:
--
--   VERSION=emerald tools/driver.sh <here>/boss_abilities_johto.lua <mods>
--
-- Each boss shows its signature alone where one goes, all that the list gives it
-- where all go, and no move it cannot have.  CLAIR has none.
local U = require("tests.drivers.util")
local FIRST, LAST = 12001, 12500 -- the numbers of that mod's trainers
local fails, checks = 0, 0
local G3, Trainers, Flags, store, ex, data

local function check(cond, msg)
  checks = checks + 1
  if not cond then fails = fails + 1 end
  print((cond and "PASS " or "FAIL ") .. msg)
end

local STEPS = {
  { "normal", 8, true, "none" }, { "hard", 5, false, "none" }, { "hard", 6, false, "one" }, { "hard", 8, true, "all" },
  { "ultra", 2, false, "none" }, { "ultra", 3, false, "one" }, { "ultra", 6, false, "all" },
}

-- Hoenn's badges: the count is of all regions.
local function setWorld(badges, league)
  for i = 1, 8 do Flags.setBadge(store, i, i <= badges) end
  local id = Flags.forVersion(require("src.core.game3.profile").active().id).IDS.FLAG_SYS_GAME_CLEAR
  Flags.setFlag(store, nil, id, league)
end

-- { { id, key } } of the bosses with a name in the johto table.
local function johtoBosses()
  local out, bosses = {}, ex.bosses()
  for id = FIRST, LAST do
    local ok, row = pcall(Trainers.get, id)
    if ok and row and row.party and #row.party > 0 and bosses:isBoss(id, row.class) then
      local key = ex.Teams.keyOf("johto", row.name, row.party)
      if ex.Teams.of("johto", key) or ex.Teams.signatureOf("johto", key) then out[#out + 1] = { id = id, key = key } end
    end
  end
  return out
end

-- The species of a team that have one, and how many the list gives one to.
local function look(foe)
  local have, listed, bad = {}, 0, nil
  for _, mon in ipairs(G3.partyNames(foe.party)) do
    if ex.BossAbilities.entryFor(mon.species, "johto") then listed = listed + 1 end
    if mon.advHidden or mon.advSecond then
      have[#have + 1] = mon.species
      for _, move in ipairs(data.moves(mon)) do
        if not ex.Legal.how(mon.species, mon.level, move, data) then bad = mon.species .. " " .. move end
      end
    end
  end
  return have, listed, bad
end

-- What is wrong with a boss at a step, or nil.
local function wrongAt(boss, step, installed)
  local have, listed, bad = look(Trainers.foeFromId(boss.id))
  local signature = ex.Teams.signatureOf("johto", boss.key)
  local got = table.concat(have, " ")
  if bad then return bad end
  if step == "none" or not installed or boss.key == "CLAIR" then return got ~= "" and got or nil end
  if step == "all" then return #have ~= listed and got or nil end
  if signature then return got ~= signature and ("%s, not %s"):format(got, signature) or nil end
end

local function run(game)
  G3, Trainers = require("src.mods.Gen3Compat"), require("src.core.game3.scripting.trainers")
  Flags, store = require("src.core.game3.scripting.flags"), require("src.core.game3.scripting.space").getStore()
  ex = assert(game.mods.exports.adv_difficulty, "adv_difficulty did not load")
  assert(game.mods.exports.adv_across_the_sea, "A Tale Across the Sea did not load")
  data = ex.gameData()
  local bosses, installed = johtoBosses(), game.mods.exports.adv_items ~= nil
  check(#bosses >= 25, #bosses .. " bosses")
  for _, step in ipairs(STEPS) do
    ex.setOption("difficulty", step[1])
    setWorld(step[2], step[3])
    local wrong
    for _, boss in ipairs(bosses) do
      local what = wrongAt(boss, step[4], installed)
      if what then wrong = boss.key .. ": " .. what end
    end
    check(not wrong, ("%s, %d badges%s: %s%s"):format(step[1], step[2], step[3] and " and the League" or "", step[4],
      wrong and "; " .. wrong or ""))
  end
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
  print(("johto: %d/%d checks passed"):format(checks - fails, checks))
  love.event.quit(fails == 0 and 0 or 1)
end
