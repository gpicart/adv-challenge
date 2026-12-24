-- EXP RATE (plan PR 13): the share of a battle's EXP that is paid.
--
-- Taken last, after everything the game counts (the trainer, traded and
-- Lucky Egg boosts) and after EXP SHARE's half or quarter; rounded down,
-- never below 1 when something was earned.  Pure Lua.
local ExpRate = {}

-- `amount` cut to `fraction` (nil or 1: all of it).
function ExpRate.cut(amount, fraction)
  amount = math.floor(tonumber(amount) or 0)
  if amount <= 0 or not fraction or fraction >= 1 then return amount end
  return math.max(1, math.floor(amount * fraction))
end

-- `amount` at `percent` (the option's value: "100", "75", "50" or "25").
function ExpRate.apply(amount, percent)
  return ExpRate.cut(amount, (tonumber(percent) or 100) / 100)
end

return ExpRate
