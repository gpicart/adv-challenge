-- The steps on a trainer's team (shared/FoeSteps.lua), as two mods with a
-- copy each: run from the repository's root with
-- luajit shared/tests/foe_steps_test.lua.
package.path = "./?.lua;" .. package.path
local t = require("shared.tests.kit").new()

local function copy() return dofile("shared/FoeSteps.lua") end
local function engine()
  return { foeFromId = function(id, extra) return id and { id = id, extra = extra, log = {} } or nil end }
end
local function step(name) return function(foe) foe.log[#foe.log + 1] = name end end
local function played(Trainers) return table.concat(Trainers.foeFromId(1).log, ",") end

for _, order in ipairs({ { "scaling", "difficulty" }, { "difficulty", "scaling" } }) do
  local Trainers, first = engine(), order[1] .. " first: "
  for _, name in ipairs(order) do
    t.check(copy().install(Trainers, name, step(name)), first .. name .. " installed")
  end
  t.check(played(Trainers) == "scaling,difficulty", first .. played(Trainers))
  for _, name in ipairs(order) do copy().install(Trainers, name, step(name .. "2")) end
  t.check(played(Trainers) == "scaling2,difficulty2", first .. "again, each once: " .. played(Trainers))
end

for _, name in ipairs({ "scaling", "difficulty" }) do
  local Trainers = engine()
  copy().install(Trainers, name, step(name))
  t.check(played(Trainers) == name, name .. " alone")
end

local Trainers = engine()
copy().install(Trainers, "difficulty", step("difficulty"))
copy().install(Trainers, "scaling", function() error("a test's, on purpose") end)
t.check(played(Trainers) == "difficulty", "a step that fails does not stop the other")
t.check(Trainers.foeFromId(nil) == nil, "no foe: nothing to do")
t.check(Trainers.foeFromId(7, "x").extra == "x", "the engine gets every argument")
t.check(copy().install(nil, "scaling", step("scaling")) == false, "no engine: not installed")

t.finish()
