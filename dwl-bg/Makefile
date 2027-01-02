CC ?= cc
CFLAGS ?= -O2 -Wall -Wextra
PREFIX ?= $(HOME)/.local

WAYLAND_PROTOCOLS := /usr/share/wayland-protocols
LAYER_SHELL_XML ?= ../dwl/protocols/wlr-layer-shell-unstable-v1.xml
WAYLOCK_SRC ?= ../waylock/src
XDG_SHELL_XML := $(WAYLAND_PROTOCOLS)/stable/xdg-shell/xdg-shell.xml

PKG_CFLAGS := $(shell pkg-config --cflags wayland-client libjpeg libpng16)
PKG_LIBS := $(shell pkg-config --libs wayland-client libjpeg libpng16)

GEN := xdg-shell-client-protocol.h xdg-shell-protocol.c \
       wlr-layer-shell-unstable-v1-client-protocol.h wlr-layer-shell-unstable-v1-protocol.c

all: dwl-bg

xdg-shell-client-protocol.h: $(XDG_SHELL_XML)
	wayland-scanner client-header $< $@

xdg-shell-protocol.c: $(XDG_SHELL_XML)
	wayland-scanner private-code $< $@

wlr-layer-shell-unstable-v1-client-protocol.h: $(LAYER_SHELL_XML)
	wayland-scanner client-header $< $@

wlr-layer-shell-unstable-v1-protocol.c: $(LAYER_SHELL_XML)
	wayland-scanner private-code $< $@

dwl-bg: dwl-bg.c $(WAYLOCK_SRC)/image.c $(WAYLOCK_SRC)/image.h $(GEN)
	$(CC) $(CFLAGS) -I. -I$(WAYLOCK_SRC) $(PKG_CFLAGS) -o $@ \
		dwl-bg.c $(WAYLOCK_SRC)/image.c xdg-shell-protocol.c wlr-layer-shell-unstable-v1-protocol.c \
		$(PKG_LIBS)

install: dwl-bg
	install -Dm755 dwl-bg $(PREFIX)/bin/dwl-bg

clean:
	rm -f dwl-bg $(GEN)

.PHONY: all install clean
