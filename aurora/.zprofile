# Auto-start Sway on tty1 login
if [ -z "$WAYLAND_DISPLAY" ] && [ "${XDG_VTNR:-0}" -eq 1 ]; then
	exec kmscon-launch-gui sway
fi
