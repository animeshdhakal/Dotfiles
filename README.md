# Dotfiles

Linux (Aurora Fedora Remix / Sway) configuration files. The repository root mirrors `$HOME`, so `.zshrc` belongs at `~/.zshrc` and `.config/sway/config` at `~/.config/sway/config`.

```
dotfiles/
├── .bin/             # Scripts (audio-menu, bt-menu, clip-menu, emoji-menu, power-menu, toggle-mirror, toggle-yazi, wifi-menu)
├── .config/          # Configs (dunst, fontconfig, foot, fuzzel, keyd, mitos, starship, sway, systemd, waybar, wl-kbptr, xdg-desktop-portal, yazi)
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
