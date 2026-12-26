-- The ball SELECT throws: the last one thrown, or the one picked since.
--
-- It is kept in the save.  A Master Ball is kept once thrown, as any other;
-- only picked, it is ready for that battle and no more, so that SELECT does not
-- throw it by surprise.
-- With none kept, or none of it left, it is the first ball of the bag that is
-- not a Master Ball.
--
-- Pure Lua: no engine module.  `store` is mod.save; `rows` are the bag's
-- balls in its own order, { { id, qty }, ... }.
local LastBall = {}
LastBall.__index = LastBall

LastBall.KEY = "lastBall"
local MASTER, SAFARI = 1, 5

function LastBall.new(store)
  return setmetatable({ store = store }, LastBall)
end

local function find(rows, ball)
  for _, row in ipairs(rows) do
    if ball and tonumber(row.id) == ball and (tonumber(row.qty) or 0) > 0 then return row end
  end
  return nil
end

local function firstOf(rows)
  for _, row in ipairs(rows) do
    if tonumber(row.id) ~= MASTER and (tonumber(row.qty) or 0) > 0 then return row end
  end
  return nil
end

local function keep(self, ball)
  if ball ~= SAFARI then self.store:set(LastBall.KEY, ball) end
end

-- A ball was thrown, from the bag or with SELECT.
function LastBall:thrown(ball)
  self.picked = nil
  if tonumber(ball) then keep(self, tonumber(ball)) end
end

-- Another one was picked, without throwing it.
function LastBall:pick(ball)
  self.picked = ball
  if ball ~= MASTER then keep(self, ball) end
end

-- A battle is over, or one begins.
function LastBall:reset() self.picked = nil end

-- The bag's row of the ball SELECT throws now, nil for none.
function LastBall:current(rows)
  return find(rows, self.picked) or find(rows, tonumber(self.store:get(LastBall.KEY, nil))) or firstOf(rows)
end

return LastBall
