-- For the drivers: what the installed mods of the pack export, as one.  An
-- option goes to the mod that has it; anything else is the first one's that
-- answers it.
--
--   local exports = dofile(os.getenv("ADV_MODS_ROOT") .. "/shared/tests/pack.lua")(game)
local IDS = { "adv_exp", "adv_scaling", "adv_difficulty" }

return function(game)
  local there = {}
  for _, id in ipairs(IDS) do there[#there + 1] = game.mods and game.mods.exports and game.mods.exports[id] end
  if #there == 0 then return nil end
  local function find(key)
    for _, exports in ipairs(there) do
      if exports.Settings and exports.Settings.byKey[key] then return exports end
    end
  end
  local function ownerOf(key) return find(key) or error("no installed mod has the option " .. key, 3) end
  local pack = {
    has = function(key) return find(key) ~= nil end,
    option = function(key) return ownerOf(key).option(key) end,
    setOption = function(key, value) return ownerOf(key).setOption(key, value) end,
  }
  return setmetatable(pack, { __index = function(_, name)
    for _, exports in ipairs(there) do
      if exports[name] ~= nil then return exports[name] end
    end
  end })
end
