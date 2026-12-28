-- Driver: each part of the pack with and without the others, on the real
-- game (tools/driver.sh).  DRIVER_MODS says which are installed (ADV_PARTS
-- when they come from the built zips, as extra folders):
--
--   DRIVER_MODS="adv_scaling adv_exp" VERSION=emerald tools/driver.sh shared/tests/drivers/parts.lua
--
-- With every option of the installed parts on, one badge and three Lv 60
-- Pokemon: the CHALLENGE page has their rows and no more; a trainer battle, a
-- wild one and a rematch have what each installed part gives and nothing of
-- the others (docs/dev/split-plan.md, "Each one alone").  Prints PASS/FAIL
-- lines and quits with the count.
local PARTS = {
  adv_difficulty = { "TRAINER AI", "DIFFICULTY", "TRAINER DEX" },
  adv_scaling = { "LEVEL SCALING", "WILD SCALING", "SCALE FROM", "REMATCH" },
  adv_exp = { "LEVEL CAP", "EXP SHARE", "EXP RATE", "CATCH EXP" },
}
local ORDER = { "TRAINER AI", "DIFFICULTY", "TRAINER DEX", "LEVEL SCALING", "WILD SCALING", "SCALE FROM",
  "LEVEL CAP", "EXP SHARE", "EXP RATE", "CATCH EXP", "REMATCH" }
local ON = { trainerAi = "game", difficulty = "hard", levelScaling = "all", wildScaling = "on",
  rematch = "trainers", levelCap = "on" }
local ORDINARY = { [0] = true, [1] = true, [2] = true }
local LEVEL = 60

local installed = {}
local names = os.getenv("ADV_PARTS") or os.getenv("DRIVER_MODS") or ""
for id in names:gmatch("%S+") do installed[id] = PARTS[id] ~= nil end

local function wantedRows()
  local there, rows = {}, {}
  for id, labels in pairs(PARTS) do
    for _, label in ipairs(labels) do there[label] = installed[id] end
  end
  for _, label in ipairs(ORDER) do if there[label] then rows[#rows + 1] = label end end
  return table.concat(rows, ",")
end

local function page(D)
  local rows = require("src.mods.Runtime").call("ui.options.rows", function(_, list) return list end, D.game, {})
  local labels = {}
  for _, row in ipairs(rows) do
    if tostring(row.id):find("^adv_challenge%.") then labels[#labels + 1] = row.label end
  end
  D.check(table.concat(labels, ",") == wantedRows(), "the page's rows: " .. table.concat(labels, ","))
  local groups = 0
  for _, group in ipairs(require("src.ui.game3.option_rows").GROUPS) do
    if group.id == "group.adv_challenge" then groups = groups + 1 end
  end
  D.check(groups == 1, "one CHALLENGE page")
end

local function turnOn(D)
  for key, value in pairs(ON) do
    if D.exports.has(key) then D.exports.setOption(key, value) end
  end
end

local function total(evs)
  local sum = 0
  for _, n in pairs(evs or {}) do sum = sum + n end
  return sum
end

local function trained(seen)
  for _, mon in ipairs(seen.team) do if total(mon.evs) > 0 then return true end end
  return false
end

-- A battle won with the party's EXP before and after it.
local function fought(D, name, fight)
  local lead = D.session.party[1]
  local before = lead.exp
  local seen = fight()
  if not D.check(seen and seen.over, name .. ": fought to its end") then return nil end
  if installed.adv_exp then
    D.check(lead.exp == before, name .. ": over the cap, no EXP")
  else
    D.check(lead.exp > before, name .. ": the game's EXP")
  end
  return seen
end

-- `rom`: the top level the game gives the team.
local function checkTeam(D, name, seen, rom)
  local want = installed.adv_scaling and LEVEL - 5 or rom
  D.check(seen.top == want, ("%s: tops at %d, want %d"):format(name, seen.top, want))
  D.check(trained(seen) == (installed.adv_difficulty == true),
    name .. (installed.adv_difficulty and ": trained by HARD" or ": untrained"))
end

local function romTop(D, id)
  local top = 0
  for _, mon in ipairs(D.g3("scripting.trainers").get(id).party) do top = math.max(top, mon.level) end
  return top
end

local function trainer(D)
  local seen = fought(D, "trainer", function()
    D.check(D.asked() == nil, "trainer: not beaten, no question")
    return D.battle()
  end)
  if not seen then return end
  checkTeam(D, "trainer", seen, romTop(D, seen.id))
  if installed.adv_difficulty then
    local last = D.exports.lastAiFlags()
    D.check(last and last.trainerId == seen.id and last.level == "sharp", "trainer: HARD plays SHARP")
  end
end

local function rematch(D)
  D.party(3)
  if not installed.adv_scaling then return D.check(D.asked() == false, "beaten: only their line") end
  if not D.check(D.asked(), "beaten: \"Battle again?\"") then return end
  local seen = fought(D, "rematch", D.fight)
  if seen then checkTeam(D, "rematch", seen) end
end

local function wild(D)
  D.party(3)
  local seen = fought(D, "wild", function()
    -- Sudowoodo: no map's grass, water or fishing has it.
    local foe = { species = 185, level = 8 }
    D.g3("battle_bridge").startWild(D.g3("runtime")._mod, D.game, foe, { wildScripted = true })
    return D.battle()
  end)
  local want = installed.adv_scaling and LEVEL - 10 or 8
  if seen then D.check(seen.top == want, ("wild: Lv %d, want %d"):format(seen.top, want)) end
end

return function(game)
  local D = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_scaling/tests/drivers/rematch_lib.lua")(game)
  D.main(function()
    if not D.start() then return end
    for id in pairs(PARTS) do
      local there = game.mods.exports[id] ~= nil
      D.check(there == (installed[id] == true), id .. (there and " there" or " not there"))
    end
    page(D)
    turnOn(D)
    D.g3("scripting.flags").setBadge(D.g3("scripting.space").getStore(), 1, true)
    D.party(3)
    local single = D.find(function(row) return ORDINARY[tonumber(row.type)] end,
      D.PREFIX .. (D.PREFIX == "FR_" and "ROUTE_3" or "ROUTE102"))
    if not D.check(single and D.goTo(single), "next to a trainer") then return end
    trainer(D)
    rematch(D)
    wild(D)
  end)
end
