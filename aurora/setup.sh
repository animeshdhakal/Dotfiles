#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

sudo dnf copr enable -y imput/helium
sudo dnf copr enable -y atim/starship
sudo dnf copr enable -y lihaohong/yazi

sudo dnf install -y --allowerasing \
  sway sway-config-minimal swaybg swayidle swaylock \
  waybar foot fuzzel dunst \
  wl-clipboard cliphist grim slurp brightnessctl \
  xdg-desktop-portal xdg-desktop-portal-wlr polkit \
  helium-bin \
  zsh jetbrains-mono-fonts starship tmux ripgrep fd-find zoxide bat eza trash-cli fzf yazi \
  git neovim btop rclone wireguard-tools unzip

mkdir -p "$HOME/.local/share/fonts/JetBrainsMonoNerdFont"
curl -fsSL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip -o /tmp/JetBrainsMono.zip
unzip -oq /tmp/JetBrainsMono.zip -d "$HOME/.local/share/fonts/JetBrainsMonoNerdFont"
rm -f /tmp/JetBrainsMono.zip
fc-cache -f

curl -fsSL https://antigravity.google/cli/install.sh | bash
curl -fsSL https://mitos.computer/install.sh | sh

flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user -y https://getartcraft.com/apps/pdfcraft/pdfcraft-oci.flatpakref

sudo timedatectl set-timezone Asia/Kathmandu

printf '%s\n' 'SUBSYSTEM=="power_supply", KERNEL=="macsmc-battery", ATTR{charge_control_end_threshold}="80"' | sudo tee /etc/udev/rules.d/80-battery-charge-limit.rules >/dev/null
sudo udevadm control --reload-rules
sudo udevadm trigger --subsystem-match=power_supply

mkdir -p "$HOME/cloud" "$HOME/Pictures/Screenshots" "$HOME/.bin" "$HOME/.config"
cp -a "$SCRIPT_DIR/.zshrc" "$SCRIPT_DIR/.zprofile" "$HOME/"
cp -a "$SCRIPT_DIR/.bin/." "$HOME/.bin/"
cp -a "$SCRIPT_DIR/.config/." "$HOME/.config/"
chmod +x "$HOME/.bin/power-menu"

systemctl --user daemon-reload
systemctl --user enable rclone-gdrive.service

gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' || true

if [ "${SHELL:-}" != "$(command -v zsh)" ]; then
  chsh -s "$(command -v zsh)"
fi
