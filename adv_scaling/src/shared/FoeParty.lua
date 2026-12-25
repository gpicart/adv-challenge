-- The game's own foe (Trainers.foeFromId's, numeric rows) worked on by
-- names: its party goes through Gen3Compat's names and back, and the lead's
-- fields the battle reads from the foe follow the new first Pokemon.
local FoeParty = {}

FoeParty.LEAD_FIELDS = { "species", "level", "rawIv", "iv", "ivs", "evs", "heldItem", "moves", "personality" }

-- `change(party)` gets the rows with names and changes them in place.
--   G3              src.mods.Gen3Compat
--   itemId(name)    an item's number, for the ones partyNums does not find
--                   by name (King's Rock)
function FoeParty.edit(foe, G3, itemId, change)
  local party = G3.partyNames(foe.party)
  change(party)
  foe.party = G3.partyNums(party)
  for i, mon in ipairs(party) do
    if mon.heldItem and not foe.party[i].heldItem then foe.party[i].heldItem = itemId(mon.heldItem) end
  end
  local lead = foe.party[1]
  for _, key in ipairs(FoeParty.LEAD_FIELDS) do foe[key] = lead[key] end
  return foe
end

-- Is this a foe with a team?
function FoeParty.has(foe)
  return type(foe) == "table" and type(foe.party) == "table" and #foe.party > 0
end

return FoeParty
