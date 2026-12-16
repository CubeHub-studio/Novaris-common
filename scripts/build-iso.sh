#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
WORK_DIR="${NOVARIS_WORK_DIR:-$ROOT_DIR/.build}"
OUT_DIR="${NOVARIS_OUT_DIR:-$ROOT_DIR/out}"
KERNEL_VERSION="${NOVARIS_KERNEL_VERSION:-6.12.50}"
JOBS="${NOVARIS_JOBS:-$(nproc)}"
ROOTFS="$WORK_DIR/rootfs"
ISO_ROOT="$WORK_DIR/iso"

log() { printf '\n[Novaris build] %s\n' "$*"; }
fail() { printf '[Novaris build] ERROR: %s\n' "$*" >&2; exit 1; }

[[ "$(uname -m)" == "x86_64" ]] || fail "The alpha ISO builder currently requires an x86_64 Linux host."
command -v apt-get >/dev/null || fail "This builder currently expects Ubuntu/Debian build tools."
[[ -f "$ROOT_DIR/scripts/init" ]] || fail "Missing scripts/init."
[[ -f "$ROOT_DIR/config/grub.cfg" ]] || fail "Missing config/grub.cfg."

mkdir -p "$WORK_DIR" "$OUT_DIR"
sudo apt-get update
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
  build-essential bc bison flex libssl-dev libelf-dev libncurses-dev dwarves \
  cpio xorriso grub-pc-bin grub-efi-amd64-bin mtools dosfstools busybox-static \
  wget ca-certificates xz-utils

BUSYBOX="$(command -v busybox)"
[[ -x "$BUSYBOX" ]] || fail "busybox-static was not installed."

log "Downloading Linux kernel $KERNEL_VERSION"
cd "$WORK_DIR"
if [[ ! -d "linux-$KERNEL_VERSION" ]]; then
  wget -q --show-progress "https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-$KERNEL_VERSION.tar.xz" -O "linux-$KERNEL_VERSION.tar.xz"
  tar -xf "linux-$KERNEL_VERSION.tar.xz"
fi

log "Configuring and compiling the Linux kernel"
cd "linux-$KERNEL_VERSION"
make -s defconfig
scripts/config --enable BLK_DEV_INITRD \
  --enable RD_GZIP --enable DEVTMPFS --enable DEVTMPFS_MOUNT \
  --enable TMPFS --enable PROC_FS --enable SYSFS --enable PRINTK \
  --enable TTY --enable VT --enable VT_CONSOLE \
  --enable SERIAL_8250 --enable SERIAL_8250_CONSOLE \
  --enable UNIX --enable INET --enable PACKET \
  --enable BINFMT_ELF --enable ELFCORE
make -s olddefconfig
make -j"$JOBS" bzImage

KERNEL_IMAGE="$WORK_DIR/linux-$KERNEL_VERSION/arch/x86/boot/bzImage"
[[ -s "$KERNEL_IMAGE" ]] || fail "Kernel compilation did not produce bzImage."

log "Assembling Novaris initramfs"
rm -rf "$ROOTFS" "$ISO_ROOT"
mkdir -p "$ROOTFS"/{bin,sbin,etc/novaris,proc,sys,dev,run,tmp,root,usr/bin,usr/sbin,var/log}
cp "$BUSYBOX" "$ROOTFS/bin/busybox"
chroot "$ROOTFS" /bin/busybox --install -s
cp "$ROOT_DIR/scripts/init" "$ROOTFS/init"
chmod 0755 "$ROOTFS/init"
cp "$ROOT_DIR/scripts/novaris-mode" "$ROOTFS/usr/bin/novaris-mode"
cp "$ROOT_DIR/scripts/novaris-register-autostart" "$ROOTFS/usr/bin/novaris-register-autostart"
chmod 0755 "$ROOTFS/usr/bin/novaris-mode" "$ROOTFS/usr/bin/novaris-register-autostart"
printf '%s\n' "1.0.0-alpha" > "$ROOTFS/etc/novaris/version"
printf '%s\n' "terminal" > "$ROOTFS/etc/novaris/default-mode"
mkdir -p "$ROOTFS/etc/novaris/autostart.d" "$ROOTFS/etc/novaris/essential.d"
printf '%s\n' '# Package startup scripts are installed here only after user approval.' > "$ROOTFS/etc/novaris/autostart.d/README"
printf '%s\n' '# Safe-mode essential service allowlist.' > "$ROOTFS/etc/novaris/essential.d/README"
ln -s busybox "$ROOTFS/bin/sh"

cd "$ROOTFS"
find . -print0 | cpio --null -o --format=newc 2>/dev/null | gzip -9 > "$WORK_DIR/novaris-initramfs.cpio.gz"

log "Creating BIOS + UEFI bootable ISO"
mkdir -p "$ISO_ROOT/boot/grub"
cp "$KERNEL_IMAGE" "$ISO_ROOT/boot/vmlinuz"
cp "$WORK_DIR/novaris-initramfs.cpio.gz" "$ISO_ROOT/boot/initramfs.cpio.gz"
cp "$ROOT_DIR/config/grub.cfg" "$ISO_ROOT/boot/grub/grub.cfg"
grub-mkrescue -o "$OUT_DIR/Novaris-1.0.0-alpha-x86_64.iso" "$ISO_ROOT" >/dev/null

log "ISO created: $OUT_DIR/Novaris-1.0.0-alpha-x86_64.iso"
