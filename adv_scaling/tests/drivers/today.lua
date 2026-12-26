-- Driver: the gym leaders on the TODAY of A Tale Across the Sea's POKéPAD, with
-- that mod's folder after this file:
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh \
--     adv_scaling/tests/drivers/today.lua ../adv-across-the-sea/adv_across_the_sea
--
-- Nothing before the champion, a row for each region after it, one leader less
-- once BROCK is beaten, and none with REMATCH on TRAINERS.
local ROW, BROCK = "GYM LEADERS", 414

-- From the map into TODAY.
local function open(D)
  local menu = require("src.ui.game3.start_menu")
  D.U.tap(D.game, "start")
  D.U.wait(30)
  for index, entry in ipairs(menu.ENTRIES) do
    if entry.id == "today" then menu.cursor = index end
  end
  D.U.tap(D.game, "a")
  D.U.wait(20)
end

local function close(D)
  for _ = 1, 2 do
    D.U.tap(D.game, "b")
    D.U.wait(20)
  end
end

-- The words of TODAY, as the game's font is asked to write them.
local function read(D, shot)
  local font, words = require("src.ui.game3.frlg_font"), {}
  open(D)
  if shot then D.shot(shot) end
  local draw = font.draw
  function font.draw(text, ...)
    words[#words + 1] = text
    return draw(text, ...)
  end
  require("src.ui.game3.stack").top().mod.draw()
  font.draw = draw
  close(D)
  return table.concat(words, "|")
end

local function winLeagues(D, sea)
  local flags, store = D.g3("scripting.flags"), D.g3("scripting.space").getStore()
  for _, row in ipairs(sea.regions()) do flags.setFlag(store, nil, row.flag("FLAG_SYS_GAME_CLEAR"), true) end
end

local function run(D)
  if not D.start() then return end
  local sea = D.game.mods.exports.adv_across_the_sea
  if not D.check(sea and sea.today, "A Tale Across the Sea is there, with its TODAY") then return end
  D.exports.setOption("rematch", "all")
  D.check(not read(D):find(ROW, 1, true), "nothing before the champion")
  winLeagues(D, sea)
  local words = read(D, "today-leaders")
  D.check(words:find("7 to fight", 1, true) and words:find("8 to fight", 1, true), "both regions: " .. words)
  local Leaders, brock = D.exports.LeaderRematch, nil
  for _, row in ipairs(sea.regions()) do
    if row.id == "kanto" then brock = row.trainer(BROCK) end
  end
  function Leaders.done(_, id) return id == brock end
  D.check(read(D, "today-one-less"):find("6 to fight", 1, true), "one less once BROCK is beaten")
  function Leaders.done() return true end
  D.check(read(D, "today-done"):find("Done", 1, true), "and done with all of them")
  D.exports.setOption("rematch", "trainers")
  D.check(not read(D):find(ROW, 1, true), "none with REMATCH on TRAINERS")
end

return function(game)
  local D = dofile(os.getenv("ADV_MODS_ROOT") .. "/adv_scaling/tests/drivers/rematch_lib.lua")(game)
  D.main(function() run(D) end)
end
