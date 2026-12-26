-- Which ball SELECT throws (adv_battle/src/LastBall.lua): run from the
-- repository's root with luajit adv_battle/tests/last_ball_test.lua.
package.path = "./?.lua;" .. package.path
local LastBall = require("adv_battle.src.LastBall")
local Kit = require("shared.tests.kit")
local t = Kit.new()

local MASTER, ULTRA, GREAT, POKE, SAFARI = 1, 2, 3, 4, 5
local function row(id, qty) return { id = id, qty = qty or 5 } end
local bag = { row(MASTER, 1), row(GREAT), row(POKE), row(ULTRA) }
local store = Kit.bucket()
local last = LastBall.new(store)
local function is(rows, ball, msg)
  local got = last:current(rows)
  t.check((got and got.id) == ball, msg .. ": " .. tostring(got and got.id))
end

is(bag, GREAT, "none thrown yet: the bag's first that is not a Master Ball")
last:thrown(ULTRA)
is(bag, ULTRA, "the last one thrown")
t.check(LastBall.new(store):current(bag).id == ULTRA, "and it is in the save")
is({ row(MASTER), row(POKE), row(ULTRA, 0) }, POKE, "none of it left: the bag's first")
last:thrown(SAFARI)
is(bag, ULTRA, "a Safari Ball is not kept")
last:pick(POKE)
is(bag, POKE, "one picked by hand")
last:reset()
is(bag, POKE, "stays for the next battle")

last:pick(MASTER)
is(bag, MASTER, "a Master Ball picked by hand is ready")
last:reset()
is(bag, POKE, "for that battle only")
last:pick(MASTER)
last:thrown(MASTER)
is(bag, MASTER, "and once thrown it is the last ball")
last:reset()
is(bag, MASTER, "in the next battle too")
is({ row(POKE), row(GREAT) }, POKE, "with none left, the bag's first")
last:thrown(POKE)

is({ row(MASTER) }, nil, "only Master Balls: none by itself")
is({}, nil, "an empty bag: none")
last:thrown(nil)
is(bag, POKE, "a throw with no ball changes nothing")
t.finish()
