-- The mods' copies of shared/ are the same as their source: run from the
-- repository's root with luajit shared/tests/sync_test.lua.
package.path = "./?.lua;" .. package.path
local t = require("shared.tests.kit").new()

local function read(path)
  local file = io.open(path, "rb")
  if not file then return nil end
  local text = file:read("*a")
  file:close()
  return text
end

local used, copies = {}, 0
local list = assert(io.popen("ls */src/shared/*.lua"))
for path in list:lines() do
  local name = path:match("([^/]+)$")
  used[name], copies = true, copies + 1
  t.check(read(path) == read("shared/" .. name), path .. " differs from shared/" .. name .. ": tools/sync_shared.sh")
end
list:close()
t.check(copies > 0, "no copies found")

local sources = assert(io.popen("ls shared/*.lua"))
for path in sources:lines() do t.check(used[path:match("([^/]+)$")], path .. " is used by a mod") end
sources:close()
t.finish()
