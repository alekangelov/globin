#!/bin/sh
# Starts Globin through X11, where the desktop draws the normal title bar.
exec env -u WAYLAND_DISPLAY "$(dirname "$(readlink -f "$0")")/globin" "$@"
