#!/data/data/com.termux/files/usr/bin/sh
set -eu
if [ -z "${PREFIX:-}" ] || [ -z "${TERMUX_VERSION:-}" ]; then
    echo "Novaris Termux edition must be installed from inside Termux." >&2
    exit 1
fi
ARCH="$(uname -m)"
case "$ARCH" in aarch64|arm64) ;; *) echo "ARM64 only (detected: $ARCH)." >&2; exit 1 ;; esac
SOURCE_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
INSTALL_DIR="$PREFIX/opt/novaris-termux"
for file in bin/novaris bin/novaris-mode bin/novaris-run-gui bin/novaris-uninstall lib/common.sh; do
    [ -f "$SOURCE_DIR/$file" ] || { echo "Installer is missing: $file" >&2; exit 1; }
done
mkdir -p "$INSTALL_DIR/bin" "$INSTALL_DIR/lib"
cp "$SOURCE_DIR/bin/novaris" "$INSTALL_DIR/bin/novaris"
cp "$SOURCE_DIR/bin/novaris-mode" "$INSTALL_DIR/bin/novaris-mode"
cp "$SOURCE_DIR/bin/novaris-run-gui" "$INSTALL_DIR/bin/novaris-run-gui"
cp "$SOURCE_DIR/bin/novaris-uninstall" "$INSTALL_DIR/bin/novaris-uninstall"
cp "$SOURCE_DIR/lib/common.sh" "$INSTALL_DIR/lib/common.sh"
chmod 0755 "$INSTALL_DIR/bin/"*
chmod 0644 "$INSTALL_DIR/lib/common.sh"
for command in novaris novaris-mode novaris-run-gui novaris-uninstall; do
    cp "$INSTALL_DIR/bin/$command" "$PREFIX/bin/$command"
    chmod 0755 "$PREFIX/bin/$command"
done
mkdir -p "$HOME/.novaris"
printf '%s\n' "1.0.0-termux" > "$HOME/.novaris/version"
printf '%s\n' "terminal" > "$HOME/.novaris/default-mode"
echo "Novaris for Termux 1.0.0 installed."
echo "Start it with: novaris"
