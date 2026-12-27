# tmux shortcuts

**How to read these:** `Ctrl-b` alone does nothing. Press `Ctrl-b`, let go, then press the next key.
Below, `b` + key means exactly that. Keys marked "no `Ctrl-b`" are pressed directly.

- **Session**: its own separate tmux, with its own windows (one per project)
- **Window**: like a tab, fills the whole screen
- **Pane**: a split inside a window

## Sessions

| Keys | Action |
|---|---|
| `b` `:` then `new -s "4- Name"` | **New session** |
| `b` `s` then `1`-`9` | Go to a session by number |
| `b` `s` | List all sessions: arrows + Enter, or press the number in brackets |
| `b` `(` / `)` | Previous / next session (by name) |
| `b` `L` (capital) | Back to the last session |
| `b` `$` | Rename the session |
| `b` `d` | Leave tmux, everything keeps running |

**New session** from inside tmux: `b` `:` then type one of these and press Enter

```
new -s "4- Phone app"
new -s "4- Phone app" -c ~/WebDev/my-project
```

The second one also sets its base folder. Names with spaces need the quotes, and the number
at the start sets its place in the list.

From a normal terminal, outside tmux:

```sh
tmux new -s work          # create
tmux ls                   # list
tmux attach -t work       # go back in
```

**Order:** sessions can't be moved by hand, but the list is always sorted by name (set in `tmux.conf`).
Start the names with a number (`1- Work`) and rename them with `b` `$` to change the order.

Sessions don't survive a restart of the Mac.

## Windows

| Keys | Action |
|---|---|
| `b` `c` | New window |
| `b` `1`-`9` | Go to a window by number |
| `b` `n` / `p` | Next / previous window |
| `b` `l` | Back to the last window |
| `b` `w` | List all windows, with previews |
| `b` `,` | Rename the window |
| `b` `&` | Close the window and all its panes |
| Click its number (no `Ctrl-b`) | Go to that window |
| Right-click its number (no `Ctrl-b`) | Menu: swap left / right, rename, kill |

Move the current window: `b` `:` then

```
swapw -d -t -1
swapw -d -t +1
```

`-1` moves it left, `+1` moves it right.

Move the current window to another session: `b` `.` then the session's name with a colon, and Enter

```
Side project:
```

The start of the name is enough (`Side:`). You stay in the session you're in. If it was that
session's only window, the session closes and you leave tmux: `tmux attach` brings you back in.

## Panes

| Keys | Action |
|---|---|
| `b` `%` | Split side by side |
| `b` `"` | Split top and bottom |
| `Ctrl-h` / `j` / `k` / `l` (no `Ctrl-b`) | Go left / down / up / right, also through vim splits |
| `b` arrows | Go to the pane in that direction |
| `b` `q` then a number | Show pane numbers and jump to one |
| `Shift` + arrows (no `Ctrl-b`) | Resize |
| `b` `z` | Zoom to full screen, again to go back |
| `b` `{` / `}` | Swap with the previous / next pane |
| `b` `Space` | Next layout |
| `b` `!` | Move the pane out into its own window |
| `b` `t` | Rename the pane |
| `b` `x` | Close the pane |

## Base folder

New windows and panes open in the folder the session was started in. To change it, `b` `:` then

```
attach -c ~/WebDev/my-project
attach -c "#{pane_current_path}"
neww -c ~/WebDev/my-project
```

1. All new windows and panes of this session open there
2. Same, with the folder you're in now
3. Only one new window opens there

What is already open stays where it is.

## Other

| Keys | Action |
|---|---|
| `b` `h` | Open this cheat sheet in a popup, `q` to close |
| `b` `[` | Scroll back through the output, `q` to leave |
| `b` `Ctrl-l` | Clear the screen (plain `Ctrl-l` moves between panes) |
| `b` `r` | Reload `tmux.conf` after a change, no restart needed |
| `b` `I` (capital) | Install new plugins |
| `b` `?` | List every shortcut |

## Optional config lines

Not in `tmux.conf` when this was written. Add them, then reload with `b` `r`.

```
# Open new windows and splits in the current folder
bind c new-window -c "#{pane_current_path}"
bind % split-window -h -c "#{pane_current_path}"
bind '"' split-window -v -c "#{pane_current_path}"
```
