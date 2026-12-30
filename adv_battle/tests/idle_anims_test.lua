-- IDLE ANIMS (adv_battle/src/IdleAnims.lua): whose turn it is, when, and what
-- the menu's end leaves.  Run from the repository's root with
-- luajit adv_battle/tests/idle_anims_test.lua.
package.path = "./?.lua;" .. package.path
local IdleAnims = require("adv_battle.src.IdleAnims")
local t = require("shared.tests.kit").new()

local function battler(status, hp) return { mon = { hp = hp or 10, status = status } } end

-- A battle on its menu, with `count` Pokemon; `run(seconds)` answers who moved.
local function battle(count)
  local now, on, log = 0, true, {}
  local presents, state = {}, { battlers = {}, absent = {} }
  for id = 0, count - 1 do presents[id], state.battlers[id] = { visible = true }, battler() end
  local own = { _active = {}, apply = function(p, sprite) p.applied = sprite end }
  function own.start(id, kind, opts)
    assert(opts.noCry and opts.st == state, "without its cry")
    log[#log + 1] = id .. kind
    own._active[presents[id]] = { species = id }
    return own._active[presents[id]]
  end
  local Ui = { _st = state, _mode = "menu", handleInput = function() return "taken" end }
  local idle = IdleAnims.new({
    Anim = { present = function(id) return presents[id] end }, BattleUi = Ui, MonAnimBattle = own,
    MonAnim = { stop = function(s) s.stopped = true end, newSprite = function(species) return { rest = species } end },
    State = { battler = function(st, id) return st.battlers[id] end },
    statusOf = function(b) return b.mon.status end, isVeiled = function(_, id) return id == 1 and state.ghost end,
    clock = function() return now end, isOn = function() return on end,
  })
  idle:install()
  local function run(seconds)
    log = {}
    for _ = 1, seconds * 60 do
      now = now + 1 / 60
      assert(Ui.handleInput() == "taken")
    end
    return table.concat(log, ",")
  end
  return { run = run, state = state, presents = presents, Ui = Ui, own = own, off = function() on = false end }
end

local one = battle(2)
t.check(one.run(2) == "", "nothing as the menu opens")
t.check(one.run(11) == "1front,0back,1front,0back", "the foe, then yours, each every six seconds")
t.check(battle(4).run(7) == "1front,2back,3front,0back", "a double battle: the four of them, as often")

local still = battle(2)
still.state.battlers[1] = battler("SLP")
t.check(still.run(13) == "0back,0back", "asleep, it stays still")
still.state.battlers[1] = battler("FRZ")
t.check(still.run(7) == "0back", "and frozen")
still.state.battlers[1] = battler("PAR")
t.check(still.run(7):find("1front", 1, true), "paralysed, it moves")
still.presents[1].substitute = true
t.check(not still.run(7):find("1front", 1, true), "not behind a SUBSTITUTE")
still.presents[1].substitute, still.presents[1].visible = nil, false
t.check(not still.run(7):find("1front", 1, true), "nor out of sight")
still.presents[1].visible, still.state.ghost = true, true
t.check(not still.run(7):find("1front", 1, true), "nor a ghost not unveiled")
still.state.ghost, still.state.absent[1] = nil, true
t.check(not still.run(7):find("1front", 1, true), "nor one that is gone")

local ends = battle(2)
ends.run(3.5)
local present = ends.presents[1]
local sprite = ends.own._active[present]
ends.Ui._mode = "target"
t.check(ends.run(4) == "" and not sprite.stopped, "none starts while a target is chosen")
ends.Ui._mode = "none"
ends.run(0.05)
t.check(sprite.stopped and not ends.own._active[present], "a move chosen: it stops")
t.check(present.applied and present.applied.rest == 1, "and is back in its place")
present.applied = nil
ends.own._active[present] = { species = 1 }
ends.run(1)
t.check(not present.applied, "the engine's own animations are let be")
ends.Ui._mode = "menu"
t.check(ends.run(2) == "", "the next turn waits again")

local off = battle(2)
off.off()
t.check(off.run(20) == "", "OFF: none")
t.finish()
