#!/data/data/com.termux/files/usr/bin/sh
set -eu
if [ -z "\${PREFIX:-}" ] || [ -z "\${TERMUX_VERSION:-}" ]; then
    echo "Novaris Termux edition must be installed from inside Termux." >&2
    exit 1
fi
case "$(uname -m)" in aarch64|arm64) ;; *) echo "Novaris currently supports ARM64 only." >&2; exit 1 ;; esac
for command in curl tar sha256sum; do
    command -v "$command" >/dev/null 2>&1 || {
        echo "Missing $command. Install required tools with: pkg install curl coreutils tar proot" >&2
        exit 1
    }
done
command -v proot >/dev/null 2>&1 || {
    echo "PRoot is required. Install it with: pkg install proot" >&2
    exit 1
}
SOURCE_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
INSTALL_DIR="$PREFIX/opt/novaris-termux"
ROOTFS_DIR="$PREFIX/var/lib/novaris/rootfs"
TMP_DIR="$PREFIX/tmp/novaris-install-$$"
ASSET_BASE="https://github.com/CubeHub-studio/Novaris-common/releases/download/termux-core-latest"
mkdir -p "$INSTALL_DIR/bin" "$INSTALL_DIR/lib" "$TMP_DIR"
cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT INT TERM
for file in termux/bin/novaris bin/novaris-mode bin/novaris-run-gui bin/novaris-uninstall bin/novaris-update lib/common.sh; do
    [ -f "$SOURCE_DIR/$file" ] || { echo "Installer is missing: $file" >&2; exit 1; }
done
echo "Downloading the independently built Novaris ARM64 root filesystem..."
curl -fL "$ASSET_BASE/novaris-rootfs-aarch64.tar.gz" -o "$TMP_DIR/novaris-rootfs-aarch64.tar.gz"
curl -fL "$ASSET_BASE/novaris-rootfs-aarch64.tar.gz.sha256" -o "$TMP_DIR/novaris-rootfs-aarch64.tar.gz.sha256"
(cd "$TMP_DIR" && sha256sum -c novaris-rootfs-aarch64.tar.gz.sha256)
mkdir "$TMP_DIR/rootfs"
tar -xzf "$TMP_DIR/novaris-rootfs-aarch64.tar.gz" -C "$TMP_DIR/rootfs"
[ -x "$TMP_DIR/rootfs/bin/busybox" ] && [ -x "$TMP_DIR/rootfs/init" ] || {
    echo "Downloaded root filesystem failed validation." >&2
    exit 1
}
cp "$SOURCE_DIR/termux/bin/novaris" "$INSTALL_DIR/bin/novaris"
cp "$SOURCE_DIR/bin/novaris-mode" "$INSTALL_DIR/bin/novaris-mode"
cp "$SOURCE_DIR/bin/novaris-run-gui" "$INSTALL_DIR/bin/novaris-run-gui"
cp "$SOURCE_DIR/bin/novaris-uninstall" "$INSTALL_DIR/bin/novaris-uninstall"
cp "$SOURCE_DIR/bin/novaris-update" "$INSTALL_DIR/bin/novaris-update"
cp "$SOURCE_DIR/lib/common.sh" "$INSTALL_DIR/lib/common.sh"
chmod 0755 "$INSTALL_DIR/bin/"*
chmod 0644 "$INSTALL_DIR/lib/"*
mkdir -p "$PREFIX/var/lib/novaris"
ROOTFS_BACKUP="$ROOTFS_DIR.previous"
rm -rf "$ROOTFS_DIR.new" "$ROOTFS_BACKUP"
mv "$TMP_DIR/rootfs" "$ROOTFS_DIR.new"
if [ -d "$ROOTFS_DIR" ]; then
    mv "$ROOTFS_DIR" "$ROOTFS_BACKUP"
fi
if ! mv "$ROOTFS_DIR.new" "$ROOTFS_DIR"; then
    if [ -d "$ROOTFS_BACKUP" ]; then
        mv "$ROOTFS_BACKUP" "$ROOTFS_DIR"
    fi
    echo "Could not activate the new Novaris root filesystem; previous rootfs restored." >&2
    exit 1
fi
rm -rf "$ROOTFS_BACKUP"
for command in novaris novaris-mode novaris-run-gui novaris-uninstall novaris-update; do
    cp "$INSTALL_DIR/bin/$command" "$PREFIX/bin/$command"
    chmod 0755 "$PREFIX/bin/$command"
done
mkdir -p "$HOME/.novaris"
printf '%s\n' "$SOURCE_DIR" > "$HOME/.novaris/repository"
printf '%s\n' "0.1.0" > "$HOME/.novaris/version"
printf '%s\n' "terminal" > "$HOME/.novaris/default-mode"
echo
echo "Novaris for Termux installed."
echo "Runtime: Novaris-built ARM64 BusyBox userspace (musl, static)."
echo "Host isolation: PRoot. Debian and proot-distro are not used."
echo "Start Novaris with: novaris"
