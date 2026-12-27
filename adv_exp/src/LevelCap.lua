-- LEVEL CAP (plan PR 12): the party stops at the level of the next gym
-- leader's ace, read from the ROM's own team.
--
--   * badges 0 to 7: the ace of the leader the badge count says is next
--     (the ROM's order);
--   * 8 badges: the champion's ace, for the whole League (the owner's pick:
--     the Elite Four is fought in a row, the margin is welcome);
--   * after the champion (FLAG_SYS_GAME_CLEAR): no cap.
-- With more regions in one game (src/shared/Regions.lua) the badges of all
-- count, so the second region starts from the level the first one ended at:
--   * up to 8 badges and no champion beaten: as above, by the leaders of the
--     region the player is in or has badges of, whichever is higher;
--   * from there: the champion's ace, and a step of the way to Lv 100 more for
--     each badge past the eighth and for each champion but the last (nine
--     steps with two regions, eighteen with three);
--   * after all the champions: no cap.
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

local BADGES, TOP = 8, 100

-- The highest of the regions' aces at a badge count.
local function highest(regions, count)
  local top
  for i, region in ipairs(regions) do
    local ace = (i == 1 or region.badges > 0) and region.aces and region.aces[count + 1]
    if ace and (not top or ace > top) then top = ace end
  end
  return top
end

-- The cap over several regions: { { badges, league, aces }, ... }, the
-- player's first, each with capFor's numbers.
function LevelCap.capOver(regions)
  local badges, champions = 0, 0
  for _, region in ipairs(regions) do
    badges = badges + region.badges
    champions = champions + (region.league and 1 or 0)
  end
  if champions >= #regions then return nil end
  local first = highest(regions, math.min(badges, BADGES))
  local past = math.max(0, badges - BADGES) + champions
  if not first or past == 0 then return first end
  first = highest(regions, BADGES)
  local steps = (BADGES + 1) * (#regions - 1)
  return first + math.floor((TOP - first) * math.min(past, steps) / steps)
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

-- The 9 ace levels of the running game, or of a `region` in it (a row of
-- src/shared/Regions.lua), read once each; one read from no game says its own.
local acesOf = {}
function LevelCap.aces(region)
  if region and region.aces then return region.aces end
  local key, C = constants()
  if region then key = engine("constants").gameKey(region.game) end
  if acesOf[key] then return acesOf[key] end
  local Trainers = engine("scripting.trainers")
  local function ace(names)
    local top
    for _, name in ipairs(names) do
      local ok, id = pcall(function()
        if region then return region.trainer("TRAINER_" .. name) end
        return C:require("trainers", "TRAINER_" .. name)
      end)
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

-- The rows of a game with several regions, for LevelCap.capOver.
local function progressOver(regions)
  local out = {}
  for i, region in ipairs(regions) do
    out[i] = { badges = region.badges(), league = region.league(), aces = LevelCap.aces(region) }
  end
  return out
end

-- The cap now, or nil (off, after the champion, or a game without the
-- tables).  `regions`: src/shared/Regions.lua's rows, if there are any.
function LevelCap.current(on, regions)
  if not on then return nil end
  if regions and #regions > 0 then return LevelCap.capOver(progressOver(regions)) end
  local aces = LevelCap.aces()
  if not aces then return nil end
  local badges, cleared = LevelCap.progress()
  return LevelCap.capFor(badges, cleared, aces)
end

-- The cap to apply now, nil for none (or when it can't be read).
local function capNow(current)
  local ok, cap = pcall(current)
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

local function capExperience(Experience, current)
  local apply, isPaying = Experience.apply, trackAward(Experience)
  Experience._advChallengeApply = apply
  Experience.apply = function(mon, amount, ...)
    local cap = isPaying() and type(mon) == "table" and capNow(current)
    if cap then
      Experience.syncExpToLevel(mon)
      local growth = Experience.growthRate(mon)
      amount = LevelCap.allowed(amount, mon.level, mon.exp, cap,
        function(lv) return Experience.expForLevel(growth, lv) end)
    end
    return apply(mon, amount, ...)
  end
end

local function capRareCandy(ItemUse, current)
  local candy = ItemUse.useRareCandy
  ItemUse.useRareCandy = function(session, mon, ...)
    local cap = capNow(current)
    if cap and type(mon) == "table" and (tonumber(mon.level) or 1) >= cap then
      return false, "no_effect", (engine("rom_text").box("gText_WontHaveEffect"))
    end
    return candy(session, mon, ...)
  end
end

-- Wraps the three engine functions once.  `current()` answers the cap now.
function LevelCap.install(current)
  local Experience = engine("battle.experience")
  local ItemUse = engine("item_use")
  if Experience._advChallengeApply then return false end
  capExperience(Experience, current)
  capRareCandy(ItemUse, current)
  return true
end

return LevelCap
