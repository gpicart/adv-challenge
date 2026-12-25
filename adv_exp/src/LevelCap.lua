-- LEVEL CAP (plan PR 12): the party stops at the level of the next gym
-- leader's ace, read from the ROM's own team.
--
--   * badges 0 to 7: the ace of the leader the badge count says is next
--     (the ROM's order);
--   * 8 badges: the champion's ace, for the whole League (the owner's pick:
--     the Elite Four is fought in a row, the margin is welcome);
--   * after the champion (FLAG_SYS_GAME_CLEAR): no cap.
-- At the cap a battle pays no EXP (EXP stops at the cap's first point, so
-- the game shows no "gained" line), and a Rare Candy has no effect.  EVs
-- are still earned.  The Day-Care is left alone.
--
-- Where: src/core/game3/battle/experience.lua `Experience.apply`, only
-- while `Experience.awardFoe` pays a battle (the Day-Care calls apply too),
-- and src/core/game3/item_use.lua `ItemUse.useRareCandy`; both wrapped once
-- (permission engine_internals).
local LevelCap = {}

-- The eight leaders in the ROM's order and the champion, by pret's
-- constant names per game (Constants.gameKey: sapphire reads ruby's,
-- leafgreen firered's).  FireRed/LeafGreen's champion has three teams (by
-- the player's starter): the highest ace of the three.
LevelCap.LEADERS = {
  emerald = { "ROXANNE_1", "BRAWLY_1", "WATTSON_1", "FLANNERY_1", "NORMAN_1", "WINONA_1",
    "TATE_AND_LIZA_1", "JUAN_1" },
  ruby = { "ROXANNE", "BRAWLY", "WATTSON", "FLANNERY", "NORMAN", "WINONA", "TATE_AND_LIZA", "WALLACE" },
  firered = { "LEADER_BROCK", "LEADER_MISTY", "LEADER_LT_SURGE", "LEADER_ERIKA", "LEADER_KOGA",
    "LEADER_SABRINA", "LEADER_BLAINE", "LEADER_GIOVANNI" },
}
LevelCap.CHAMPION = {
  emerald = { "WALLACE" },
  ruby = { "STEVEN" },
  firered = { "CHAMPION_FIRST_SQUIRTLE", "CHAMPION_FIRST_BULBASAUR", "CHAMPION_FIRST_CHARMANDER" },
}

-- The cap for a badge count: `aces` holds 9 levels (8 leaders, then the
-- champion).  nil = no cap.
function LevelCap.capFor(badges, cleared, aces)
  if cleared or type(aces) ~= "table" then return nil end
  badges = math.max(0, math.min(8, tonumber(badges) or 0))
  return aces[badges + 1]
end

-- The EXP a Pokemon may still take: `expForLevel(level)` is its growth
-- rate's table.  At or past the cap, 0; below it, up to the cap's first
-- point.
function LevelCap.allowed(amount, level, exp, cap, expForLevel)
  amount = math.max(0, math.floor(tonumber(amount) or 0))
  if not cap then return amount end
  level = tonumber(level) or 1
  if level >= cap then return 0 end
  local room = expForLevel(cap) - (tonumber(exp) or expForLevel(level))
  return math.max(0, math.min(amount, room))
end

-- Highest level of a team ({ { level = n }, ... }).
function LevelCap.aceOf(party)
  local top
  for _, mon in ipairs(party or {}) do
    local lv = tonumber(mon.level)
    if lv and (not top or lv > top) then top = lv end
  end
  return top
end

-- ------------------------------------------------------------ the engine

local function engine(name)
  return require("src.core.game3." .. name)
end

local function constants()
  local Constants = engine("constants")
  local key = Constants.gameKey(Constants.versionOf(engine("runtime").getSession()))
  return key, Constants.of(key)
end

-- The 9 ace levels of the running game, read once per game.
local acesOf = {}
function LevelCap.aces()
  local key, C = constants()
  if acesOf[key] then return acesOf[key] end
  local Trainers = engine("scripting.trainers")
  local function ace(names)
    local top
    for _, name in ipairs(names) do
      local ok, id = pcall(function() return C:require("trainers", "TRAINER_" .. name) end)
      local t = ok and Trainers.get(id)
      local lv = t and LevelCap.aceOf(t.party)
      if lv and (not top or lv > top) then top = lv end
    end
    return top
  end
  local out = {}
  for i, name in ipairs(LevelCap.LEADERS[key] or {}) do out[i] = ace({ name }) end
  out[9] = ace(LevelCap.CHAMPION[key] or {})
  for i = 1, 9 do
    if not out[i] then return nil end
  end
  acesOf[key] = out
  return out
end

local function flagSet(C, name)
  local ok, id = pcall(function() return C:require("flags", name) end)
  if not ok or not id then return false end
  local Space = package.loaded["src.core.game3.scripting.space"]
  local store = Space and Space.getStore and Space.getStore()
  if store and store.flags then return engine("scripting.flags").getFlag(store, nil, id) == true end
  local flags = (engine("runtime").getSession() or {}).flags
  return type(flags) == "table" and (flags[id] or flags[tostring(id)]) and true or false
end

-- Badges held and whether the champion is beaten.  The badge flags are
-- per game (Emerald's are not FireRed's).
function LevelCap.progress()
  local _, C = constants()
  local badges = 0
  for i = 1, 8 do
    if flagSet(C, ("FLAG_BADGE%02d_GET"):format(i)) then badges = badges + 1 end
  end
  return badges, flagSet(C, "FLAG_SYS_GAME_CLEAR")
end

-- The cap now, or nil (off, after the champion, or a game without the
-- tables).
function LevelCap.current(on)
  if not on then return nil end
  local aces = LevelCap.aces()
  if not aces then return nil end
  local badges, cleared = LevelCap.progress()
  return LevelCap.capFor(badges, cleared, aces)
end

-- The cap to apply now, nil for none (or when it can't be read).
local function capNow(isOn)
  local ok, cap = pcall(LevelCap.current, isOn())
  return ok and cap or nil
end

-- Counts battles being paid: answers a function() -> true inside
-- Experience.awardFoe.
local function trackAward(Experience)
  local awardFoe, paying = Experience.awardFoe, 0
  local function paid(ok, ...)
    paying = paying - 1
    if not ok then error((...), 0) end
    return ...
  end
  Experience.awardFoe = function(...)
    paying = paying + 1
    return paid(pcall(awardFoe, ...))
  end
  return function() return paying > 0 end
end

local function capExperience(Experience, isOn)
  local apply, isPaying = Experience.apply, trackAward(Experience)
  Experience._advChallengeApply = apply
  Experience.apply = function(mon, amount, ...)
    local cap = isPaying() and type(mon) == "table" and capNow(isOn)
    if cap then
      Experience.syncExpToLevel(mon)
      local growth = Experience.growthRate(mon)
      amount = LevelCap.allowed(amount, mon.level, mon.exp, cap,
        function(lv) return Experience.expForLevel(growth, lv) end)
    end
    return apply(mon, amount, ...)
  end
end

local function capRareCandy(ItemUse, isOn)
  local candy = ItemUse.useRareCandy
  ItemUse.useRareCandy = function(session, mon, ...)
    local cap = capNow(isOn)
    if cap and type(mon) == "table" and (tonumber(mon.level) or 1) >= cap then
      return false, "no_effect", (engine("rom_text").box("gText_WontHaveEffect"))
    end
    return candy(session, mon, ...)
  end
end

-- Wraps the three engine functions once.  `isOn()` reads LEVEL CAP.
function LevelCap.install(isOn)
  local Experience = engine("battle.experience")
  local ItemUse = engine("item_use")
  if Experience._advChallengeApply then return false end
  capExperience(Experience, isOn)
  capRareCandy(ItemUse, isOn)
  return true
end

return LevelCap
