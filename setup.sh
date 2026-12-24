#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

sudo dnf copr enable -y imput/helium
sudo dnf copr enable -y atim/starship
sudo dnf copr enable -y lihaohong/yazi

sudo dnf install -y --allowerasing \
  sway sway-config-minimal swaybg swayidle swaylock xorg-x11-server-Xwayland \
  waybar foot fuzzel dunst \
  wl-clipboard cliphist grim slurp brightnessctl wl-mirror playerctl \
  xdg-desktop-portal xdg-desktop-portal-gtk xdg-desktop-portal-wlr polkit \
  mate-polkit gnome-keyring gnome-keyring-pam \
  adw-gtk3-theme \
  helium-bin \
  zsh jetbrains-mono-fonts google-noto-color-emoji-fonts starship tmux ripgrep fd-find zoxide bat eza trash-cli fzf yazi \
  git neovim btop rclone wireguard-tools unzip \
  docker-ce docker-cli docker-compose docker-buildx

mkdir -p "$HOME/.local/share/fonts/JetBrainsMonoNerdFont"
curl -fsSL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip -o /tmp/JetBrainsMono.zip
unzip -oq /tmp/JetBrainsMono.zip -d "$HOME/.local/share/fonts/JetBrainsMonoNerdFont"
rm -f /tmp/JetBrainsMono.zip
fc-cache -f

curl -fsSL https://antigravity.google/cli/install.sh | bash
curl -fsSL https://mitos.computer/install.sh | sh
curl -fsSL https://astral.sh/uv/install.sh | sh
curl -fsSL https://bun.sh/install | bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y

curl -fsSL "https://github.com/gelenmedya/rustyfiles/releases/latest/download/rustyfiles-linux-$(uname -m).rpm" -o /tmp/rustyfiles.rpm
sudo dnf install -y /tmp/rustyfiles.rpm
rm -f /tmp/rustyfiles.rpm

flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user -y flathub org.onlyoffice.desktopeditors
flatpak install --user -y flathub org.cryptomator.Cryptomator
flatpak install --user -y flathub md.obsidian.Obsidian
flatpak install --user -y flathub io.mpv.Mpv
flatpak remote-add --user --if-not-exists artcraft-oci https://getartcraft.com/artcraft-oci.flatpakrepo
flatpak install --user -y artcraft-oci ai.storyteller.artcraft-launcher

sudo timedatectl set-timezone Asia/Kathmandu

printf '%s\n' 'SUBSYSTEM=="power_supply", KERNEL=="macsmc-battery", ATTR{charge_control_end_threshold}="80"' | sudo tee /etc/udev/rules.d/80-battery-charge-limit.rules >/dev/null
sudo udevadm control --reload-rules
sudo udevadm trigger --subsystem-match=power_supply

if command -v aurora-speaker-upgrade >/dev/null 2>&1; then
  if ! sudo aurora-speaker-upgrade status | grep -q '"switched": true'; then
    sudo aurora-speaker-upgrade --check
    sudo aurora-speaker-upgrade run
  fi
fi

mkdir -p "$HOME/cloud" "$HOME/Pictures/Screenshots" "$HOME/Pictures/Wallpapers" "$HOME/.bin" "$HOME/.config"
cp -a "$SCRIPT_DIR/.zshrc" "$SCRIPT_DIR/.zprofile" "$SCRIPT_DIR/.tmux.conf" "$HOME/"
cp -a "$SCRIPT_DIR/.bin/." "$HOME/.bin/"
cp -a "$SCRIPT_DIR/.config/." "$HOME/.config/"
chmod +x "$HOME/.bin/power-menu" "$HOME/.bin/toggle-mirror" "$HOME/.bin/audio-menu"

sudo systemctl enable --now docker.service
sudo usermod -aG docker "$USER"

systemctl --user daemon-reload
systemctl --user enable rclone-gdrive.service gnome-keyring-daemon.service
systemctl --user mask aurora-display-light.service || true

if [ -f /etc/pam.d/login ] && ! grep -q 'pam_gnome_keyring.so' /etc/pam.d/login; then
  sudo sed -i \
    -e '/^auth[[:space:]]\+include[[:space:]]\+postlogin$/a auth       optional     pam_gnome_keyring.so' \
    -e '/^session[[:space:]]\+include[[:space:]]\+postlogin$/a session    optional     pam_gnome_keyring.so auto_start' \
    /etc/pam.d/login
fi

mkdir -p "$HOME/.local/share/keyrings"
printf 'login' > "$HOME/.local/share/keyrings/default"

gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' || true
gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark' || true

mkdir -p "$HOME/.config/gtk-3.0" "$HOME/.config/gtk-4.0"
cat > "$HOME/.config/gtk-3.0/settings.ini" <<'EOF'
[Settings]
gtk-theme-name=adw-gtk3-dark
gtk-application-prefer-dark-theme=1
EOF
cat > "$HOME/.config/gtk-4.0/settings.ini" <<'EOF'
[Settings]
gtk-application-prefer-dark-theme=1
EOF

if [ "${SHELL:-}" != "$(command -v zsh)" ]; then
  chsh -s "$(command -v zsh)"
fi
