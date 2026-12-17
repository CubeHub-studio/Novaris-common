#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
WORK_DIR="${NOVARIS_WORK_DIR:-$ROOT_DIR/.build}"
OUT_DIR="${NOVARIS_OUT_DIR:-$ROOT_DIR/out}"
[[ "$WORK_DIR" = /* ]] || WORK_DIR="$ROOT_DIR/$WORK_DIR"
[[ "$OUT_DIR" = /* ]] || OUT_DIR="$ROOT_DIR/$OUT_DIR"
KERNEL_VERSION="${NOVARIS_KERNEL_VERSION:-6.12.50}"
JOBS="${NOVARIS_JOBS:-$(nproc)}"
NOVARIS_VERSION="$(cat "$ROOT_DIR/VERSION")"
[[ -n "$NOVARIS_VERSION" ]] || fail "VERSION is empty."
ROOTFS="$WORK_DIR/rootfs"
BOOTSTRAP="$WORK_DIR/initramfs-root"
ISO_ROOT="$WORK_DIR/iso"
log() { printf '\n[Novaris build] %s\n' "$*"; }
fail() { echo "[Novaris build] ERROR: $*" >&2; exit 1; }
[[ "$(uname -m)" == x86_64 ]] || fail "Requires an x86_64 Linux build host."
command -v apt-get >/dev/null || fail "Requires Ubuntu/Debian build tools."
mkdir -p "$WORK_DIR" "$OUT_DIR"
bash -n "$ROOT_DIR/scripts/build-iso.sh"
bash -n "$ROOT_DIR/scripts/novaris-firstboot"
bash -n "$ROOT_DIR/scripts/novarissys"
sh -n "$ROOT_DIR/scripts/init"
sh -n "$ROOT_DIR/scripts/novaris-mode"
sh -n "$ROOT_DIR/scripts/novaris-register-autostart"
sudo apt-get update
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends build-essential bc bison flex libssl-dev libelf-dev libncurses-dev dwarves cpio xorriso grub-pc-bin grub-efi-amd64-bin mtools dosfstools debootstrap busybox-static wget ca-certificates xz-utils
log "Downloading Linux kernel $KERNEL_VERSION"
cd "$WORK_DIR"
if [[ ! -d "linux-$KERNEL_VERSION" ]]; then
  wget -q "https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-$KERNEL_VERSION.tar.xz" -O "linux-$KERNEL_VERSION.tar.xz"
  tar -xf "linux-$KERNEL_VERSION.tar.xz"
fi
cd "linux-$KERNEL_VERSION"
make -s defconfig
scripts/config --enable BLK_DEV_INITRD --enable RD_GZIP --enable DEVTMPFS --enable DEVTMPFS_MOUNT --enable TMPFS --enable PROC_FS --enable SYSFS --enable PRINTK --enable TTY --enable VT --enable VT_CONSOLE --enable SERIAL_8250 --enable SERIAL_8250_CONSOLE --enable UNIX --enable INET --enable PACKET --enable BINFMT_ELF --enable ELFCORE --enable EXT4_FS --enable EFI_PARTITION --enable MSDOS_PARTITION --enable FAT_FS --enable VFAT_FS --enable SCSI --enable BLK_DEV_SD --enable ATA --enable ATA_PIIX --enable SATA_AHCI --enable VIRTIO --enable VIRTIO_PCI --enable VIRTIO_BLK --enable BLK_DEV_SR --enable ISO9660_FS
make -s olddefconfig
make -j"$JOBS" bzImage
KERNEL_IMAGE="$WORK_DIR/linux-$KERNEL_VERSION/arch/x86/boot/bzImage"
[[ -s "$KERNEL_IMAGE" ]] || fail "Kernel build failed."

log "Building the persistent Novaris root filesystem"
sudo rm -rf "$ROOTFS" "$ISO_ROOT"
sudo mkdir -p "$ROOTFS" "$ISO_ROOT/boot/grub"
sudo debootstrap --variant=minbase --include=bash,coreutils,util-linux,passwd,login,sudo,locales,ca-certificates,procps,iproute2,ncurses-bin,less,nano,tar,gzip,findutils,grep,sed,gawk,wget,python3,busybox-static,isc-dhcp-client bookworm "$ROOTFS" http://deb.debian.org/debian
sudo chroot "$ROOTFS" /bin/bash -c 'getent group sudo >/dev/null || groupadd sudo; command -v useradd >/dev/null; command -v chpasswd >/dev/null; command -v switch_root >/dev/null; command -v agetty >/dev/null; command -v locale-gen >/dev/null; command -v sudo >/dev/null; command -v visudo >/dev/null; command -v dhclient >/dev/null; command -v ip >/dev/null; command -v python3 >/dev/null'
sudo mkdir -p "$ROOTFS"/{etc/novaris,etc/novaris/autostart.d,etc/novaris/essential.d,etc/profile.d,var/lib/novaris,boot,run,tmp}
printf '%s\\n' "$NOVARIS_VERSION" | sudo tee "$ROOTFS/etc/novaris/version" >/dev/null
sudo install -m 0755 "$ROOT_DIR/scripts/init" "$ROOTFS/init"
sudo install -m 0755 "$ROOT_DIR/scripts/novaris-firstboot" "$ROOTFS/usr/sbin/novaris-firstboot"
sudo install -m 0755 "$ROOT_DIR/scripts/novaris-mode" "$ROOTFS/usr/bin/novaris-mode"
sudo install -m 0755 "$ROOT_DIR/scripts/novaris-register-autostart" "$ROOTFS/usr/bin/novaris-register-autostart"
sudo install -m 0755 "$ROOT_DIR/scripts/novarissys" "$ROOTFS/usr/bin/novarissys"
sudo mkdir -p "$ROOTFS/etc/sudoers.d"
printf 'Defaults rootpw\n%%sudo ALL=(ALL:ALL) ALL\n' | sudo tee "$ROOTFS/etc/sudoers.d/novaris" >/dev/null
sudo chmod 0440 "$ROOTFS/etc/sudoers.d/novaris"
sudo tee "$ROOTFS/etc/profile.d/novaris-prompt.sh" >/dev/null <<'PROMPT'
#!/bin/sh
if [ "$(id -u)" -eq 0 ] || id -nG "$USER" 2>/dev/null | grep -qw sudo; then NOVARIS_ACCOUNT_TYPE=Admin; else NOVARIS_ACCOUNT_TYPE=User; fi
export NOVARIS_ACCOUNT_TYPE
PS1='\u@'"${NOVARIS_ACCOUNT_TYPE}"'-$ '
PROMPT
printf '%s\n' '# Package startup scripts require user approval.' | sudo tee "$ROOTFS/etc/novaris/autostart.d/README" >/dev/null
printf '%s\n' '# Safe-mode essential service allowlist.' | sudo tee "$ROOTFS/etc/novaris/essential.d/README" >/dev/null
printf '%s\n' "Novaris $NOVARIS_VERSION" | sudo tee "$ROOTFS/etc/issue" >/dev/null
sudo tee "$ROOTFS/etc/os-release" >/dev/null <<'OS'
NAME="Novaris"
PRETTY_NAME="Novaris $NOVARIS_VERSION"
ID=novaris
ID_LIKE=debian
VERSION_ID="$NOVARIS_VERSION"
VERSION="$NOVARIS_VERSION"
HOME_URL="https://github.com/CubeHub-studio/Novaris-common"
OS
sudo chmod 1777 "$ROOTFS/tmp"
sudo chroot "$ROOTFS" /bin/bash -c 'echo "en_US.UTF-8 UTF-8" > /etc/locale.gen; echo "en_CA.UTF-8 UTF-8" >> /etc/locale.gen; echo "en_GB.UTF-8 UTF-8" >> /etc/locale.gen; locale-gen'
sudo chroot "$ROOTFS" /bin/bash -c 'passwd -l root >/dev/null 2>&1 || true'
sudo tar -C "$ROOTFS" --numeric-owner -czf "$WORK_DIR/novaris-rootfs.tar.gz" .
BUSYBOX="$(command -v busybox)"
sudo rm -rf "$BOOTSTRAP"
sudo mkdir -p "$BOOTSTRAP"/{bin,dev,proc,sys,run,newroot}
sudo cp "$BUSYBOX" "$BOOTSTRAP/bin/busybox"
sudo chroot "$BOOTSTRAP" /bin/busybox --install -s /bin

# Debian's packaged BusyBox does not enable the blkid applet. Include the
# util-linux blkid binary and its shared libraries in the initramfs instead.
BLKID_BIN="$(sudo chroot "$ROOTFS" /bin/sh -c 'command -v blkid')"
[[ -n "$BLKID_BIN" ]] || fail "The persistent root filesystem is missing util-linux blkid."
sudo cp -L "$ROOTFS$BLKID_BIN" "$BOOTSTRAP/bin/blkid"
# Resolve dependencies inside the Debian rootfs, not against the Ubuntu runner.
LDD_OUTPUT="$(sudo chroot "$ROOTFS" ldd "$BLKID_BIN")" || fail "Could not resolve blkid shared-library dependencies."
while IFS= read -r library; do
  [[ "$library" == /* && -f "$ROOTFS$library" ]] || continue
  sudo mkdir -p "$BOOTSTRAP$(dirname "$library")"
  sudo cp -L "$ROOTFS$library" "$BOOTSTRAP$library"
done < <(printf '%s\n' "$LDD_OUTPUT" | awk '{ for (i = 1; i <= NF; i++) if ($i ~ /^\//) print $i }' | sort -u)

for applet in sh mount umount switch_root cat sleep mkdir clear; do
  [[ -x "$BOOTSTRAP/bin/$applet" ]] || fail "BusyBox initramfs is missing the required '$applet' applet."
done
[[ -x "$BOOTSTRAP/bin/blkid" ]] || fail "The initramfs is missing the util-linux 'blkid' binary."
sudo install -m 0755 "$ROOT_DIR/scripts/init" "$BOOTSTRAP/init"
sudo sh -c "cd '$BOOTSTRAP' && find . -print0 | cpio --null -o --format=newc 2>/dev/null | gzip -9 > '$WORK_DIR/novaris-initramfs.cpio.gz'"

log "Creating the Novaris release update package"
UPDATE_ROOT="$WORK_DIR/update-payload"
sudo rm -rf "$UPDATE_ROOT"
sudo mkdir -p "$UPDATE_ROOT/rootfs/etc/novaris" "$UPDATE_ROOT/boot/novaris"
for path in usr bin sbin lib lib64 opt; do
  if [[ -e "$ROOTFS/$path" || -L "$ROOTFS/$path" ]]; then
    sudo cp -a "$ROOTFS/$path" "$UPDATE_ROOT/rootfs/"
  fi
done
sudo install -m 0644 "$ROOTFS/etc/os-release" "$UPDATE_ROOT/rootfs/etc/os-release"
sudo install -m 0644 "$ROOTFS/etc/novaris/version" "$UPDATE_ROOT/rootfs/etc/novaris/version"
sudo install -m 0644 "$KERNEL_IMAGE" "$UPDATE_ROOT/boot/novaris/vmlinuz"
sudo install -m 0644 "$WORK_DIR/novaris-initramfs.cpio.gz" "$UPDATE_ROOT/boot/novaris/initramfs.cpio.gz"
sudo tar -C "$UPDATE_ROOT" -czf "$WORK_DIR/novaris-update.tar.gz" rootfs boot
(cd "$WORK_DIR" && sudo sha256sum novaris-update.tar.gz | sudo tee novaris-update.tar.gz.sha256 >/dev/null)
sudo install -m 0644 "$KERNEL_IMAGE" "$ISO_ROOT/boot/vmlinuz"
sudo install -m 0644 "$WORK_DIR/novaris-initramfs.cpio.gz" "$ISO_ROOT/boot/initramfs.cpio.gz"
sudo install -m 0644 "$ROOT_DIR/config/grub.cfg" "$ISO_ROOT/boot/grub/grub.cfg"
grub-mkrescue -o "$OUT_DIR/Novaris-${NOVARIS_VERSION}-x86_64.iso" "$ISO_ROOT" >/dev/null
log "Kernel: $KERNEL_IMAGE"
log "Persistent rootfs: $WORK_DIR/novaris-rootfs.tar.gz"
log "Boot initramfs: $WORK_DIR/novaris-initramfs.cpio.gz"
log "Update package: $WORK_DIR/novaris-update.tar.gz"
log "Update checksum: $WORK_DIR/novaris-update.tar.gz.sha256"
log "Live ISO: $OUT_DIR/Novaris-${NOVARIS_VERSION}-x86_64.iso"
