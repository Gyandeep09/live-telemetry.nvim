local M = {}

local history = require("live-telemetry.history")
local status = require("live-telemetry.status")

local ns_id = vim.api.nvim_create_namespace("LiveTelemetryPanel")
local win, buf

local function truncate(str, max_len)
  if #str > max_len then
    return str:sub(1, max_len - 1) .. "…"
  end
  return str
end

local HEADER = string.format("  %-8s %-6s %-32s %-4s %s", "TIME", "METHOD", "PATH", "CODE", "LATENCY")
local RULE = "  " .. string.rep("─", 62)

local function build_lines()
  local entries = history.get_all()
  local lines = { HEADER, RULE }
  local row_hls = {}

  if #entries == 0 then
    table.insert(lines, "  No requests captured yet — hit an endpoint to see it here.")
    return lines, row_hls
  end

  for i = #entries, 1, -1 do
    local e = entries[i]
    local row = string.format(
      "  %-8s %-6s %-32s %s%-4s %6.1fms",
      os.date("%H:%M:%S", e.time),
      e.method,
      truncate(e.path, 32),
      status.icon(e.status),
      e.status,
      e.latency
    )
    table.insert(lines, row)
    table.insert(row_hls, { lnum = #lines - 1, hl = status.hl_group(e.status) })
  end

  return lines, row_hls
end

function M.refresh()
  if not (win and vim.api.nvim_win_is_valid(win)) then return end

  local lines, row_hls = build_lines()
  vim.api.nvim_set_option_value("modifiable", true, { buf = buf })
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_set_option_value("modifiable", false, { buf = buf })

  vim.api.nvim_buf_clear_namespace(buf, ns_id, 0, -1)
  for _, h in ipairs(row_hls) do
    vim.api.nvim_buf_add_highlight(buf, ns_id, h.hl, h.lnum, 0, -1)
  end
  vim.api.nvim_buf_add_highlight(buf, ns_id, "Title", 0, 0, -1)
end

function M.open()
  if win and vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_set_current_win(win)
    return
  end

  buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_set_option_value("bufhidden", "wipe", { buf = buf })
  vim.api.nvim_set_option_value("filetype", "livetelemetrypanel", { buf = buf })

  local width = math.min(84, math.floor(vim.o.columns * 0.8))
  local height = math.min(22, math.floor(vim.o.lines * 0.6))

  win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2),
    col = math.floor((vim.o.columns - width) / 2),
    border = "rounded",
    title = " LiveTelemetry: Request Log ",
    title_pos = "center",
    footer = " q/<Esc> close  ·  <CR> refresh ",
    footer_pos = "center",
    style = "minimal",
  })

  vim.api.nvim_set_option_value("cursorline", true, { win = win })
  vim.api.nvim_set_option_value("wrap", false, { win = win })

  for _, lhs in ipairs({ "q", "<Esc>" }) do
    vim.keymap.set("n", lhs, M.close, { buffer = buf, nowait = true, silent = true })
  end
  vim.keymap.set("n", "<CR>", M.refresh, { buffer = buf, nowait = true, silent = true, desc = "Refresh log" })

  M.refresh()
end

function M.close()
  if win and vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_win_close(win, true)
  end
  win = nil
end

function M.toggle()
  if win and vim.api.nvim_win_is_valid(win) then
    M.close()
  else
    M.open()
  end
end

function M.is_open()
  return win ~= nil and vim.api.nvim_win_is_valid(win)
end

return M