-- The engine's modules, as the mods ask for them.
local Engine = {}

-- One of them, nil when it is not there (off a Gen 3 boot).
function Engine.module(name)
  local ok, module = pcall(require, "src." .. name)
  return ok and module or nil
end

-- Several, `paths` by the name a step gives each; nil when one is missing.
function Engine.parts(paths)
  local parts = {}
  for name, path in pairs(paths) do
    parts[name] = Engine.module(path)
    if not parts[name] then return nil end
  end
  return parts
end

return Engine
