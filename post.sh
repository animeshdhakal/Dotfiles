#!/usr/bin/env bash
set -euo pipefail

sudo dnf remove \
  baobab decibels firefox gnome-boxes gnome-calculator gnome-calendar \
  gnome-characters gnome-clocks gnome-connections gnome-contacts \
  gnome-font-viewer gnome-logs gnome-maps gnome-software \
  gnome-system-monitor gnome-text-editor gnome-user-docs gnome-weather \
  loupe mediawriter nautilus sushi orca papers papers-nautilus ptyxis \
  rygel showtime simple-scan snapshot yelp gnome-classic-session \
  libreoffice-calc libreoffice-emailmerge libreoffice-graphicfilter \
  libreoffice-impress libreoffice-writer unoconv
