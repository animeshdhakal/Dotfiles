# Dotfiles

Linux (Aurora Fedora Remix / dwl) configuration files. The repository root mirrors `$HOME`, so `.zshrc` belongs at `~/.zshrc` and `.local/bin/dwl-session` at `~/.local/bin/dwl-session`.

```
dotfiles/
├── .config/          # Configs (bat, btop, environment.d, fnott, fontconfig, foot, fuzzel, imv, kanshi, keyd, lazygit, mitos, starship, systemd, wl-kbptr, xdg-desktop-portal, xdg-desktop-portal-termfilechooser, yazi, zathura)
├── .local/bin/       # dwl session and utility scripts (dwl-session, dwlb-status, dwl-audio, dwl-bg, dwl-clip, dwl-emoji, dwl-keybinds, dwl-lock, dwl-mirror, dwl-power, dwl-shot)
├── dwl/              # dwl v0.9 config.h and dwl.patch
├── dwl-bg/           # Wayland layer-shell wallpaper daemon (dwl-bg.c and Makefile)
├── dwlb/             # dwlb config.h and dwlb.patch
├── waylock/          # waylock v1.6.0 patch (JPEG/PNG background image support)
├── greetd/           # greetd + tuigreet config, dwl.desktop, environments, and PAM config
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

### dwl (`Super` = `Mod4`)

| Group | Shortcut | Action |
|---|---|---|
| Core | `Super+Return` / `Super+Space` / `Super+q` | Terminal (`foot`) / launcher (`wmenu-run`) / close window |
| Core | `Super+/` / `Super+.` | Keybinds cheatsheet / emoji picker |
| Windows | `Super+hjkl` / Arrows | Focus prev / next window (or monitor left / right) |
| Windows | `Super+Shift+hjkl` / `Super+Shift+Return` | Move window in layout / promote to master (zoom) |
| Resize | `Super+r` | Resize mode (`h/l` master ±5%, `Shift` ±1%; `j/k` master count; `Enter/Esc/q` exit) |
| Layout | `Super+e` / `w` / `Shift+f` / `Shift+Space` | Tile / monocle / floating / toggle previous layout |
| Layout | `Super+t` / `f` | Toggle floating / fullscreen |
| Tags | `Super+1..5` / `Super+6..0` | Laptop (`eDP-1`) / external monitor tags |
| Tags | `Super+Shift+1..5` / `Super+Shift+6..0` | Move window to laptop / external monitor tags |
| Tags | `Super+Tab` | Toggle previous tag on current monitor |
| Monitors | `Super+o` / `Super+Shift+o` | Focus / move window to other monitor |
| Mouse | `Super+Left Drag` / `Right Drag` / `Middle Click` | Move (auto-floats) / resize / toggle floating |
| Pointer | `Super+u` / `Super+i` | `wl-kbptr` grid click / scroll |
| System | `Super+Ctrl+a` / `v` / `l` / `p` / `e` | Audio output / clipboard / lock (`waylock`) / power menu / exit `dwl` |
| Screenshots | `Super+Ctrl+s` / `Super+Ctrl+Shift+s` | Region / full screen screenshot |
| Media | `XF86Audio*` / `XF86MonBrightness*` / `XF86KbdBrightness*` | Volume / mute / media / screen & keyboard backlight |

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
