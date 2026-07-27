local history = require("live-telemetry.history")

local M = {}

function M.summary()
  local stats = history.stats()
  if stats.total == 0 then
    return "📡 LiveTelemetry: no requests yet"
  end
  local ok_rate = 100 - stats.error_rate
  return string.format("📡 %d req · %.1f%% ok · %d err", stats.total, ok_rate, stats.errors)
end

local function escape_for_winbar(str)
  return (str:gsub("%%", "%%%%"))
end

local tracked_wins = {}

function M.attach_winbar(win)
  tracked_wins[win] = true
  if vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_set_option_value("winbar", escape_for_winbar(M.summary()), { win = win })
  end
end

function M.refresh_winbars()
  for win in pairs(tracked_wins) do
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_set_option_value("winbar", escape_for_winbar(M.summary()), { win = win })
    else
      tracked_wins[win] = nil
    end
  end
end

function M.detach_all()
  for win in pairs(tracked_wins) do
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_set_option_value("winbar", "", { win = win })
    end
  end
  tracked_wins = {}
end

return M