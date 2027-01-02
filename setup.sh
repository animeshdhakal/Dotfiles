#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

sudo dnf copr enable -y atim/starship
sudo dnf copr enable -y lihaohong/yazi
sudo dnf copr enable -y alternateved/keyd

sudo dnf config-manager addrepo --overwrite --from-repofile=https://brave-browser-rpm-release.s3.brave.com/brave-browser.repo
sudo dnf install -y --allowerasing \
  kanshi wmenu \
  foot fuzzel \
  wl-clipboard cliphist chafa grim slurp brightnessctl wl-mirror playerctl \
  xdg-desktop-portal xdg-desktop-portal-gtk xdg-desktop-portal-wlr polkit \
  mate-polkit gnome-keyring gnome-keyring-pam \
  adw-gtk3-theme \
  brave-origin \
  zsh jetbrains-mono-fonts google-noto-color-emoji-fonts starship tmux ripgrep fd-find zoxide bat eza trash-cli fzf yazi \
  git neovim btop lazygit pinentry-gnome3 jq libnotify power-profiles-daemon rclone wireguard-tools unzip \
  zathura zathura-pdf-mupdf zathura-cb zathura-zsh-completion imv \
  clang-tools-extra greetd tuigreet keyd \
  meson ninja-build zig pam-devel wayland-devel wayland-protocols-devel libxkbcommon-devel libinput-devel wlroots-devel fcft-devel tllist-devel dbus-devel libjpeg-turbo-devel libpng-devel cairo-devel inih-devel \
  docker-ce docker-cli docker-compose docker-buildx

mkdir -p "$HOME/.local/share/fonts/JetBrainsMonoNerdFont"
curl -fsSL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip -o /tmp/JetBrainsMono.zip
unzip -oq /tmp/JetBrainsMono.zip -d "$HOME/.local/share/fonts/JetBrainsMonoNerdFont"
rm -f /tmp/JetBrainsMono.zip
# CBDT bitmap NotoColorEmoji so fuzzel/foot (fcft) render color emojis instead of Fedora's COLRv1 font
curl -fsSL "https://raw.githubusercontent.com/googlefonts/noto-emoji/v2.047/fonts/NotoColorEmoji.ttf" -o "$HOME/.local/share/fonts/NotoColorEmoji.ttf"
fc-cache -f

# Build Unicode emoji list for ~/.local/bin/dwl-emoji (Super + .)
mkdir -p "$HOME/.local/share"
curl -fsSL "https://unicode.org/Public/emoji/latest/emoji-test.txt" | python3 -c '
import os, sys
out = []
group = ""
for line in sys.stdin:
    if line.startswith("# group:"):
        group = line.split(":", 1)[1].strip().lower()
    elif "; fully-qualified" in line and "#" in line:
        parts = line.split("#", 1)[1].strip().split(" ", 2)
        if len(parts) >= 3:
            out.append(f"{parts[0]}  {parts[2]} ({group})")
dest = os.path.expanduser("~/.local/share/emojis.txt")
with open(dest, "w", encoding="utf-8") as f:
    f.write("\n".join(out) + "\n")
'

curl -fsSL https://antigravity.google/cli/install.sh | bash
curl -fsSL https://mitos.computer/install.sh | sh
curl -fsSL https://astral.sh/uv/install.sh | sh
curl -fsSL https://bun.sh/install | bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y

# Mitos LSPs & formatters (no npm)
export PATH="$HOME/.local/bin:$HOME/.bun/bin:$HOME/.cargo/bin:$PATH"
rustup component add rust-analyzer || true
command -v bluetui >/dev/null 2>&1 || cargo install bluetui
uv tool install ty || true
uv tool install ruff || true
bun install -g \
  typescript typescript-language-server \
  vscode-langservers-extracted yaml-language-server bash-language-server \
  @imc-trading/svlangserver

tmp_lsp="$(mktemp -d)"
verible_tag="$(curl -fsSL https://api.github.com/repos/chipsalliance/verible/releases/latest | python3 -c 'import sys,json; print(json.load(sys.stdin)["tag_name"])')"
curl -fsSL -o "$tmp_lsp/verible.tar.gz" "https://github.com/chipsalliance/verible/releases/download/${verible_tag}/verible-${verible_tag}-linux-static-arm64.tar.gz"
tar -xzf "$tmp_lsp/verible.tar.gz" -C "$tmp_lsp"
install -m 0755 "$tmp_lsp"/verible-*/bin/verible-verilog-{ls,format,lint} "$HOME/.local/bin/"

curl -fsSL -o "$tmp_lsp/texlab.tar.gz" "https://github.com/latex-lsp/texlab/releases/latest/download/texlab-aarch64-linux.tar.gz"
tar -xzf "$tmp_lsp/texlab.tar.gz" -C "$tmp_lsp"
install -m 0755 "$tmp_lsp/texlab" "$HOME/.local/bin/"

curl -fsSL -o "$tmp_lsp/tex-fmt.tar.gz" "https://github.com/WGUNDERWOOD/tex-fmt/releases/latest/download/tex-fmt-aarch64-linux.tar.gz"
tar -xzf "$tmp_lsp/tex-fmt.tar.gz" -C "$tmp_lsp"
install -m 0755 "$tmp_lsp/tex-fmt" "$HOME/.local/bin/"

curl -fsSL -o "$tmp_lsp/taplo.gz" "https://github.com/tamasfe/taplo/releases/latest/download/taplo-linux-aarch64.gz"
gunzip "$tmp_lsp/taplo.gz"
install -m 0755 "$tmp_lsp/taplo" "$HOME/.local/bin/"

curl -fsSL -o "$HOME/.local/bin/marksman" "https://github.com/artempyanykh/marksman/releases/latest/download/marksman-linux-arm64"
chmod 0755 "$HOME/.local/bin/marksman"
rm -rf "$tmp_lsp"

# Build & install dwl (v0.9), dwlb, fnott (1.8.0), and waylock (v1.6.0)
mkdir -p "$HOME/Developer" "$HOME/.local/bin"

if [ ! -d "$HOME/Developer/dwl" ]; then
  git clone https://codeberg.org/dwl/dwl.git "$HOME/Developer/dwl"
fi
(
  cd "$HOME/Developer/dwl"
  git checkout -f v0.9
  [ -f "$SCRIPT_DIR/dwl/dwl.patch" ] && git apply "$SCRIPT_DIR/dwl/dwl.patch"
  [ -f "$SCRIPT_DIR/dwl/config.h" ] && cp "$SCRIPT_DIR/dwl/config.h" config.h
  rm -f dwl
  make -j"$(nproc)" dwl
  install -Dm755 dwl "$HOME/.local/bin/dwl"
)

if [ ! -d "$HOME/Developer/dwlb" ]; then
  git clone https://github.com/kolunmi/dwlb.git "$HOME/Developer/dwlb"
fi
(
  cd "$HOME/Developer/dwlb"
  git checkout -f -- dwlb.c
  [ -f "$SCRIPT_DIR/dwlb/dwlb.patch" ] && git apply "$SCRIPT_DIR/dwlb/dwlb.patch"
  [ -f "$SCRIPT_DIR/dwlb/config.h" ] && cp "$SCRIPT_DIR/dwlb/config.h" config.h
  rm -f dwlb dwlb.o
  make -j"$(nproc)"
  install -Dm755 dwlb "$HOME/.local/bin/dwlb"
)

if [ ! -d "$HOME/Developer/fnott" ]; then
  git clone --branch 1.8.0 --depth 1 https://codeberg.org/dnkl/fnott.git "$HOME/Developer/fnott"
fi
(
  cd "$HOME/Developer/fnott"
  rm -rf build
  meson setup build --prefix="$HOME/.local" -Ddocs=disabled
  ninja -C build
  install -Dm755 build/fnott "$HOME/.local/bin/fnott"
  install -Dm755 build/fnottctl "$HOME/.local/bin/fnottctl"
)

if [ ! -d "$HOME/Developer/waylock" ]; then
  git clone https://codeberg.org/ifreund/waylock.git "$HOME/Developer/waylock"
fi
(
  cd "$HOME/Developer/waylock"
  git checkout -f v1.6.0
  git clean -fd src
  [ -f "$SCRIPT_DIR/waylock/waylock.patch" ] && git apply "$SCRIPT_DIR/waylock/waylock.patch"
  zig build -Doptimize=ReleaseSafe -Dllvm=true --prefix "$HOME/.local" install
  sudo install -Dm644 pam.d/waylock /etc/pam.d/waylock
)

if [ -d "$SCRIPT_DIR/dwl-bg" ]; then
  make -C "$SCRIPT_DIR/dwl-bg" \
    WAYLOCK_SRC="$HOME/Developer/waylock/src" \
    LAYER_SHELL_XML="$HOME/Developer/dwl/protocols/wlr-layer-shell-unstable-v1.xml" \
    clean install
fi

mkdir -p "$HOME/.local/src"
if [ ! -d "$HOME/.local/src/wl-kbptr" ]; then
  git clone --branch recursive-grid-scroll https://github.com/animeshdhakal/wl-kbptr.git "$HOME/.local/src/wl-kbptr"
fi
if [ ! -d "$HOME/.local/src/wl-kbptr/build" ]; then
  meson setup "$HOME/.local/src/wl-kbptr/build" "$HOME/.local/src/wl-kbptr" -Dopencv=disabled -Dbuildtype=release --prefix="$HOME/.local"
fi
ninja -C "$HOME/.local/src/wl-kbptr/build"
meson install -C "$HOME/.local/src/wl-kbptr/build"

# Yazi as system file picker via xdg-desktop-portal-termfilechooser
if [ ! -d "$HOME/.local/src/xdg-desktop-portal-termfilechooser" ]; then
  git clone --depth=1 https://github.com/hunkyburrito/xdg-desktop-portal-termfilechooser.git "$HOME/.local/src/xdg-desktop-portal-termfilechooser"
fi
if [ ! -d "$HOME/.local/src/xdg-desktop-portal-termfilechooser/build" ]; then
  meson setup "$HOME/.local/src/xdg-desktop-portal-termfilechooser/build" "$HOME/.local/src/xdg-desktop-portal-termfilechooser" --prefix="$HOME/.local" --buildtype=release -Dman-pages=disabled
fi
ninja -C "$HOME/.local/src/xdg-desktop-portal-termfilechooser/build"
meson install -C "$HOME/.local/src/xdg-desktop-portal-termfilechooser/build"
mkdir -p "$HOME/.config/systemd/user"
ln -sfn "$HOME/.local/lib/systemd/user/xdg-desktop-portal-termfilechooser.service" "$HOME/.config/systemd/user/xdg-desktop-portal-termfilechooser.service"

curl -fsSL "https://github.com/gelenmedya/rustyfiles/releases/latest/download/rustyfiles-linux-$(uname -m).rpm" -o /tmp/rustyfiles.rpm
sudo dnf install -y /tmp/rustyfiles.rpm
rm -f /tmp/rustyfiles.rpm

cryptomator_cli_tag="$(curl -fsSL https://api.github.com/repos/cryptomator/cli/releases/latest | python3 -c 'import sys,json; print(json.load(sys.stdin)["tag_name"])')"
curl -fsSL "https://github.com/cryptomator/cli/releases/download/${cryptomator_cli_tag}/cryptomator-cli-${cryptomator_cli_tag}-linux-aarch64.zip" -o /tmp/cryptomator-cli.zip
rm -rf "$HOME/.local/share/cryptomator-cli"
unzip -oq /tmp/cryptomator-cli.zip -d "$HOME/.local/share"
chmod +x "$HOME/.local/share/cryptomator-cli/bin/cryptomator-cli"
ln -sf "$HOME/.local/share/cryptomator-cli/bin/cryptomator-cli" "$HOME/.local/bin/cryptomator-cli"
rm -f /tmp/cryptomator-cli.zip

flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user -y flathub org.libreoffice.LibreOffice
flatpak install --user -y flathub md.obsidian.Obsidian
flatpak install --user -y flathub io.mpv.Mpv
flatpak install --user -y flathub org.localsend.localsend_app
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

link_dot() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  ln -sfn "$src" "$dst"
}

link_dot "$SCRIPT_DIR/.zshrc" "$HOME/.zshrc"
link_dot "$SCRIPT_DIR/.tmux.conf" "$HOME/.tmux.conf"

shopt -s nullglob
for f in "$SCRIPT_DIR/.bin/"*; do
  chmod +x "$f"
  link_dot "$f" "$HOME/.bin/$(basename "$f")"
done
for f in "$SCRIPT_DIR/.local/bin/"*; do
  chmod +x "$f"
  link_dot "$f" "$HOME/.local/bin/$(basename "$f")"
done
shopt -u nullglob

while IFS= read -r -d '' f; do
  rel="${f#"$SCRIPT_DIR/.config/"}"
  link_dot "$f" "$HOME/.config/$rel"
done < <(find "$SCRIPT_DIR/.config" -type f -not -path "$SCRIPT_DIR/.config/keyd/*" -print0)

command -v bat >/dev/null 2>&1 && bat cache --build >/dev/null || true

cp -a "$SCRIPT_DIR/Pictures/Wallpapers/background.jpg" "$HOME/Pictures/Wallpapers/"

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

if [ -f "$SCRIPT_DIR/.config/keyd/default.conf" ]; then
  sudo mkdir -p /etc/keyd
  sudo install -m 0644 "$SCRIPT_DIR/.config/keyd/default.conf" /etc/keyd/default.conf
  if [ -f "$SCRIPT_DIR/.config/keyd/limit-stack.conf" ]; then
    sudo mkdir -p /etc/systemd/system/keyd.service.d
    sudo install -m 0644 "$SCRIPT_DIR/.config/keyd/limit-stack.conf" /etc/systemd/system/keyd.service.d/limit-stack.conf
    sudo systemctl daemon-reload
  fi
  sudo systemctl enable --now keyd
fi

if [ -d "$SCRIPT_DIR/greetd" ]; then
  sudo install -m 0644 \
    "$SCRIPT_DIR/greetd/config.toml" \
    "$SCRIPT_DIR/greetd/environments" \
    /etc/greetd/
  sudo install -m 0644 "$SCRIPT_DIR/greetd/pam-greetd" /etc/pam.d/greetd
  if [ -f "$SCRIPT_DIR/greetd/dwl.desktop" ]; then
    sudo mkdir -p /etc/greetd/wayland-sessions
    sudo install -m 0644 "$SCRIPT_DIR/greetd/dwl.desktop" /etc/greetd/wayland-sessions/dwl.desktop
  fi
  guser=$(id -u greetd >/dev/null 2>&1 && echo greetd || echo greeter)
  sudo sed -i "s/^user = .*/user = \"$guser\"/" /etc/greetd/config.toml
  if [ -d /var/lib/greetd ] && [ ! -f /var/lib/greetd/tuigreet-lastuser ]; then
    printf '%s' "$USER" | sudo tee /var/lib/greetd/tuigreet-lastuser >/dev/null
    sudo chown "$guser:$guser" /var/lib/greetd/tuigreet-lastuser
    sudo restorecon /var/lib/greetd/tuigreet-lastuser || true
  fi
  sudo systemctl disable gdm || true
  sudo systemctl enable greetd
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
