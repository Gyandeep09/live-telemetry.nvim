local config = require("live-telemetry.config")
local core = require("live-telemetry.core")
local routes = require("live-telemetry.routes")
local ui = require("live-telemetry.ui")
local panel = require("live-telemetry.panel")
local statusline = require("live-telemetry.statusline")

local M = {}

M.statusline = statusline.summary

local function ensure_highlight(name)
  local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = name })
  if not ok or not hl or vim.tbl_isempty(hl) then
    vim.api.nvim_set_hl(0, name, {})
  end
end

function M.setup(user_opts)
  config.setup(user_opts)

  for _, hl in ipairs({ "DiagnosticOk", "DiagnosticWarn", "DiagnosticError" }) do
    ensure_highlight(hl)
  end

  local group = vim.api.nvim_create_augroup("LiveTelemetry", { clear = true })

  vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost" }, {
    group = group,
    pattern = "*",
    callback = function(args)
      vim.schedule(function()
        routes.scan_buffer(args.buf)
      end)
    end,
  })

  vim.api.nvim_create_autocmd("BufWipeout", {
    group = group,
    pattern = "*",
    callback = function(args)
      routes.clear_buffer(args.buf)
      ui.clear_buffer(args.buf)
    end,
  })

  if config.options.winbar_enabled then
    vim.api.nvim_create_autocmd({ "BufWinEnter", "WinEnter" }, {
      group = group,
      pattern = "*",
      callback = function(args)
        local ft = vim.api.nvim_get_option_value("filetype", { buf = args.buf })
        if config.options.route_patterns[ft] then
          statusline.attach_winbar(vim.api.nvim_get_current_win())
        end
      end,
    })
  end

  vim.api.nvim_create_user_command("LiveTelemetryStart", function()
    core.start()
  end, {})

  vim.api.nvim_create_user_command("LiveTelemetryStop", function()
    core.stop()
  end, {})

  vim.api.nvim_create_user_command("LiveTelemetryPanel", function()
    panel.toggle()
  end, { desc = "Toggle the LiveTelemetry request-log panel" })

  vim.api.nvim_create_user_command("LiveTelemetryStats", function()
    vim.notify(statusline.summary(), vim.log.levels.INFO)
  end, { desc = "Show a quick LiveTelemetry stats summary" })
end

return M