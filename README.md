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
