-- Driver: the pack inside A Tale Across the Sea, where Kanto is played in
-- Emerald (tools/driver.sh):
--
--   EMERALD_ROM=<path> tools/driver.sh shared/tests/drivers/regions.lua \
--     ../adv-across-the-sea/adv_across_the_sea
--
-- FireRed has to be imported in the same identity already.  Checks that
-- Kanto's bosses have FireRed's written teams and Hoenn's still Emerald's,
-- on REGIONAL and NATIONAL; that the other trainers go by their own region's
-- dex; what a first leader brings to a team of the second region's level;
-- LEVEL CAP over the badges of both; WILD SCALING on a route of Kanto; and
-- REMATCH there, with a trainer and with Brock.  Prints PASS/FAIL lines and
-- quits with the count.
local D, G3, kanto, hoenn, third -- the third: Johto, once that mod has it

local WRITTEN = { GRUNT = true, ADMIN = true } -- their teams are written, of no dex

local function names(id)
  local foe = D.g3("scripting.trainers").foeFromId(id)
  return G3.partyNames(foe.party), foe
end

local function species(party)
  local out = {}
  for i, mon in ipairs(party) do out[i] = mon.species end
  return table.concat(out, " ")
end

local function describe(party)
  local out = {}
  for i, mon in ipairs(party) do
    out[i] = ("%s %d (%s) %s"):format(mon.species, mon.level, mon.heldItem or "-", table.concat(mon.moves or {}, "/"))
  end
  return table.concat(out, "; ")
end

local function set(options)
  for key, value in pairs(options) do D.exports.setOption(key, value) end
end

local function badges(region, count)
  for i = 1, 8 do region.setBadge(i, i <= count) end
end

local function league(region, on)
  D.g3("scripting.flags").setFlag(D.g3("scripting.space").getStore(), nil, region.flag("FLAG_SYS_GAME_CLEAR"), on)
end

-- The written moves a team brings, of a boss's rows.
local function writtenMoves(party, rows)
  local count = 0
  for i, row in ipairs(rows) do
    if party[i] and table.concat(party[i].moves or {}, " ") == table.concat(row.moves or {}, " ") then
      count = count + 1
    end
  end
  return count
end

-- The rival of both regions, where that mod has him: trained, and nobody more
-- than he brings himself.
local function sharedRival()
  local id, count = 15001, 0
  local row = D.g3("scripting.trainers").get(id)
  if not row then return print("no shared rival in this adv_across_the_sea") end
  local party = names(id)
  for _, mon in ipairs(party) do
    for _, n in pairs(mon.evs or {}) do count = count + n end
  end
  D.check(D.exports.bosses():isBoss(id, row.class) and count == 510 * #party, "the shared rival: " .. describe(party))
  D.check(#party == #row.party, "with his own Pokemon")
end

local function bosses()
  local Teams, National = D.exports.Teams, D.exports.National
  local brock, roxanne = kanto.trainer("TRAINER_LEADER_BROCK"), hoenn.trainer("TRAINER_ROXANNE_1")
  local rom = species((names(brock)))
  set({ difficulty = "ultra" })
  local party = names(brock)
  D.check(#party == 6 and writtenMoves(party, Teams.of("firered", 414)) > 0, "Brock on ULTRA: " .. describe(party))
  D.check(#names(roxanne) == 6, "Roxanne on ULTRA: " .. describe(names(roxanne)))
  for _, name in ipairs({ "RIVAL_ROUTE22_EARLY_SQUIRTLE", "BOSS_GIOVANNI", "ELITE_FOUR_LORELEI",
      "CHAMPION_FIRST_SQUIRTLE" }) do
    D.check(#names(kanto.trainer("TRAINER_" .. name)) == 6, name .. ": six on ULTRA")
  end
  sharedRival()
  local lab = names(kanto.trainer("TRAINER_RIVAL_OAKS_LAB_SQUIRTLE"))
  local evs = 0
  for _, n in pairs(lab[1].evs or {}) do evs = evs + n end
  D.check(#lab == 1 and evs == 0, "Oak's lab stays the game's")
  set({ trainerDex = "national" })
  local national = names(brock)
  D.check(#national == 6 and species(national) ~= species(party), "Brock on NATIONAL: " .. describe(national))
  D.check(National.teamOf({ game = "firered", tableOf = Teams.tableOf }, 414) ~= nil, "his is a FireRed team")
  set({ trainerDex = "regional", difficulty = "normal" })
  D.check(species((names(brock))) == rom, "Brock on NORMAL: the game's " .. rom)
end

-- Trainers who are not bosses, by their region.
local function ordinary()
  set({ difficulty = "ultra" })
  badges(hoenn, 3)
  local Dex, trainers = D.g3("dex"), D.g3("scripting.trainers").pack().trainers
  local zones = { [kanto] = D.exports.zones(kanto), [hoenn] = D.exports.zones(hoenn) }
  for region, own in pairs(zones) do
    local count, out, extras = 0, 0, 0
    local inRegional = Dex.inRegional
    for id, row in pairs(trainers) do
      if own.mapOf(id) then
        count = count + 1
        local party, given = names(id), {}
        for _, mon in ipairs(row.party) do given[G3.speciesName(tonumber(mon.species))] = true end
        extras = extras + (#party > #row.party and 1 or 0)
        for _, mon in ipairs(WRITTEN[row.name] and {} or party) do
          if not given[mon.species] and not inRegional(G3.speciesId(mon.species), region.game) then
            out = out + 1
            print("out of the dex:", id, row.name, mon.species)
          end
        end
        if not region.owns(own.mapOf(id)) then D.check(false, id .. " on another region's map") end
      end
    end
    D.check(count > 200 and extras > 10,
      ("%s: %d trainers on its maps, %d with one more"):format(region.id, count, extras))
    D.check(out == 0, ("%s: %d Pokemon put in from out of its dex"):format(region.id, out))
  end
  badges(hoenn, 0)
  set({ difficulty = "normal" })
end

-- The second region's first leader, met with a team of Lv 60.
local function late()
  D.party(3)
  badges(hoenn, 8)
  league(hoenn, true)
  set({ levelScaling = "all" })
  for _, difficulty in ipairs({ "normal", "hard", "ultra" }) do
    set({ difficulty = difficulty })
    for _, name in ipairs({ "LEADER_BROCK", "RIVAL_ROUTE22_EARLY_SQUIRTLE" }) do
      local party = names(kanto.trainer("TRAINER_" .. name))
      local weak = false
      for _, mon in ipairs(party) do
        weak = weak or mon.moves[1] == "TACKLE" or mon.moves[1] == "ROCK_TOMB"
      end
      D.check(party[#party].level >= 60 and (difficulty == "normal" or not weak),
        ("%s late on %s: %s"):format(name, difficulty, describe(party)))
    end
  end
  set({ levelScaling = "off", difficulty = "normal" })
end

-- No badge and no champion again.
local function none()
  for _, region in ipairs({ kanto, hoenn }) do
    league(region, false)
    badges(region, 0)
  end
  D.check(D.exports.levelCap() == 15, "none, in Hoenn: " .. tostring(D.exports.levelCap()))
  set({ levelCap = "off" })
end

local function cap()
  local exports = D.exports
  set({ levelCap = "on" })
  local first = exports.levelCap()
  D.check(first and first >= 60, "after Hoenn's champion: " .. tostring(first))
  local last = first
  for i = 1, 8 do
    badges(kanto, i)
    local now = exports.levelCap()
    D.check(now and now > last, ("and %d badges of Kanto: %s"):format(i, tostring(now)))
    last = now or last
  end
  league(kanto, true)
  local after = exports.levelCap()
  if third then
    D.check(after and after > last, "both champions, Johto's to go: " .. tostring(after))
    return none()
  end
  D.check(after == nil, "both champions: no cap")
  none()
end

local function wild()
  set({ wildScaling = "on" })
  local Warp, Map = D.g3("warp"), D.g3("map")
  Warp.request(D.g3("runtime")._mod, D.game, "FR_ROUTE_1", 12, 20, "down")
  D.untilTrue(function() return Map.current == "FR_ROUTE_1" and not Warp.isBusy() end)
  local encounter = { species = G3.speciesId("PIDGEY"), level = 3 }
  D.check(D.exports.WildLevels.apply(encounter, {}, D.exports.wildOptions()) and encounter.level >= 45,
    "a Pidgey of Route 1 with a team of Lv 60: Lv " .. encounter.level)
  D.check(#D.exports.gameData().levelMoves("PIDGEY") > 0, "and its data is there")
  set({ wildScaling = "off" })
end

-- One battle again: `who` is what the check says.
local function again(target, who, wanted)
  if not D.check(target and D.goTo(target), "next to " .. who) then return end
  if not D.check(D.asked(), who .. " asks") then return end
  local seen = D.fight()
  D.check(seen and seen.over and wanted(seen), ("%s fights again: Lv %s"):format(who, seen and seen.top))
end

local function rematch()
  for id in pairs(D.g3("scripting.trainers").pack().trainers) do D.beat(id) end
  D.party(3, 332) -- Aerial Ace
  set({ rematch = "all" })
  again(D.find(function(row, id) return kanto.ownTrainer(id) and tonumber(row.type or 0) == 0 end, "FR_ROUTE_3"),
    "a trainer of Route 3", function(seen) return seen.top >= 55 end)
  local gym = "FR_PEWTER_CITY_GYM"
  local brock = D.find(function(_, id) return id == kanto.trainer("TRAINER_LEADER_BROCK") end, gym)
  if not D.check(brock and D.goTo(brock), "next to Brock") then return end
  set({ rematch = "off" })
  for _ = 1, 3 do D.asked() end -- his TM
  set({ rematch = "all" })
  league(hoenn, true)
  D.check(D.asked() == false, "Hoenn's champion is not Kanto's: no question")
  league(kanto, true)
  again(brock, "Brock", function(seen) return #seen.team == 6 and seen.top == 62 end)
  D.check(D.asked() == false, "once a day")
end

local function regions()
  local out = {}
  local sea = D.game.mods.exports.adv_across_the_sea
  for _, row in ipairs(sea.regions()) do out[row.id] = row end
  third = sea.drawnRegions and sea.drawnRegions()[1]
  return out.kanto, out.hoenn
end

return function(game)
  D = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_scaling/tests/drivers/rematch_lib.lua")(game)
  D.main(function()
    if not D.start() then return end
    G3 = require("src.mods.Gen3Compat")
    kanto, hoenn = regions()
    for _, part in ipairs({ bosses, ordinary, late, cap, wild, rematch }) do
      local ok, why = xpcall(part, debug.traceback)
      if not ok then D.check(false, why) end
    end
  end)
end
