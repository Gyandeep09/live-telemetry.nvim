local config = require("live-telemetry.config")

local M = {}

local entries = {}

local function max_entries()
  return (config.options and config.options.history_limit) or 200
end

function M.add(entry)
  entry.time = os.time()
  table.insert(entries, entry)

  local overflow = #entries - max_entries()
  for _ = 1, overflow do
    table.remove(entries, 1)
  end
end

function M.get_all()
  return entries
end

function M.clear()
  entries = {}
end

function M.stats()
  local total = #entries
  local errors = 0
  for _, e in ipairs(entries) do
    if e.status:match("^[45]") then
      errors = errors + 1
    end
  end
  return {
    total = total,
    errors = errors,
    error_rate = total > 0 and (errors / total * 100) or 0,
  }
end

return M