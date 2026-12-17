# Novaris

**Novaris 1.0.0-alpha** is an experimental Linux distribution project being developed as an independent system, not as a remaster of an existing distribution.

## Current alpha scope

The first milestone is a bootable x86_64 ISO with BIOS and UEFI boot support. It currently provides a minimal terminal environment and the foundations for Novaris boot-mode and package-startup policies.

- **Boot to Novaris:** starts in terminal mode by default; a package may request GUI mode when a graphical stack is available.
- **Force terminal mode:** overrides graphical-mode requests for that boot.
- **Safe mode:** terminal-only; package startup hooks are not run.
- **Package startup consent:** package installers must ask before registering an after-boot hook. Declining leaves the package installed without automatic startup.

## Important alpha limitations

- The current initramfs uses the distribution-provided static BusyBox binary as temporary bootstrap userspace. It is not yet a Novaris-authored userspace.
- GUI mode is an API/boot-policy placeholder in this alpha. No display server, desktop, or SDDM is included yet; a GUI request falls back to the terminal.
- The initial root filesystem is an initramfs and is not yet an installed, persistent operating system. Changes made during a live boot are temporary.
- The package startup helper is a prototype consent mechanism, not a secure package manager. A future package manager must validate package names, paths, ownership, signatures, and permissions.

## Build

The ISO is built by GitHub Actions using `scripts/build-iso.sh`. Run the **Build Novaris ISO** workflow manually or push to `main`. The artifact is named `novaris-iso-<commit>`.

The build currently targets x86_64 and downloads the pinned Linux kernel source release specified by `NOVARIS_KERNEL_VERSION` (default: 6.12.50).

## Repository layout

- `scripts/build-iso.sh` — kernel, initramfs, and ISO build.
- `scripts/init` — PID 1 for the alpha live system.
- `scripts/novaris-mode` — package-facing terminal/GUI mode API prototype.
- `scripts/novaris-register-autostart` — explicit startup-consent helper.
- `config/grub.cfg` — three-entry boot menu.
