-- The double battle side of the trainer AI simulator (tools/ai_audit.lua,
-- which loads it with AUDIT_DOUBLES=1; docs/dev/doubles-ai-plan.md).
--
-- The player's two each use, turn by turn, the move and target with the most
-- expected damage.  Every enemy decision is one row: who decided (`id`, 1 or
-- 3), at whom (`target`), and `grid`, what each of its moves takes from the
-- player's two at the lowest roll ("a:b" a move, in percent of the HP left;
-- -1 when it can't be used or nobody is there).  `partner` is what the chosen
-- move would take from the enemy's own partner at the highest roll.
return function(kit)
  local Doubles = {}

  Doubles.COLUMNS = { "game", "ai", "trainer", "class", "name", "romFlags", "flags", "turn", "act", "id",
    "eSpecies", "eLevel", "eHp", "chosen", "power", "target", "moves", "scores", "grid", "partner", "result",
    "pFainted", "eFainted", "eAlive", "into", "pHpLost" }

  local FOES, OURS = { 1, 3 }, { 0, 2 }

  -- The battler at a position while it stands, else nil.
  local function standing(run, st, id)
    local b = run.eng.State.battler(st, id)
    if not b or run.eng.State.isAbsent(st, id) or kit.hpOf(b) <= 0 then return nil end
    return b
  end

  -- Abilities that stop a type, which the damage alone does not show.
  local STOPS = { LEVITATE = 4, WATER_ABSORB = 11, VOLT_ABSORB = 13, FLASH_FIRE = 10 }

  local function share(run, st, attacker, defender, num, high)
    local row = run.R.moveRow(num)
    if row and STOPS[run.eng.Battle._adapter:abilityOf(defender)] == tonumber(row.type) then return 0 end
    return math.floor(100 * run.R.damage(st, attacker, defender, num, high) / math.max(1, kit.hpOf(defender)))
  end

  -- What a move takes from each of the player's two, as "a:b".
  local function reach(run, st, user, num, usable)
    local cells = {}
    for i, id in ipairs(OURS) do
      local target = standing(run, st, id)
      cells[i] = usable and target and share(run, st, user, target, num, false) or -1
    end
    return table.concat(cells, ":")
  end

  local function grid(run, st, user)
    local out, bad = {}, run.R.badSlots(user)
    for i = 1, 4 do
      local num = tonumber(user.mon.moves and user.mon.moves[i]) or 0
      if num ~= 0 then out[#out + 1] = reach(run, st, user, num, not bad[i]) end
    end
    return table.concat(out, ",")
  end

  -- The row of a foe's decision, written as it is made.
  function Doubles.note(run, st, id, act)
    local fight, user = run.fight, run.eng.State.battler(st, id)
    if not fight or not user or id % 2 == 0 then return end
    local row = kit.newRow(fight)
    kit.fillDecision(run.R, st, row, act)
    row.turn, row.id, row.target = fight.turn, id, act.target
    row.eSpecies, row.eLevel, row.eHp = run.R.speciesName(user.mon.species), user.mon.level, kit.pct(user)
    row.moves, row.grid = table.concat(kit.moveNames(run.R, user.mon), ","), grid(run, st, user)
    local partner = standing(run, st, 4 - id)
    if partner and act.kind == "move" and act.move then
      local move = run.R.moveRow(act.move)
      row.partner = move and share(run, st, user, partner, move.numId, true) or 0
    end
    kit.writeRow(run.out, row, Doubles.COLUMNS)
  end

  -- The slot and target with the most expected damage for one of the player's.
  local function best(run, st, user)
    local slot, at, top, bad = nil, 1, -1, run.R.badSlots(user)
    for i = 1, 4 do
      local num = tonumber(user.mon.moves and user.mon.moves[i]) or 0
      for _, id in ipairs(num ~= 0 and not bad[i] and FOES or {}) do
        local target = standing(run, st, id)
        local damage = target and run.R.expected(st, user, target, num) or -1
        if damage > top then slot, at, top = i, id, damage end
      end
    end
    return slot, at
  end

  -- Answers the open menu of one of the player's two; true when it stalled.
  function Doubles.command(run, fight)
    local st, Ui = fight.st, run.eng.Ui
    if fight.seen ~= st.turn then
      fight.seen, fight.turn = st.turn, fight.turn + 1
      if fight.turn > kit.MAX_TURNS then return true end
    end
    local id = Ui._active or 0
    local slot, at = best(run, st, run.eng.State.battler(st, id))
    Ui._pendingCommand = slot and run.eng.Commands.playerAction(st, 1, slot, id, at)
      or { kind = "move", move = "STRUGGLE", user = "player", battler = id, target = 1 }
    return false
  end

  return Doubles
end
