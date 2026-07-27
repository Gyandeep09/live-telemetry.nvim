local M = {}

local ns_id = vim.api.nvim_create_namespace("LiveTelemetry")
local status = require("live-telemetry.status")

function M.update_telemetry(buf, lnum, status_code, latency)
  local hl_group = status.hl_group(status_code)
  local icon = status.icon(status_code)

  local text = string.format("%s %s %.1fms", icon, status_code, latency)

  vim.api.nvim_buf_set_extmark(buf, ns_id, lnum - 1, 0, {
    id = lnum,
    virt_text = { { text, hl_group } },
    virt_text_pos = "eol",
    hl_mode = "combine",
  })
end

function M.clear_buffer(buf)
  vim.api.nvim_buf_clear_namespace(buf, ns_id, 0, -1)
end

return M