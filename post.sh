#!/usr/bin/env bash
set -euo pipefail

sudo dnf remove --setopt=protected_packages= \
  baobab decibels firefox gnome-boxes gnome-calculator gnome-calendar \
  gnome-characters gnome-clocks gnome-connections gnome-contacts \
  gnome-font-viewer gnome-logs gnome-maps gnome-software \
  gnome-system-monitor gnome-text-editor gnome-user-docs gnome-weather \
  loupe mediawriter nautilus sushi orca papers papers-nautilus ptyxis \
  rygel showtime simple-scan snapshot yelp gnome-classic-session \
  libreoffice-calc libreoffice-emailmerge libreoffice-graphicfilter \
  libreoffice-impress libreoffice-writer unoconv \
  gnome-tour gnome-initial-setup gnome-remote-desktop gnome-user-share \
  gnome-browser-connector gnome-extensions-app gnome-disk-utility \
  gnome-shell-extension-background-logo gnome-color-manager \
  gnome-epub-thumbnailer gnome-backgrounds fedora-workstation-backgrounds \
  malcontent malcontent-control \
  qemu-guest-agent spice-vdagent spice-webdavd \
  ModemManager PackageKit-command-not-found \
  gdm gnome-shell gnome-session gnome-session-wayland-session \
  gnome-control-center gnome-settings-daemon gnome-bluetooth \
  gnome-online-accounts xdg-desktop-portal-gnome \
  evolution-data-server evolution-ews-core \
  aurora-gnome-topbar
