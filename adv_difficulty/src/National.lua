-- A boss's NATIONAL team on HARD and ULTRA (docs/dev/challenge-plan.md,
-- "Difficulty"): Pokemon of every region, each boss with a plan.
--
--   * the team is six species by their last stage, in order, the ace last
--     (src/national/Bosses.lua); the boss brings as many as its REGIONAL
--     team has, at the same levels;
--   * each comes at the stage it has at its level: by its evolutions'
--     levels, and at fixed ones for the others (National.OTHER_LEVELS).  A
--     stage the game itself gives that boss at that level is fine sooner;
--   * its moves come from its ladders (src/national/Sets.lua): in each
--     slot the first it can know at its level in the game being played
--     (src/Legal.lua), a taught one no stronger than the badges allow.  Its
--     own moves in the game and the TM its leader gives are always fine;
--   * a boss in Bosses.keepsAce keeps its REGIONAL ace, moves and all.
--
-- Pure Lua: no engine module.  Everything the game knows comes in `env`:
--   env.game, env.badges
--   env.data                   src/shared/GameData.lua's table (or a test's)
--   env.tableOf(game)          the game's table (src/Teams.lua)
local Bosses = require((...):gsub("National$", "national.Bosses"))
local Ladders = require((...):gsub("National$", "national.Sets"))
local Known = require((...):gsub("National$", "Known"))
local Legal = require((...):gsub("National$", "Legal"))
local NewMoves = require((...):gsub("National$", "NewMoves"))

local National = {}

-- Levels for the evolutions that have none, by kind (GameData's
-- `evolvesAt`), and for some species whatever their kind.
National.OTHER_LEVELS = { friendship = 15, stone = 20, trade = 30, beauty = 25 }
National.LEVELS = { CROBAT = 32, UMBREON = 22, ESPEON = 22, DRAGONITE = 50 }
-- Never as a last resort: a turn lost, or damage that needs a plan.
local function set(...)
  local out = {}
  for _, name in ipairs({ ... }) do out[name] = true end
  return out
end
National.NOT_SPARE = set("HYPER_BEAM", "FRUSTRATION", "RETURN", "HIDDEN_POWER", "SECRET_POWER", "SNORE",
  "FOCUS_PUNCH", "DREAM_EATER", "SPIT_UP", "FUTURE_SIGHT", "DOOM_DESIRE", "SKULL_BASH", "RAZOR_WIND",
  "SKY_ATTACK", "FLY", "DIVE", "SOLARBEAM", "EXPLOSION", "SELFDESTRUCT")

function National.teamOf(env, trainerId)
  local name = (Bosses.of[env.tableOf(env.game)] or {})[tonumber(trainerId) or trainerId]
  return name and Bosses.teams[name] or nil
end

-- The TM the trainer gives as a leader, or nil.
function National.leaderTm(env, trainerId)
  return (Bosses.leaderTm[env.tableOf(env.game)] or {})[trainerId]
end

-- What the ROM (after LEVEL SCALING) gives the boss: { species, level,
-- moves }, taken before the team is changed.
function National.own(party, data)
  local out = {}
  for i, mon in ipairs(party) do
    out[i] = { species = mon.species, level = mon.level, moves = data.moves(mon) }
  end
  return out
end

-- The level a species is reached at, by its line.
local function reached(species, pre, data)
  local level = National.LEVELS[species]
  if not level then
    local at, kind = data.evolvesAt(pre, species)
    level = at or National.OTHER_LEVELS[kind] or National.OTHER_LEVELS.trade
  end
  return level
end

-- The stage of `last`'s line a boss has at `level`.
function National.stage(last, level, own, data)
  local line = { last }
  for _, pre in ipairs(data.preEvolutions(last) or {}) do line[#line + 1] = pre end
  for i, species in ipairs(line) do
    for _, mon in ipairs(own) do
      if mon.species == species and mon.level <= level + 1 then return species end
    end
    local least = 1
    for j = i, #line - 1 do least = math.max(least, reached(line[j], line[j + 1], data)) end
    if least <= level then return species end
  end
  return line[#line]
end

-- Everything it may know at that fight, as a set.  Not adv_moves' new
-- moves: src/Upgrade.lua puts those in the ladders' set.
local function known(mon, trainerId, own, env)
  local data, out = env.data, Known.of(mon, env)
  for move in pairs(NewMoves.IS) do out[move] = nil end
  local tm = National.leaderTm(env, trainerId)
  if tm and Legal.how(mon.species, mon.level, tm, data) then out[tm] = true end
  for _, theirs in ipairs(own) do
    for _, move in ipairs(theirs.species == mon.species and theirs.moves or {}) do out[move] = true end
  end
  return out
end

-- The moves to fill a set with, the best first: the ladders' other ones,
-- then its strongest attacks.
local function spares(can, onLadder, data)
  local out = {}
  for move in pairs(can) do
    local power = (data.move(move) or {}).power or 0
    if onLadder[move] or (power > 1 and not National.NOT_SPARE[move]) then
      out[#out + 1] = { move = move, power = power }
    end
  end
  table.sort(out, function(a, b)
    if (onLadder[a.move] or false) ~= (onLadder[b.move] or false) then return onLadder[a.move] or false end
    if a.power ~= b.power then return a.power > b.power end
    return a.move < b.move
  end)
  return out
end

-- The four moves of a Pokemon ({ species, level }) by its line's ladders.
function National.moves(mon, last, trainerId, own, env)
  local can, list, used, onLadder = known(mon, trainerId, own, env), {}, {}, {}
  local function take(move)
    if #list >= 4 or used[move] or not can[move] then return false end
    list[#list + 1], used[move] = move, true
    return true
  end
  for _, ladder in ipairs(Ladders[last].moves) do
    local done = false
    for move in ladder:gmatch("[^/]+") do
      onLadder[move] = true
      done = done or take(move)
    end
  end
  for _, spare in ipairs(spares(can, onLadder, env.data)) do take(spare.move) end
  return list
end

-- The row of a species whose line ends in `last`, or nil without ladders for
-- that line.
function National.row(mon, last, trainerId, own, env)
  local ladders = Ladders[last]
  if not ladders then return nil end
  return { species = mon.species, ability = ladders.ability, want = ladders.want,
    moves = National.moves(mon, last, trainerId, own, env) }
end

-- Does the boss keep its REGIONAL ace?
function National.keepsAce(env, trainerId)
  return (Bosses.keepsAce[env.tableOf(env.game)] or {})[tonumber(trainerId) or trainerId] or false
end

-- Changes the REGIONAL team (party rows with names, in place) for the
-- NATIONAL one, slot by slot.  `own` is National.own's, from before.
-- Returns how many slots it has: 0 for a boss with no team here.
function National.apply(trainerId, party, own, env)
  local team = National.teamOf(env, trainerId)
  if not team then return 0 end
  local changed = National.keepsAce(env, trainerId) and #party - 1 or #party
  for slot = 1, changed do
    local was = party[slot]
    local last = slot == #party and team[#team] or team[slot]
    local species = National.stage(last, was.level, own, env.data)
    local row = National.row({ species = species, level = was.level }, last, trainerId, own, env)
    local mon = env.data.build(row, species, was.level, was)
    if mon then
      mon.adv_row = row
      party[slot] = mon
    end
  end
  return #party
end

return National
