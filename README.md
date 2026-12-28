# Dotfiles

Linux (Aurora Fedora Remix / Sway) configuration files. The repository root mirrors `$HOME`, so `.zshrc` belongs at `~/.zshrc` and `.config/sway/config` at `~/.config/sway/config`.

```
dotfiles/
├── .bin/             # User scripts (symlinked to ~/.bin)
├── .config/          # Configs (dunst, fontconfig, foot, fuzzel, keyd, mitos, starship, sway/scripts, systemd, waybar, wl-kbptr, xdg-desktop-portal, yazi)
├── greetd/           # greetd + tuigreet config, environments, and PAM config
├── Pictures/         # Wallpapers (background.jpg)
├── .tmux.conf
├── .zshrc
├── post.sh           # Optional post-install cleanup script
└── setup.sh          # Aurora Linux setup script
```

## Setup

```sh
cd ~/dotfiles
./setup.sh
```

To remove unneeded default desktop apps afterward:

```sh
./post.sh
```

## Shortcuts

### Sway (`Super` = `Mod4`)

Convention (strict modifier layers): `Super` = core/WM/focus/layout/workspaces/pointer, `Super+Shift` = move/spatial (+ reload/exit), `Super+Alt` = apps & TUIs, `Super+Ctrl` = system/menus/utilities (`+Shift` = all/full, `+Alt` = alt variant).

| Group | Shortcut | Action |
|---|---|---|
| Core | `Super+Return` / `Super+Space` / `Super+q` | Terminal / launcher / close window |
| Core | `Super+/` / `Super+.` | Keybinds cheatsheet / emoji picker |
| Windows | `Super+hjkl` / `Super+Shift+hjkl` | Focus / move window |
| Windows | `Super+a` / `Super+r` | Focus parent / resize mode (`hjkl` 30px, `Shift+hjkl` 10px) |
| Workspaces | `Super+1..0` / `Super+Shift+1..0` | Switch / move to workspace |
| Workspaces | `Super+Tab` / `Super+[` / `Super+]` | Back & forth / prev / next workspace |
| Workspaces | `Super+Shift+[` / `Super+Shift+]` | Move window to prev / next workspace & follow |
| Outputs | `Super+o` / `Shift+o` / `Ctrl+o` | Focus output / move window / move workspace |
| Layout | `Super+b` / `v` / `s` / `w` / `e` | Split H / V / stacking / tabbed / toggle |
| Layout | `Super+f` / `t` / `-` / `Shift+-` | Fullscreen / floating / show / move scratchpad |
| Session | `Super+Shift+c` / `Super+Shift+e` | Reload / exit Sway |
| Pointer | `Super+u` / `Super+i` | `wl-kbptr` grid click / scroll |
| Apps | `Super+Alt+b` / `f` / `m` / `r` / `y` | Browser / files (`yazi`) / mail (`aerc`) / resources (`btop`) / music (`ytm`) |
| System | `Super+Ctrl+a` / `b` / `w` / `d` | Audio / Bluetooth (`bluetui`) / Wi-Fi (`nmtui`) / display mode |
| System | `Super+Ctrl+k` / `v` / `t` / `l` / `p` | Passwords (`rbw`) / clipboard / touchpad toggle / lock / power menu |
| Screenshots | `Super+Ctrl+s` / `Ctrl+Shift+s` / `Ctrl+Alt+s` | Region / full / window |
| Notifications | `Super+Ctrl+n` / `Ctrl+Shift+n` / `Ctrl+Alt+n` / `Ctrl+h` | Close / close all / toggle DND / history |

### tmux (`Prefix` = `Ctrl+a`)

| Shortcut | Action |
|---|---|
| `Prefix` `|` or `%` / `-` or `"` | Horizontal / vertical split (cwd) |
| `Prefix` `c` / `r` | New window (cwd) / reload config |
| `Prefix` `hjkl` / `HJKL` | Select / resize pane |
| Copy mode (`vi`) | `v` select, `Ctrl+v` block, `y` yank to `wl-copy` |

### keyd

| Shortcut | Action |
|---|---|
| Tap / Hold `CapsLock` | `Esc` / nav layer (`hjkl` arrows, `w/b` words, `0/4` line, `g` top, `u/d` page, `x` del) |
| `CapsLock+v` | Toggle persistent Vim mode (`i`/`a`/`o`/`Esc`/`CapsLock` exits) |
