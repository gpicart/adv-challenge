-- One Pokemon of each ACE TRAINER with the ability that the later games gave
-- it, when Advance Items is installed (docs/dev/boss-abilities-plan.md): on
-- ULTRA from 6 badges and on HARD after the first League, which is when a
-- boss's whole team has them (src/BossAbilities.lua's reach).  No other
-- ordinary trainer has any.
--
-- It is the last of the team that src/abilities/Aces.lua has, with the moves
-- and the item it would have without it.
--
-- Pure Lua: what the game knows comes in `ctx`, src/OrdinaryStep.lua's.
local BossAbilities = require((...):gsub("AceAbility$", "BossAbilities"))

local AceAbility = {}

AceAbility.WORTH = require((...):gsub("AceAbility$", "abilities.Aces"))
-- By the name the game shows; the second is two of them together.
AceAbility.CLASSES = { ["COOLTRAINER"] = true, ["COOL COUPLE"] = true }

function AceAbility.applies(classId, ctx)
  local data = ctx.data
  if not data.giveAbility or not AceAbility.CLASSES[ctx.zones.className(classId) or ""] then return false end
  return BossAbilities.reach(ctx.difficulty, data.itemBadges(), data.league()) == BossAbilities.ALL
end

-- Gives it to one of `party` (rows with names, in place), which has its name
-- in `adv_later`.
function AceAbility.give(classId, party, ctx)
  if not AceAbility.applies(classId, ctx) then return end
  for slot = #party, 1, -1 do
    local mon = party[slot]
    local name = AceAbility.WORTH[mon.species]
    if name and ctx.data.laterAbilities(mon.species)[name] and ctx.data.giveAbility(mon, name) then
      mon.adv_later = name
      return
    end
  end
end

return AceAbility
