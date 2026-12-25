-- The code rule: no function of the mod longer than 40 lines (gpicart,
-- 2026-12-24).  Reads the line numbers LuaJIT keeps for every function;
-- a file's own body (tables of data included) does not count.
local jutil = require("jit.util")
local MAX = 40

local failures, checks = 0, 0
local function visit(proto, file, isChunk)
  local info = jutil.funcinfo(proto)
  if not isChunk then
    checks = checks + 1
    local lines = info.lastlinedefined - info.linedefined + 1
    if lines > MAX then
      failures = failures + 1
      print(("FAIL %s:%d: %d lines, over %d"):format(file, info.linedefined, lines, MAX))
    end
  end
  local i = -1
  while true do
    local child = jutil.funck(proto, i)
    if child == nil then break end
    if type(child) == "proto" then visit(child, file, false) end
    i = i - 1
  end
end

local files = assert(io.popen("ls shared/*.lua adv_*/*.lua adv_*/src/*.lua adv_*/src/*/*.lua"))
for file in files:lines() do visit(assert(loadfile(file)), file, true) end
files:close()

if checks < 20 then failures = failures + 1; print("FAIL only " .. checks .. " functions found") end
print(("%d/%d checks passed"):format(checks - failures, checks))
os.exit(failures == 0 and 0 or 1)
