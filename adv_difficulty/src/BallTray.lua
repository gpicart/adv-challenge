-- The row of balls before a trainer's battle.
--
-- The engine draws as many as the trainer's record says (Trainers.info's
-- partySize, the ROM's team), not as many as the foe brings: with a team
-- grown by HARD or ULTRA, Brock showed two and sent out six.  While a battle's
-- intro is built (src/core/game3/battle/intro_seq.lua), the record's answer
-- takes the size of the team in the battle.
local BallTray = {}

-- Wraps IntroSeq.begin and the Trainers.introStrings it asks, once.  False
-- off a Gen 3 boot.
function BallTray.install(IntroSeq, Trainers)
  if type(IntroSeq) ~= "table" or type(IntroSeq.begin) ~= "function" then return false end
  if type(Trainers) ~= "table" or type(Trainers.introStrings) ~= "function" then return false end
  if IntroSeq._advChallengeBegin then return true end
  local begin, introStrings = IntroSeq.begin, Trainers.introStrings
  local size -- of the team whose intro is being built, nil outside of it
  IntroSeq._advChallengeBegin = begin
  IntroSeq.begin = function(st, ...)
    local party = type(st) == "table" and not st.wild and st.foeParty
    size = party and #party > 0 and #party or nil
    local started = begin(st, ...)
    size = nil
    return started
  end
  -- `info` is a table of this one call, not the trainer's record.
  Trainers.introStrings = function(...)
    local strings = introStrings(...)
    if size and strings and strings.info then strings.info.partySize = size end
    return strings
  end
  return true
end

return BallTray
