local config = require("live-telemetry.config")

local M = {}

function M.hl_group(status_code)
  local hl = config.options.highlights
  if status_code:match("^2") then return hl["2.."]
  elseif status_code:match("^4") then return hl["4.."]
  elseif status_code:match("^5") then return hl["5.."]
  else return hl.default end
end

function M.icon(status_code)
  if status_code:match("^2") then return "🐉"
  elseif status_code:match("^4") then return "🧀"
  elseif status_code:match("^5") then return "🎟️"
  else return "💀" end
end

return M