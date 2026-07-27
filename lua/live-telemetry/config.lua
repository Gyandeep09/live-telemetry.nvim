local M = {}

M.defaults = {
  log_file = "server.log",

  poll_interval_ms = 300,

  winbar_enabled = true,

  history_limit = 200,

  log_pattern = [[^(%w+)%s+(%S+)%s+(%d+)%s+([%d.]+)]],

  route_patterns = {
    javascript = {
      { pattern = [[app%.%w+%("([^"]+)"]],       kind = "exact" },
      { pattern = [[app%.%w+%('([^']+)']],      kind = "exact" },
      { pattern = [[router%.%w+%("([^"]+)"]],     kind = "exact" },
      { pattern = [[router%.%w+%('([^']+)']],    kind = "exact" },
      { pattern = [[req%.url%s*===%s*'([^']+)']],  kind = "exact" },
      { pattern = [[req%.url%s*===%s*"([^"]+)"]],  kind = "exact" },
      { pattern = [[req%.url%.startsWith%('([^']+)'%)]], kind = "prefix" },
      { pattern = [[req%.url%.startsWith%("([^"]+)"%)]], kind = "prefix" },
    },
    typescript = {
      { pattern = [[app%.%w+%("([^"]+)"]],       kind = "exact" },
      { pattern = [[app%.%w+%('([^']+)']],      kind = "exact" },
      { pattern = [[router%.%w+%("([^"]+)"]],     kind = "exact" },
      { pattern = [[router%.%w+%('([^']+)']],    kind = "exact" },
      { pattern = [[req%.url%s*===%s*'([^']+)']],  kind = "exact" },
      { pattern = [[req%.url%s*===%s*"([^"]+)"]],  kind = "exact" },
      { pattern = [[req%.url%.startsWith%('([^']+)'%)]], kind = "prefix" },
      { pattern = [[req%.url%.startsWith%("([^"]+)"%)]], kind = "prefix" },
    },
    python = {
      { pattern = [[@app%.route%("([^"]+)"]],   kind = "exact" },
      { pattern = [[@app%.route%('([^']+)']],  kind = "exact" },
      { pattern = [[@router%.%w+%("([^"]+)"]],   kind = "exact" },
      { pattern = [[@router%.%w+%('([^']+)']],  kind = "exact" },
    },
    go = {
      { pattern = [[http%.HandleFunc%("([^"]+)"]], kind = "exact" },
    },
  },

  highlights = {
    ["2.."] = "DiagnosticOk",
    ["4.."] = "DiagnosticWarn",
    ["5.."] = "DiagnosticError",
    default = "Comment",
  },

  max_hits_display = 5,
}

function M.setup(user_opts)
  M.options = vim.tbl_deep_extend("force", M.defaults, user_opts or {})
  M.options.route_patterns = M.options.route_patterns or {}
end

return M