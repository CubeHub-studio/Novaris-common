#!/data/data/com.termux/files/usr/bin/sh
NOVARIS_INSTALL_DIR="${PREFIX:-/data/data/com.termux/files/usr}/opt/novaris-termux"
NOVARIS_STATE_DIR="${HOME:-.}/.novaris"
novaris_is_termux() {
    [ -n "${TERMUX_VERSION:-}" ] && [ -n "${PREFIX:-}" ] && [ -d "$PREFIX" ]
}
novaris_x11_apk_installed() {
    if [ -x /system/bin/pm ]; then
        /system/bin/pm path com.termux.x11 >/dev/null 2>&1
    elif command -v pm >/dev/null 2>&1; then
        pm path com.termux.x11 >/dev/null 2>&1
    elif [ -x /system/bin/cmd ]; then
        /system/bin/cmd package path com.termux.x11 >/dev/null 2>&1
    else
        return 1
    fi
}
novaris_x11_available() {
    command -v termux-x11 >/dev/null 2>&1 && novaris_x11_apk_installed
}
novaris_x11_socket_ready() {
    TMP_BASE="${TMPDIR:-$PREFIX/tmp}"
    [ -S "$TMP_BASE/.X11-unix/X1" ] || [ -S "$PREFIX/tmp/.X11-unix/X1" ]
}
novaris_start_x11() {
    if ! novaris_x11_available; then
        echo "Novaris: graphical mode is unavailable; Termux:X11 is not fully installed."
        echo "Install the Termux:X11 app and its termux-x11 command package to enable graphical mode."
        echo "Novaris will remain in command-line mode."
        return 1
    fi
    mkdir -p "$NOVARIS_STATE_DIR"
    if ! novaris_x11_socket_ready; then
        termux-x11 :1 >/dev/null 2>&1 &
        printf '%s\n' "$!" > "$NOVARIS_STATE_DIR/termux-x11.pid"
    fi
    if command -v am >/dev/null 2>&1; then
        am start -n com.termux.x11/.MainActivity >/dev/null 2>&1 || true
    elif [ -x /system/bin/am ]; then
        /system/bin/am start -n com.termux.x11/.MainActivity >/dev/null 2>&1 || true
    fi
    attempt=0
    while [ "$attempt" -lt 15 ]; do
        if novaris_x11_socket_ready; then
            printf '%s\n' "gui" > "$NOVARIS_STATE_DIR/active-mode"
            printf '%s\n' "Graphical mode has been started in Termux:X11."
            return 0
        fi
        sleep 1
        attempt=$((attempt + 1))
    done
    echo "Novaris: Termux:X11 was detected, but its display server did not become ready."
    echo "Novaris will remain in command-line mode."
    return 1
}
