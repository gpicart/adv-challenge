-- What the suites share: checks that count, and a save bucket as mod.save
-- gives it.
local Kit = {}

function Kit.new()
  local t = { failures = 0, checks = 0 }
  function t.check(cond, msg)
    t.checks = t.checks + 1
    if not cond then t.failures = t.failures + 1; print("FAIL " .. msg) end
    return cond
  end
  function t.finish()
    print(("%d/%d checks passed"):format(t.checks - t.failures, t.checks))
    os.exit(t.failures == 0 and 0 or 1)
  end
  return t
end

function Kit.bucket()
  local data = {}
  return {
    data = data,
    get = function(_, key, default) local v = data[key]; if v == nil then return default end; return v end,
    set = function(_, key, value) data[key] = value end,
  }
end

return Kit
