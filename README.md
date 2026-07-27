# live-telemetry.nvim

See your API's live status codes and latency, inline, right next to the route that served them — no terminal-switching required.

![demo placeholder](docs/demo.png)
_(Record your own GIF here — see [Capturing a demo](#capturing-a-demo).)_

## What it does

LiveTelemetry watches your dev server's log file, and as requests come in, drops the result inline as virtual text next to the matching route:

```
app.get('/api/users', (req, res) => {   🐉 200 4.2ms
```

It also ships a request-log panel and a live statusline/winbar summary, so you get both the inline glance and a fuller picture on demand.

## Features

- **Inline badges** — status code + latency as virtual text at the end of route lines.
- **Request-log panel** (`:LiveTelemetryPanel`) — a scrollable floating window of recent requests, newest first.
- **Statusline / winbar summary** — live request count and error rate, shown automatically in the winbar or wired into your own statusline plugin.
- **Zero external dependencies** — tails the log file natively via `vim.uv`, no `tail` binary required. Identical behavior on Windows, macOS, and Linux.
- **Framework-agnostic route detection** — Express-style (`app.get(...)`), Python (`@app.route(...)`), Go (`http.HandleFunc(...)`), and raw `http.createServer` (`req.url === ...`, `req.url.startsWith(...)`).

## Requirements

- Neovim >= 0.10
- A dev server that appends one line per request to a log file, formatted as:
  ```
  METHOD PATH STATUS LATENCY_MS
  GET /api/users 200 4.2
  ```

## Try it yourself

`examples/demo-server.js` is a minimal Node server, no dependencies, that logs requests the way this plugin expects. To see it working end to end:

1. Copy `examples/demo-server.js` into an empty folder and run `node demo-server.js`.
2. Open that same folder in Neovim: `nvim demo-server.js`.
3. `require("live-telemetry").setup({ log_file = vim.fn.getcwd() .. "/server.log" })`, then `:LiveTelemetryStart`.
4. Visit `http://localhost:3000/api/users` in a browser and watch the badge appear next to the matching line.

## Installation

**lazy.nvim**

```lua
{
  "yourusername/live-telemetry.nvim",
  config = function()
    require("live-telemetry").setup({
      log_file = vim.fn.getcwd() .. "/server.log",
    })
  end,
}
```

**packer.nvim**

```lua
use({
  "yourusername/live-telemetry.nvim",
  config = function()
    require("live-telemetry").setup({})
  end,
})
```

## Configuration

```lua
require("live-telemetry").setup({
  log_file         = "server.log",  -- absolute path recommended
  poll_interval_ms = 300,
  winbar_enabled   = true,
  history_limit    = 200,
  -- log_pattern and route_patterns are also overridable — see
  -- lua/live-telemetry/config.lua for the full defaults.
})
```

| Option             | Default        | Description                                          |
| ------------------ | -------------- | ---------------------------------------------------- |
| `log_file`         | `"server.log"` | Path to the server's log file                        |
| `poll_interval_ms` | `300`          | How often to check the log file for new lines        |
| `winbar_enabled`   | `true`         | Auto-show a stats summary in the winbar              |
| `history_limit`    | `200`          | Requests kept in memory for the panel/statusline     |
| `log_pattern`      | see config.lua | Lua pattern used to parse each log line              |
| `route_patterns`   | see config.lua | Per-filetype patterns used to find route definitions |
| `highlights`       | see config.lua | Highlight groups per status-code family              |

## Commands

| Command               | Effect                                |
| --------------------- | ------------------------------------- |
| `:LiveTelemetryStart` | Start watching the log file           |
| `:LiveTelemetryStop`  | Stop watching                         |
| `:LiveTelemetryPanel` | Toggle the floating request-log panel |
| `:LiveTelemetryStats` | Print a quick stats summary           |

Inside the panel: `q` / `<Esc>` closes it, `<CR>` refreshes it manually.

## Statusline integration

```lua
require("live-telemetry").statusline()
-- => "📡 12 req · 91.7% ok · 1 err"
```

Example with lualine.nvim:

```lua
require("lualine").setup({
  sections = { lualine_x = { require("live-telemetry").statusline } },
})
```

## How it works

- `core.lua` polls the log file with `vim.uv.fs_stat` / `fs_read` on a timer — no external processes.
- `routes.lua` scans open buffers with Lua patterns and caches route → buffer/line mappings.
- `ui.lua` renders inline badges with `nvim_buf_set_extmark`.
- `history.lua` keeps a ring buffer of recent requests.
- `panel.lua` and `statusline.lua` render that history as a floating window and a stats string, respectively.

Full reference: `:help live-telemetry`

## Capturing a demo

On Windows, [ScreenToGif](https://www.screentogif.com/) is a solid free option — record a short loop of hitting an endpoint with `curl` while Neovim updates inline, save it as `docs/demo.gif`, and swap it in above.

## License

MIT — see [LICENSE](LICENSE).
