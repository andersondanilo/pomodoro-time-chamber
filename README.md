# Pomodoro Time Chamber

A terminal pomodoro timer with a task list, written in Rust with [ratatui](https://ratatui.rs).
It is scriptable with Lua plugins.

<img width="1758" height="940" alt="image" src="https://github.com/user-attachments/assets/dd4b00f8-09ba-4424-9527-03bdb4806802" />

<img width="1758" height="940" alt="{FEDC87E5-E769-48F5-A940-95A0A5210726}" src="https://github.com/user-attachments/assets/ad9316e0-5ff2-4d8e-9b6b-f2ad1ce7b7f1" />



## Why This Pomodoro App?

This Pomodoro app is inspired by Pomodoro Tracker, but it introduces a few features designed to make time estimation and productivity tracking more meaningful.

One of its key features is estimated Pomodoros. You can estimate how many Pomodoros a task will take and use that estimate to predict when you’ll finish your tasks. Once you complete a task, you can also compare the estimated Pomodoros with the actual time spent. Over time, this helps you improve your ability to estimate how long your work will take.

The app is also extensible with Lua, allowing you to create custom plugins and integrate it with your existing workflow and tools such as Neovim, tmux, and more.

The goal is not just to track time, but to help you plan, measure, and continuously improve your ability to manage it.

## Why "Time Chamber"?

The name comes from the Hyperbolic Time Chamber of Dragon Ball, a room where time passes much faster
inside than outside, so a fighter can train for a year in a single day. The hope is the same here:
step into the chamber, focus, and you will become more productive and get more done in less time.

## Install

Download the binary for your system from the [latest release](../../releases/latest). Each file has a
`.sha256` file next to it to verify the download.

| System | File |
| --- | --- |
| Linux (x86_64) | `ptc-vX.Y.Z-x86_64-linux.tar.gz` |
| macOS, Apple Silicon | `ptc-vX.Y.Z-aarch64-macos.tar.gz` |
| macOS, Intel | `ptc-vX.Y.Z-x86_64-macos.tar.gz` |
| Windows (x86_64) | `ptc-vX.Y.Z-x86_64-windows.zip` |

Linux and macOS:

```sh
tar -xzf ptc-v*.tar.gz
install -m755 ptc-v*/ptc ~/.local/bin/ptc
```

On macOS the first run may be blocked because the binary is not signed; remove the quarantine flag with
`xattr -d com.apple.quarantine ~/.local/bin/ptc`. On Windows, unzip it and run `ptc.exe` in Windows
Terminal.

> Linux is the system ptc is developed and tested on. The macOS and Windows builds are produced by the
> release workflow and should work, but have not been tried by hand; please report problems. The tmux
> script and the Neovim module read the status file, so they work wherever bash (or Neovim) does.
> The waybar script also needs jq.

Or build it yourself (next section).

## Build and run

```sh
cargo build --release
./target/release/ptc      # or: cargo run
./target/release/ptc --preset job   # a separate task list and config, see Presets
```

The binary is called `ptc`. Lua 5.4 is compiled into it, so you don't need Lua installed (you do
need a C compiler to build).

The current task (the first one that is not done) has an animated `✻` before its text. It animates while a
pomodoro or break is active (running, paused or waiting) and stays still while ptc is idle.

## Default hotkeys

| Key | Action |
| --- | --- |
| `s` | Start / stop the pomodoro (also starts a break that is waiting) |
| `p` | Pause / resume (only while a pomodoro or break is running) |
| `b` | Skip the break (only during a break) |
| `a` | Add a task (`Enter` saves, `Esc` cancels) |
| `e` | Edit the selected task |
| `x` | Toggle the selected task as done (see below for pomodoro credit) |
| `d` | Delete the selected task |
| `c` / `C` | Clear completed tasks / clear all tasks |
| `+` / `-` | Raise / lower the selected task's estimated pomodoros (minimum 1) |
| `j` / `k` | Select next / previous task |
| `Ctrl+j` / `Ctrl+k` | Move the selected task down / up |
| `i` | Open the statistics page (`Esc` or `i` goes back) |
| `q` | Quit (asks first: `y` or `q` again to quit, `n` or `Esc` to stay) |

**Typing a task** (after `a` or `e`) works like a normal text field: `Left`/`Right` move the cursor (so you
can fix a word in the middle), `Home`/`End` jump to the start or end, `Backspace` and `Delete` remove
around the cursor, `Ctrl+Left`/`Ctrl+Right` move by word, `Ctrl+W` deletes the previous word, `Ctrl+U`
clears the line and `Ctrl+K` clears to the end. `Enter` saves and `Esc` discards. Long text scrolls
sideways. It uses the [tui-input](https://crates.io/crates/tui-input) crate.

**How pomodoros are counted.** When a work phase ends, the first task that is not done gets one completed
pomodoro. If you mark a task as done with `x` while a work phase is running (or paused) and **more than
half of it has passed**, that pomodoro is credited to the task you marked instead (+1 completed), and
the end of the phase then credits nobody else. This happens once per work phase. Marking a task done in
the first half, while idle, or during a break credits nothing.

The left side of the bar at the bottom of the task list shows the number of tasks and the number of completed pomodoros
(not the total of the estimates) since ptc started (`5 Tasks · 3 Completed Pomodoros`); the right side shows the estimate.

**Idle timer.** When a break ends by itself, the status bar under the clock changes to `Idle for 02:44` and
keeps counting (`H:MM:SS` after an hour) until you start the next pomodoro. Skipping a break with `b` or
stopping by hand doesn't start it.

The hotkey list in the sidebar always shows the keys currently in use, so rebinding a key updates it.

Tasks are saved automatically (see [Persistence](#persistence)).

## Statistics

Press `i` to open the statistics page. It takes the place of the task list on the right and `Esc` (or `i`
again) takes you back. The pomodoro keeps running underneath, and `s`, `p`, `b` and `q` still work on the
page. It shows all-time numbers:

- **Most wrong estimates:** the 10 tasks that went furthest over their estimate, as a bar (cyan for the
  estimated part, red to amber for the pomodoros over it, redder for the worse ones), the estimate and the
  pomodoros really spent (`2→9`) and how many too many (`+7`). A task counts as soon as it is over its
  estimate (`3/2`), and stays here after you clear or delete it. If you later raise its estimate so it is no
  longer over, it drops out.
- **Pomodoros per day:** a bar chart of the finished pomodoros of the last 15 days, blue to violet with
  the number, today in orange, plus the total, the daily average and the best day.

The numbers are saved in `~/.local/share/ptc/stats.json` (`stats.<preset>.json` with `--preset`, so each
preset has its own, like its tasks). A pomodoro counts on the day its work phase finished, a stopped one
does not count. Tasks are remembered by an `id` that ptc adds to your tasks file the first time it runs.
If `stats.json` cannot be read, it is renamed to `stats.json.corrupt` and a message is printed when you
quit. All the colours of the page are theme options (`stats_*`, see [Theme](#theme)).

## Presets

`ptc --preset job` runs ptc with a preset, to keep separate setups, for example work and personal. The
name is made of letters, digits, `-` and `_`. A preset changes two things, and only through file
names (no extra folders):

- **Tasks and statistics:** they are saved in `tasks.job.json` and `stats.job.json` instead of
  `tasks.json` and `stats.json`, so every preset has its own list and its own statistics. Without
  `--preset` nothing changes.
- **Configuration:** plugin files named `<name>.<preset>.lua` are loaded only with that preset, right
  after the shared `<name>.lua`. For example, with `~/.config/ptc/plugins/`:

  ```
  00-config.lua        # always loaded
  00-config.job.lua    # also loaded with --preset job, after 00-config.lua
  10-sound.lua         # always loaded
  20-home.home.lua     # loaded only with --preset home
  ```

  Because `ptc.config` merges, a preset file only needs the options that differ:

  ```lua
  -- 00-config.job.lua
  ptc.config({ pomodoro = { work_minutes = 50 }, theme = { background = "#10202e" } })
  ```

Plugins can also read `ptc.preset` (a string, or `nil` when there is no preset) to behave differently.
Because of the dot in the file name, a plugin file name must not contain other dots.

Everything else is shared, including the **status file** (so tmux, waybar and Neovim show whichever ptc you
ran last, and two ptc instances still overwrite each other's file unless you give each its own
`PTC_STATUS_FILE`).

## Configuration

There is no config file yet. You configure the app from a Lua plugin with `ptc.config`, which
**merges** a partial table over the defaults. Only the options you set change.

Create a plugin file, for example `~/.config/ptc/plugins/00-config.lua`:

```lua
ptc.config({
  theme = {
    background = "#1e1e2e",
    status_work = "magenta",
  },
  pomodoro = {
    work_minutes = 50,
    auto_start_break = true,
  },
  keyboard = {
    quit = "Ctrl+q",
    add_task = "n",
  },
})
```

You can call `ptc.config` several times; patches are applied in order. If a patch has an unknown
option or an invalid value (a typo in a color, say), the **whole patch is ignored** and an error
is printed when the app exits (see [Errors](#errors)).

### Theme

Colors are strings: a name (`"red"`, `"darkgray"`, `"lightblue"`, ...; case, spaces, `-` and `_`
are ignored), a hex value (`"#112233"`) or a 256-color index (`"208"`).

| Option | Default | What it colors |
| --- | --- | --- |
| `background` | `#1a1b26` | Whole screen / left sidebar |
| `panel_background` | `#24283b` | Tasks panel |
| `foreground` | `white` | Default text |
| `title` | `white` | The `POMODORO TIME CHAMBER` title |
| `hotkey` | `blue` | Arrow and label of a hotkey hint |
| `hotkey_key` | `yellow` | The key itself in a hotkey hint |
| `status_idle` | `darkgray` | Status bar and clock while idle |
| `status_work` | `red` | Status bar and clock while focusing |
| `status_short_break` | `green` | Status bar and clock in a short break |
| `status_long_break` | `blue` | Status bar and clock in a long break |
| `selection` | `#3b4261` | Background of the selected task |
| `scrollbar` | `gray` | Task list scrollbar |
| `tasks_status_bar` | `#2e3350` | Background of the bar at the bottom of the tasks panel |
| `tasks_status_bar_text` | `gray` | Text of that bar |
| `task_unmarked` | `#1a1b26` | Marker block of an open task |
| `task_marked` | `green` | Marker block of a done task |
| `task_marked_text` | `black` | The `x` inside a done marker |
| `task_spinner` | `#d97757` | The animated `✻` before the current task |
| `quit_prompt` | `#f7768e` | The "Quit ptc?" question |
| `tasks_title` | `#e0af68` | `TASKS` title of the task list |
| `tasks_title_dim` | `#565f89` | The preset shown next to that title (`TASKS  ·  preset job`) |
| `stats_title` | `#e0af68` | `STATISTICS` title |
| `stats_heading` | `#7aa2f7` | Section headings of the statistics page |
| `stats_label` | `#c0caf5` | Task names and numbers |
| `stats_dim` | `#565f89` | Secondary text, empty states, days without pomodoros |
| `stats_estimated` | `#2ac3de` | The estimated part of a bar in the worst estimates |
| `stats_overrun_worst` | `#f7768e` | The part over the estimate for the worst task; the 10th gets `stats_overrun_mild` and the rest a blend |
| `stats_overrun_mild` | `#e0af68` | See above |
| `stats_chart_low` | `#3d59a1` | Bar of a day with few pomodoros; days blend up to `stats_chart_high` |
| `stats_chart_high` | `#bb9af7` | Bar of the busiest day |
| `stats_today` | `#ff9e64` | Today's bar and label |
| `stats_bar_text` | `#1a1b26` | The number drawn on a bar |

### Keyboard

Keys are strings. Modifiers (`Ctrl+`, `Alt+`, `Shift+`) and names are case-insensitive, but a single
character is not: `"c"` and `"C"` are different keys.

Supported names: `Enter`, `Esc`, `Tab`, `Backspace`, `Space`, `Up`, `Down`, `Left`, `Right`,
`Home`, `End`, `PageUp`, `PageDown`, `Delete`, `Insert`, `F1`-`F24`. Examples: `"q"`, `"Ctrl+j"`,
`"Alt+x"`, `"Enter"`, `"+"`, `"Ctrl++"`.

| Option | Default | Action |
| --- | --- | --- |
| `quit` | `q` | Quit |
| `toggle_pomodoro` | `s` | Start / stop |
| `pause_pomodoro` | `p` | Pause / resume |
| `skip_break` | `b` | Skip the break |
| `add_task` | `a` | Add a task |
| `edit_task` | `e` | Edit the selected task |
| `toggle_done` | `x` | Toggle done |
| `delete_task` | `d` | Delete the selected task |
| `clear_completed` | `c` | Clear completed tasks |
| `clear_all` | `C` | Clear all tasks |
| `increase_estimate` | `+` | More estimated pomodoros |
| `decrease_estimate` | `-` | Fewer estimated pomodoros |
| `confirm_quit` | `y` | Answer yes to "Quit ptc?" (the quit key again also quits) |
| `cancel_quit` | `n` | Answer no to "Quit ptc?" (`Esc` too, as `cancel_task`) |
| `show_stats` | `i` | Open (and close) the statistics page |
| `close_stats` | `Esc` | Leave the statistics page |
| `select_next` | `j` | Select next task |
| `select_previous` | `k` | Select previous task |
| `move_task_down` | `Ctrl+j` | Move task down |
| `move_task_up` | `Ctrl+k` | Move task up |
| `confirm_task` | `Enter` | Save the task being typed |
| `cancel_task` | `Esc` | Cancel typing |

Typing text, `Backspace` while typing and the other editing keys are fixed. In a terminal, `Ctrl+j`
works because the app runs in raw mode, where it is not turned into `Enter`.

### Pomodoro

| Option | Default | Meaning |
| --- | --- | --- |
| `work_minutes` | `25` | Length of a pomodoro (whole number) |
| `short_break_minutes` | `5` | Length of a short break |
| `long_break_minutes` | `15` | Length of a long break |
| `long_break_interval` | `4` | Every Nth pomodoro is followed by a long break |
| `auto_start_break` | `false` | Start the break by itself; if `false`, it waits for `s` |
| `notifications` | `true` | Desktop notification when a phase ends |
| `auto_complete_tasks` | `false` | Mark a task as done as soon as its completed pomodoros reach the estimate. When `false`, the count keeps growing (`3/2`) until you mark it done with `x` |

Numbers must be whole numbers (`30`, not `30.0`).

## Plugins

Plugins are Lua 5.4 scripts that **react to events**. They can read and change configuration and
replace the task list, but they cannot add hotkeys or UI.

> Plugins are **not sandboxed**. `io`, `os` and the rest of the standard library are available, so a
> plugin can read and write files and run commands. Only install plugins you trust.

### Where plugins live

Every `*.lua` file in `~/.config/ptc/plugins/` is loaded at startup, in file-name order (prefix
names with numbers, like `00-config.lua`, to control order). Files named `<name>.<preset>.lua` are
only loaded with `--preset <preset>` (see [Presets](#presets)). The directory is
`$XDG_CONFIG_HOME/ptc/plugins` if that variable is set. The path is also available to plugins as
`ptc.plugins_dir`.

Two built-in core plugins are always loaded first: `plugins/core_persist.lua` (saves tasks) and
`plugins/core_status_file.lua` (publishes the status file). They are good examples to read.

### The `ptc` API

| Call | Description |
| --- | --- |
| `ptc.on(event, fn)` | Register a handler. An unknown event name is an error. You can register several handlers per event, from several plugins. |
| `ptc.config(table)` | Merge a partial config (see [Configuration](#configuration)). |
| `ptc.set_tasks(list)` | Replace the task list. Does not trigger `tasks_changed`. |
| `ptc.write_file(path, text)` | Writes `text` to `path` through a temporary file and a rename, so a crash never leaves a half-written file. Prefer it to `io.open` + `os.rename`, which cannot replace a file on Windows. |
| `ptc.json.encode(value)` | Lua value to a pretty-printed JSON string. |
| `ptc.json.decode(text)` | JSON string to a Lua value. |
| `ptc.data_dir` | Directory for plugin data, `~/.local/share/ptc` (created for you). |
| `ptc.plugins_dir` | Directory plugins are loaded from. |
| `ptc.preset` | The `--preset` name, or `nil` without one (see [Presets](#presets)). |
| `ptc.status_file` | Path of the status file written by the core plugin (see [Integrations](#integrations)). |

### Events

| Event | Payload | When |
| --- | --- | --- |
| `startup` | none | Once, after all plugins are loaded and before the first draw |
| `quit` | none | Once, when the app exits |
| `tasks_changed` | list of tasks | Whenever the task list changes (add, edit, delete, reorder, estimate, done, a pomodoro being credited, ...) |
| `pomodoro_state_changed` | state table | Whenever the pomodoro starts, stops, pauses, resumes, changes phase, a break becomes ready, or the **current task** changes (see below) |

A task is a table (`id` is assigned by ptc, a plugin does not need to set it):

```lua
{ id = 1791000000000000000, text = "Write the README", estimated_pomodoros = 3, completed_pomodoros = 1, done = false }
```

The `pomodoro_state_changed` payload:

```lua
{
  state = "work",            -- "idle" | "work" | "short_break" | "long_break"
  previous = "idle",         -- the state before this change
  paused = false,
  waiting = false,           -- a break is set up and waiting for the start key
  completed_pomodoros = 0,   -- finished pomodoros in this session
  ends_at = 1790000000,      -- Unix time (seconds) the phase ends; only present while counting down
  remaining_seconds = 1500,  -- time left (the full phase length when idle or waiting)
  current_task = { text = "Write the README", estimated_pomodoros = 3,
                   completed_pomodoros = 1, done = false },  -- absent (nil) when no task is open
  idle_since = 1789998000,   -- Unix time (seconds); only present while idle after a break finished by itself
  changed = { "state", "current_task" },  -- what differs from the previous event
}
```

The **current task** is the first task that is not done, the one a finished pomodoro is credited to. The
event is also sent when it changes: the current task is marked done, deleted, moved, or another task
becomes the first open one, and also when the current task's own data changes (its text, estimate or
completed count). In that case `state` and `previous` are the same, so use `changed` to tell why you
were called. `changed` is a list with any of `"state"`, `"paused"`, `"waiting"` and `"current_task"`.
When the last open task goes away, `current_task` is absent and `changed` contains `"current_task"`.

Notes:

- `tasks_changed` and `pomodoro_state_changed` are not sent for the initial load at startup.
- Handlers run on the UI thread, so keep them quick. A slow handler freezes the screen.
- `ptc.set_tasks` and `ptc.config` can be called from a handler (for example from `startup`) and
  take effect right after it. Tasks loaded this way do not echo back as `tasks_changed`.
- Estimates below 1 in `ptc.set_tasks` are raised to 1. Missing fields default to
  `estimated_pomodoros = 1`, `completed_pomodoros = 0` and `done = false`; `text` is required.

### Example: run a command when a break starts

`~/.config/ptc/plugins/10-break-sound.lua`:

```lua
local function has(list, value)
  for _, item in ipairs(list) do
    if item == value then return true end
  end
  return false
end

ptc.on("pomodoro_state_changed", function(e)
  local in_break = e.state == "short_break" or e.state == "long_break"
  -- The break just started: the phase changed, or a waiting break was started (not a resume
  -- after a pause, and not a change of the current task).
  local started = has(e.changed, "state") or has(e.changed, "waiting")
  if in_break and started and not e.waiting and not e.paused then
    os.execute("paplay /usr/share/sounds/freedesktop/stereo/complete.oga &")
  end
end)
```

(End the command with `&` so it doesn't block the UI.)

### Example: log finished pomodoros

```lua
local log_path = ptc.data_dir .. "/pomodoros.log"

ptc.on("pomodoro_state_changed", function(e)
  -- `previous` is only different from `state` when the phase changed.
  if e.previous == "work" and e.state ~= "work" and e.state ~= "idle" then
    local file = assert(io.open(log_path, "a"))
    file:write(os.date("%Y-%m-%d %H:%M"), " pomodoro #", e.completed_pomodoros, " finished\n")
    file:close()
  end
end)
```

### Persistence

The core plugin saves the task list to `~/.local/share/ptc/tasks.json` (`tasks.<preset>.json` with
`--preset`) on every `tasks_changed` (it
writes a temporary file and renames it, so a crash can't corrupt the list) and loads it on
`startup`.

If several plugins call `ptc.set_tasks`, the last call wins. A plugin that calls it on `startup` would
overwrite the saved tasks, so use it with care.

### Errors

A plugin that fails to load, a handler that raises an error, or a rejected `ptc.config` patch never
crashes the app. The messages are collected and printed to stderr **after the app exits**, so they
don't garble the screen. If something doesn't seem to work, quit and read the output. For handlers,
the message includes the event name; for load errors, the plugin file name.

## Integrations

### Pomodoro in your Neovim statusline

1. **The status file.** The always-on core plugin `plugins/core_status_file.lua` writes the pomodoro
   state to `$XDG_RUNTIME_DIR/ptc-status.json` (or `/tmp/ptc-status.json`, or in the temporary folder on Windows; set `PTC_STATUS_FILE`
   before starting ptc to change it) on startup and on every state change, and `{"state":"off"}`
   when ptc quits. The path is also available to plugins as `ptc.status_file`.

   The file looks like this. While a phase is counting down it has `ends_at`, so readers compute
   `ends_at - now` themselves and ptc doesn't need to write every second. When paused, waiting or
   idle, `ends_at` is absent and `remaining_seconds` is used.
   After a break that finished by itself, `state` is `idle` and `idle_since` holds the Unix time it
   finished (the app shows `Idle for MM:SS`); any other idle has no `idle_since`.

   ```json
   {
     "state": "work",
     "paused": false,
     "waiting": false,
     "ends_at": 1790000000,
     "remaining_seconds": 1500,
     "completed_pomodoros": 2,
     "current_task": {
       "text": "Write the README",
       "estimated_pomodoros": 3,
       "completed_pomodoros": 1,
       "done": false
     },
     "updated_at": 1789998500
   }
   ```

2. **Install the Neovim module (0.10+).** This repository is also a Neovim plugin: the module lives
   in `contrib/nvim/lua/ptc.lua`, so the plugin manager must add the `contrib/nvim` subdirectory to
   the runtimepath.

   packer.nvim:

   ```lua
   use {
     'andersondanilo/pomodoro-time-chamber',
     rtp = 'contrib/nvim',
     config = function() require('ptc').setup() end,
   }
   ```

   lazy.nvim:

   ```lua
   {
     'andersondanilo/pomodoro-time-chamber',
     config = function(plugin)
       vim.opt.rtp:append(plugin.dir .. '/contrib/nvim')
       require('ptc').setup()
     end,
   }
   ```

   Or copy `contrib/nvim/lua/ptc.lua` to `lua/ptc.lua` in your Neovim config. `setup()` re-reads the
   file and redraws the statusline every second.

3. **Put it in your statusline.** `require('ptc').status()` returns the text.

   ```lua
   -- plain statusline:
   vim.o.statusline = "%f %= %{v:lua.require'ptc'.status()}"

   -- lualine:
   require("lualine").setup({ sections = { lualine_x = { require("ptc").status } } })
   ```

   vim-airline (shown before the filetype in the right-hand section):

   ```lua
   vim.cmd [[
     function! PtcStatus()
       return luaeval("require('ptc').status()")
     endfunction
     function! PtcAirlineInit()
       call airline#parts#define_function('ptc', 'PtcStatus')
       let g:airline_section_x = airline#section#create_right(['ptc', 'filetype'])
     endfunction
     autocmd User AirlineAfterInit call PtcAirlineInit()
   ]]
   ```

   **Complete example for packer.nvim + vim-airline** (add it inside `packer.startup`, then run
   `:PackerSync`):

   ```lua
   use {
     'andersondanilo/pomodoro-time-chamber',
     rtp = 'contrib/nvim',  -- the Neovim module lives in a subdirectory of the repo
     config = function()
       require('ptc').setup()  -- re-reads the status file and redraws every second

       vim.cmd [[
         function! PtcStatus()
           return luaeval("require('ptc').status()")
         endfunction
         function! PtcAirlineInit()
           call airline#parts#define_function('ptc', 'PtcStatus')
           let g:airline_section_x = airline#section#create_right(['ptc', 'filetype'])
         endfunction
         autocmd User AirlineAfterInit call PtcAirlineInit()
       ]]
     end,
   }
   ```

   This only installs the Neovim module. The `ptc` binary still has to be built and running for the
   status file to exist.

   It shows, for example, `🍅 Focus 12:28`, `🍅 Break 03:20 (paused)` or `🍅 Break 05:00 (ready)`,
   and nothing when ptc is not running (or died: a counting phase more than 5 seconds past its
   `ends_at` is ignored). A plain idle (never started, or stopped by hand) is hidden too, but the idle
   that follows a finished break shows the same message as the app, `🍅 Idle for 02:44`, counting up
   until you start the next pomodoro.

### Pomodoro in your tmux status line

`contrib/tmux/ptc-status.sh` reads the status file and prints the timer and the current task
(`🍅 Focus 12:34 · Write the README`, `🍅 Break 03:20 (paused) · Write the README`, ...), or nothing
when ptc is not running or plain idle. After a break that finished by itself it shows `🍅 Idle for 02:44`
(no task name), like the app. Long task names are cut to 30 characters with `…`; set
`PTC_TMUX_MAX_TASK` (for example `export PTC_TMUX_MAX_TASK=50` before starting tmux, or
`tmux set-environment -g PTC_TMUX_MAX_TASK 50`) to change that. It needs only bash, grep and sed.

1. Put the script somewhere, e.g. `~/.config/tmux/ptc-status.sh`, and make it executable
   (`install -m755 contrib/tmux/ptc-status.sh ~/.config/tmux/ptc-status.sh`).
2. Add to `~/.tmux.conf`:

   ```tmux
   set -g status-interval 1          # re-run the #(...) commands every second
   set -g status-right-length 80
   set -gF @status_right_base "#{status-right}"
   set -g status-right '#[fg=red]#(~/.config/tmux/ptc-status.sh)#[default] #{E:@status_right_base}'
   ```

   If you already use `status-right`, just add the `#(~/.config/tmux/ptc-status.sh)` part to it.
3. Reload: `tmux source-file ~/.tmux.conf`.

If you set `PTC_STATUS_FILE` for ptc, tmux needs the same variable
(`tmux set-environment -g PTC_STATUS_FILE /your/path`).

### Pomodoro in your waybar

`contrib/waybar/ptc-status.sh` is a [waybar](https://github.com/Alexays/Waybar) custom module. It shows
the same text as the tmux script (`🍅 Focus 12:34 · Write the README`, `🍅 Idle for 02:44`, ...) and hides
itself when ptc is not running or plain idle. The tooltip has the full task name, its
completed/estimated pomodoros and the pomodoros completed in this run. It needs bash and
[jq](https://jqlang.org). Task names are cut to 30 characters; set `PTC_WAYBAR_MAX_TASK` to change that.

1. Install the script:
   `install -Dm755 contrib/waybar/ptc-status.sh ~/.config/waybar/scripts/ptc-status.sh`.
2. Add `"custom/ptc"` to one of the module lists (e.g. `modules-right`) of `~/.config/waybar/config.jsonc`,
   and define it:

   ```jsonc
   "custom/ptc": {
       "exec": "~/.config/waybar/scripts/ptc-status.sh",
       "return-type": "json",
       "interval": 1
   }
   ```

3. Optionally style it in `style.css`. The classes are `work`, `short_break`, `long_break` and `idle`,
   plus `paused` or `waiting` (a break that is ready to start):

   ```css
   #custom-ptc.work { color: #e06c75; }
   #custom-ptc.short_break, #custom-ptc.long_break { color: #98c379; }
   #custom-ptc.paused, #custom-ptc.idle { color: #5a6374; }
   ```

4. Reload: `pkill -USR2 -x waybar`.

If you set `PTC_STATUS_FILE` for ptc, waybar must be started with the same variable, or set it in the
module: `"exec": "PTC_STATUS_FILE=/your/path ~/.config/waybar/scripts/ptc-status.sh"`.

Any other program can read the same file, for example a polybar or i3blocks script. If you run
several ptc instances at once, give each its own `PTC_STATUS_FILE`.

## Releases

Releases are automated with [release-please](https://github.com/googleapis/release-please). It reads
the commit messages on `master`, so they must follow [Conventional Commits](https://www.conventionalcommits.org)
(`feat: ...`, `fix: ...`, `feat!: ...` for breaking changes; `chore:`/`docs:` don't trigger a release).

1. release-please keeps a "release PR" open that bumps the version in `Cargo.toml` and updates
   `CHANGELOG.md`.
2. Merging that PR creates the tag (`vX.Y.Z`) and the GitHub release.
3. The workflow then builds the binaries (Linux, macOS Apple Silicon and Intel, Windows) and attaches
   them with their `.sha256` files to the release.

The next version is computed from the commits since the last release: `fix:` bumps the patch
(`1.0.0` -> `1.0.1`), `feat:` the minor (`1.1.0`) and a breaking change (`feat!:` or a
`BREAKING CHANGE:` footer) the major (`2.0.0`).

The first release is `1.0.0`. The project started at `0.1.0` with history that is not in
Conventional Commits, so that version is forced by a commit with a `Release-As: 1.0.0` footer (the
`chore: release 1.0.0` commit). After it is released, versions follow the rules above.

### One-time setup: the `RELEASE_PLEASE_TOKEN` secret

release-please authenticates with a personal access token stored as the repository secret
`RELEASE_PLEASE_TOKEN` (it replaces the default token, so you don't have to enable "Allow GitHub
Actions to create and approve pull requests").

1. Create a fine-grained token: GitHub > Settings > Developer settings > Personal access tokens >
   Fine-grained tokens > Generate new token.
   - Repository access: **Only select repositories** > this repository.
   - Repository permissions: **Contents** (read and write), **Pull requests** (read and write) and
     **Issues** (read and write; release-please uses labels). Metadata (read) is added automatically.
   - Pick an expiration and set a reminder to renew it, because releases stop working when it expires.
2. Add it as a secret: repository Settings > Secrets and variables > Actions > New repository secret,
   name `RELEASE_PLEASE_TOKEN`, value the token. Or with the GitHub CLI: `gh secret set RELEASE_PLEASE_TOKEN`.
3. Re-run the latest "Release" workflow (Actions tab), or push a commit to `master`.

A classic token with the `repo` scope also works.

## Development

```sh
cargo test                                   # all the tests
cargo fmt --check                            # formatting
cargo clippy --all-targets -- -D warnings    # lint
```

The same three checks run in CI (`.github/workflows/ci.yml`) on every push and pull request, and must pass.

Architecture notes and project conventions are in [`CLAUDE.md`](CLAUDE.md).
