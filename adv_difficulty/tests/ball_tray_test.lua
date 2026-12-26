-- The row of balls (src/BallTray.lua): run from the repository's root with
-- luajit adv_difficulty/tests/ball_tray_test.lua.
package.path = "./?.lua;" .. package.path
local BallTray = require("adv_difficulty.src.BallTray")

local failures, checks = 0, 0
local function check(cond, msg)
  checks = checks + 1
  if not cond then failures = failures + 1; print("FAIL " .. msg) end
end

-- An engine as src/core/game3/battle/intro_seq.lua uses it: Brock's record
-- says two.
local record = { partySize = 2 }
local Trainers = {
  introStrings = function(id)
    return { wants = "wants " .. id, info = { partySize = record.partySize } }
  end,
}
local shown
local IntroSeq = {
  begin = function(st, opts)
    if opts and opts.headless then return false end
    if not st.wild then shown = Trainers.introStrings(414).info.partySize end
    return true
  end,
}

check(not BallTray.install(nil, Trainers) and not BallTray.install(IntroSeq, nil), "nothing to wrap off Gen 3")
check(BallTray.install(IntroSeq, Trainers) and BallTray.install(IntroSeq, Trainers), "installs once")

check(IntroSeq.begin({ foeParty = { 1, 2, 3, 4, 5, 6 } }) == true and shown == 6, "six brought, six balls")
check(IntroSeq.begin({ foeParty = { 1, 2 } }) and shown == 2, "the ROM's team, the ROM's balls")
check(IntroSeq.begin({ foeParty = {} }) and shown == 2, "no team to count: the record's")
check(record.partySize == 2, "the record does not change")

local strings = Trainers.introStrings(414)
check(strings.info.partySize == 2 and strings.wants == "wants 414", "outside an intro, the engine's answer")
check(IntroSeq.begin({ foeParty = { 1, 2, 3 } }, { headless = true }) == false,
  "a headless battle: the engine's answer")
check(Trainers.introStrings(414).info.partySize == 2, "and nothing is left behind")
IntroSeq.begin({ wild = true, foeParty = { 1 } })
check(Trainers.introStrings(414).info.partySize == 2, "a wild battle has no row")

print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
