local config = require("live-telemetry.config")

local M = {}

local route_cache = {}

local function path_to_pattern(path, kind)
  local escaped = path:gsub("([%.%+%-%*%?%[%]%^%$%(%)%%])", "%%%1")
  escaped = escaped:gsub(":([%w_]+)", "([^/]+)")

  if kind == "prefix" then
    return "^" .. escaped
  end
  return "^" .. escaped .. "$"
end

function M.scan_buffer(buf)
  local ft = vim.api.nvim_get_option_value("filetype", { buf = buf })
  local patterns = config.options.route_patterns[ft]
  if not patterns then return end

  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local new_routes = {}

  for lnum, line in ipairs(lines) do
    for _, entry in ipairs(patterns) do
      local path = line:match(entry.pattern)
      if path then
        local lua_pat = path_to_pattern(path, entry.kind)
        table.insert(new_routes, {
          lnum = lnum,
          raw_path = path,
          pattern = lua_pat,
        })
        break
      end
    end
  end

  route_cache[buf] = new_routes
end

function M.resolve_route(request_path)
  for buf, routes in pairs(route_cache) do
    for _, route in ipairs(routes) do
      if route.raw_path == request_path then
        return { buf = buf, lnum = route.lnum }
      end
    end
    for _, route in ipairs(routes) do
      if request_path:match(route.pattern) then
        return { buf = buf, lnum = route.lnum }
      end
    end
  end
end

function M.clear_buffer(buf)
  route_cache[buf] = nil
end

return M