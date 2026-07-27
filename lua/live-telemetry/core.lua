local uv = vim.uv
local routes = require("live-telemetry.routes")
local ui = require("live-telemetry.ui")
local config = require("live-telemetry.config")
local history = require("live-telemetry.history")
local panel = require("live-telemetry.panel")
local statusline = require("live-telemetry.statusline")

local M = {}

local timer
local last_size = 0
local pending = ""
local running = false

function M.process_line(line)
  local pattern = config.options.log_pattern
  local method, path, status, latency_str = line:match(pattern)
  if not path then return end

  local latency = tonumber(latency_str)
  if not latency then return end

  history.add({ method = method, path = path, status = status, latency = latency })

  local ok_panel, err_panel = pcall(panel.refresh)
  if not ok_panel then
    vim.notify("LiveTelemetry panel error: " .. tostring(err_panel), vim.log.levels.WARN)
  end

  local ok_stl, err_stl = pcall(statusline.refresh_winbars)
  if not ok_stl then
    vim.notify("LiveTelemetry statusline error: " .. tostring(err_stl), vim.log.levels.WARN)
  end

  local match = routes.resolve_route(path)
  if match then
    ui.update_telemetry(match.buf, match.lnum, status, latency)
  end
end

local function poll_log_file()
  local log_file = config.options.log_file

  uv.fs_stat(log_file, function(stat_err, stat)
    if stat_err or not stat then
      return
    end

    if stat.size < last_size then
      last_size = 0
      pending = ""
    end

    if stat.size == last_size then
      return
    end

    local to_read = stat.size - last_size
    local offset = last_size
    last_size = stat.size

    uv.fs_open(log_file, "r", 438, function(open_err, fd)
      if open_err or not fd then return end

      uv.fs_read(fd, to_read, offset, function(read_err, data)
        uv.fs_close(fd, function() end)
        if read_err or not data then return end

        vim.schedule(function()
          local chunk = pending .. data
          local consumed = 0
          for line, after in chunk:gmatch("([^\n]*)\n()") do
            M.process_line((line:gsub("\r$", "")))
            consumed = after - 1
          end
          pending = chunk:sub(consumed + 1)
        end)
      end)
    end)
  end)
end

function M.start()
  if running then
    vim.notify("LiveTelemetry is already running", vim.log.levels.INFO)
    return
  end

  local log_file = config.options.log_file
  if not log_file or log_file == "" then
    vim.notify("LiveTelemetry: log_file not set", vim.log.levels.ERROR)
    return
  end

  local stat = uv.fs_stat(log_file)
  last_size = stat and stat.size or 0
  pending = ""

  timer = uv.new_timer()
  timer:start(0, config.options.poll_interval_ms or 300, poll_log_file)
  running = true

  vim.notify("LiveTelemetry: watching " .. log_file, vim.log.levels.INFO)
end

function M.stop()
  if timer then
    timer:stop()
    timer:close()
    timer = nil
  end
  running = false
end

return M