# Dotfiles

My configuration files. The repo root holds the Aurora (Linux/Sway) setup;
macOS and Linux Mint live in their own folders.

```
dotfiles/
├── .bin/             # Aurora scripts (audio-menu, power-menu, toggle-mirror)
├── .config/          # Aurora configs (sway, waybar, foot, fuzzel, dunst, ...)
├── .tmux.conf
├── .zprofile
├── .zshrc
├── setup.sh          # Aurora setup script
├── macos/            # macOS configs (nvim, ghostty, btop, yazi, yabai, skhd, ...)
└── mint/             # Linux Mint setup (i3, zathura, nvim, tmux, wezterm, ...)
```

The root mirrors `$HOME`, so `.zshrc` belongs at `~/.zshrc` and
`.config/sway/config` at `~/.config/sway/config`.

## Setting up Aurora

```sh
cd ~/dotfiles
./setup.sh
```

## Backing up this machine

### macOS

```sh
cd ~/dotfiles/macos
./cp-files.sh          # copy configs from $HOME into macos/
./cp-files.sh --push   # copy, commit and push in one go
```

The script copies a curated list of files/directories (see the `FILES` and
`DIRS` arrays at the top of the script — add or remove entries as needed) and
skips machine-local state and secrets such as `.DS_Store`, `service.json` and
`*.mmdb`.

### Linux Mint

```sh
cd ~/dotfiles/mint
./cp-files.sh
```

Run it from inside `mint/` so the relative `./.config` targets land in the repo.

## Restoring on a new machine

Copy the files back into place from the matching folder, e.g.

```sh
cp -r ~/dotfiles/macos/. ~/  # macOS
cp -r ~/dotfiles/mint/. ~/   # Linux Mint
```

Review the contents before running anything, then restart your shell/apps.
