-- The pack through gen1recomp's own code (docs/dev/split-plan.md, "The
-- pack"), with a made-up Release in place of GitHub: the launcher's
-- Dependency Resolver lists the three mods and finds each one's own zip, and
-- the loader loads the pack only with all of them.  Run from the
-- repository's root with luajit adv_challenge/tests/pack_test.lua.
local ENGINE = os.getenv("ENGINE") or ".upstream"
package.path = "./?.lua;" .. ENGINE .. "/?.lua;" .. ENGINE .. "/?/init.lua;" .. package.path

local T = require("tests.modkit")
local GameVersion = require("src.core.GameVersion")
local Json = require("src.link.Json")
local LauncherMods = require("src.mods.LauncherMods")
local Manifest = require("src.mods.Manifest")
local ModUpdate = require("src.mods.ModUpdate")

local REPO, PACK = "gpicart/adv-challenge", "adv_challenge"
local GAMES = { "ruby", "sapphire", "emerald", "firered", "leafgreen" }
local MEMBERS = { "adv_difficulty", "adv_exp", "adv_scaling" }

local function readFile(path)
  local file = assert(io.open(path, "rb"), path)
  local text = file:read("*a")
  file:close()
  return text
end

local raw, installed = {}, {}
local function readManifest(id)
  raw[id] = Json.decode(readFile(id .. "/manifest.json"))
  return Manifest.validate(raw[id], "mods/" .. id)
end
local pack = readManifest(PACK)
for _, id in ipairs(MEMBERS) do installed[#installed + 1] = readManifest(id) end
local version = raw[PACK].version

-- The Release tools/release.sh makes, the longest names first: a pick by
-- the start of the name would show.
local function release()
  local assets = { { name = "sha256sums.txt", size = 1 } }
  for id in pairs(raw) do assets[#assets + 1] = { name = id .. "-" .. version .. ".zip", size = 1 } end
  table.sort(assets, function(a, b) return a.name > b.name end)
  for _, asset in ipairs(assets) do
    asset.browser_download_url = ("https://github.com/%s/releases/download/v%s/%s"):format(REPO, version, asset.name)
  end
  return { tag_name = "v" .. version, name = "v" .. version, assets = assets, body = "" }
end

local function manifests()
  for _, id in ipairs(MEMBERS) do
    T.eq(raw[id].version, version, id .. ": the pack's version")
    T.eq(#raw[id].dependencies, 0, id .. ": works alone")
    T.eq(raw[id].conflicts[1], "adv_challenge@<0.2.0", id .. ": not beside the single mod of before")
  end
end

local function resolver()
  local doc = release()
  for _, game in ipairs(GAMES) do
    local listed = {}
    for _, dep in ipairs(LauncherMods.checkDependencies(pack, nil, game, {}).deps) do
      listed[#listed + 1] = dep.id
      T.check(dep.status == "missing" and not dep.optional and dep.github == REPO,
        game .. ": " .. dep.id .. " is missing, required and from this repository")
      local found = ModUpdate.parseRelease(doc, dep.id)
      T.eq(found and found.zip and found.zip.name, dep.id .. "-" .. version .. ".zip", dep.id .. ": its own zip")
    end
    table.sort(listed)
    T.eq(table.concat(listed, " "), table.concat(MEMBERS, " "), game .. ": the three are asked for")
    T.check(not LauncherMods.checkDependencies(pack, nil, game, installed).hasIssues,
      game .. ": nothing left with the three installed")
  end
  T.eq(ModUpdate.parseRelease(doc, PACK).zip.name, PACK .. "-" .. version .. ".zip", "the pack's own zip")
  -- An install from the mod index checks a stub with no dependencies: the
  -- README sends the player to "Check dependencies".
  T.eq(#LauncherMods.checkDependencies({ id = PACK }, nil, nil, installed).deps, 0,
    "after an install from the index the resolver does not open by itself")
end

-- The pack's own files, with members that do nothing.
local function loadPack(without)
  local files = { ["mods/adv_challenge/manifest.json"] = readFile("adv_challenge/manifest.json"),
    ["mods/adv_challenge/main.lua"] = readFile("adv_challenge/main.lua") }
  for _, id in ipairs(MEMBERS) do
    if id ~= without then
      local stand = {}
      for key, value in pairs(raw[id]) do stand[key] = value end
      stand.permissions, stand.optional_dependencies = {}, {}
      files["mods/" .. id .. "/manifest.json"] = Json.encode(stand)
      files["mods/" .. id .. "/main.lua"] = "return function() end"
    end
  end
  return T.sdk.loadMods({ "mods/adv_challenge" }, { fs = T.sdk.memfs(files), generation = 3 })
end

local function loader()
  local before = GameVersion.get()
  for _, game in ipairs(GAMES) do
    GameVersion.set(game)
    local run = loadPack()
    for id in pairs(raw) do
      local mod = run.loader.mods[id]
      T.check(mod and mod.state == "loaded", game .. ": " .. id .. " loads " .. tostring(mod and mod.error))
    end
    run.release()
  end
  for _, id in ipairs(MEMBERS) do
    local run = loadPack(id)
    T.check(run.loader.mods[PACK].state ~= "loaded", "without " .. id .. " the pack stays out")
    for _, other in ipairs(MEMBERS) do
      T.check(other == id or run.loader.mods[other].state == "loaded", "without " .. id .. ", " .. other .. " loads")
    end
    run.release()
  end
  GameVersion.set(before)
end

manifests()
resolver()
loader()
T.finish("the pack")
