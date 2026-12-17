# Novaris

**Novaris 1.0.0-alpha** is an experimental x86_64 Linux distribution. Its initial userspace is built from a minimal Debian Bookworm package base with Novaris-specific boot policy, setup, account conventions, and system tooling.

## Boot and installation

The unified GitHub Actions workflow builds both a preinstalled Novaris ISO and a separate installer ISO. The installer deploys the persistent root filesystem, kernel, and initramfs, then configures GRUB for BIOS or UEFI.

The installer automatically partitions the selected disk only after the user confirms the destructive warning. **All data on the selected disk is erased.**

## First boot

The first installed boot runs the Novaris first-time setup:

1. Select United States (US/USA), Canada, or United Kingdom (UK) using the arrow keys.
2. Create the mandatory first Administrator account.
3. Set and confirm its password using hidden input.
4. Save the selected locale and region, account database, password hashes, and setup-completion marker to the persistent root filesystem.

The three regional locale choices are `en_US.UTF-8`, `en_CA.UTF-8`, and `en_GB.UTF-8`. Setup runs only once unless its completion marker is deliberately removed.

## Accounts and terminal

- At least one Administrator account is required.
- Administrator accounts belong to the `sudo` group and can perform privileged operations.
- Standard User accounts do not belong to the `sudo` group. They can use `su -` and authenticate with the root password, which is initialized to the first Administrator's password.
- The terminal prompt follows `{account-name}@{account-type}-$`, with `Admin` or `User` as the account type.
- Passwords are stored as system password hashes, not plaintext.

## Boot modes

GRUB provides three installed-system entries:

- **Boot to Novaris:** terminal by default; packages may request graphical mode when a graphical stack is available.
- **Boot to Novaris (force terminal mode, ignore graphical mode requests):** forces terminal mode.
- **Boot to Novaris (Safe mode):** terminal-only and skips package startup hooks.

GUI mode remains a boot-policy/API placeholder in this alpha. No display server, desktop, or SDDM is included yet.

## Package startup

Package installers must use `novaris-register-autostart` to request explicit permission before registering an after-boot hook. Safe mode does not run those hooks. The helper is a prototype consent mechanism, not yet a complete secure package manager.

## Build artifacts

Run **Build Novaris Images and Update Packages** from GitHub Actions, or push to `main`. One workflow produces four separately downloadable artifacts:

- `novaris-preinstalled-iso-<commit>` — preinstalled Novaris ISO.
- `novaris-installer-iso-<commit>` — automatic installer ISO.
- `novaris-updater-archive-<commit>` — `novaris-update.tar.gz`.
- `novaris-updater-checksum-<commit>` — `novaris-update.tar.gz.sha256`.

The kernel source release is pinned by `NOVARIS_KERNEL_VERSION` (default: 6.12.50). The initial target is x86_64 with BIOS and UEFI boot support.

## Repository layout

- `scripts/build-iso.sh` — kernel, persistent root filesystem, initramfs, preinstalled ISO, and updater package build.
- `scripts/init` — PID 1; mounts the installed root filesystem and starts the first-boot flow.
- `scripts/novaris-firstboot` — regional selection and initial Administrator account creation.
- `scripts/novaris-mode` — package-facing terminal/GUI mode API prototype.
- `scripts/novaris-register-autostart` — explicit startup-consent helper.
- `scripts/novarissys` — system update command.
- `config/grub.cfg` — three-entry boot menu.
- `installer/` — installer implementation and migrated files from the former `install` branch.

The preinstalled ISO is assembled from a dedicated staging directory. The repository's `installer/` source directory is not copied into that ISO.

## Administrative commands and updates

The userspace includes `sudo`. The `sudo` group is authorized in `/etc/sudoers.d/novaris`; Novaris configures sudo to request the root password, which is initially set to the first Administrator account's password.

Run the system updater with:

```sh
sudo novarissys update
```

The updater checks the newest published GitHub release in this repository. If no release exists, or the installed version is already current, it prints `Your system is up to date!`. If a newer version exists, it downloads and verifies the release package before showing the confirmation prompt with an estimated remaining-storage figure. Choosing `y` applies the update and restarts; choosing `n` cancels without changing installed system files.

### Publishing a Novaris update

The build workflow produces the updater archive and checksum as separate artifacts. To publish an update, create a GitHub Release with a version tag newer than the installed version and attach both files with the exact names `novaris-update.tar.gz` and `novaris-update.tar.gz.sha256`. The updater checks the newest published release and requires both assets. Publishing releases remains a manual maintainer step.

## Termux edition

A separate ARM64 edition for Android is maintained on the [termux-edition branch](https://github.com/CubeHub-studio/Novaris-common/tree/termux-edition). It runs as a Termux userspace on Android's existing kernel and supports command-line mode by default, with optional Termux:X11 integration. See [termux/README.md](https://github.com/CubeHub-studio/Novaris-common/blob/termux-edition/termux/README.md) for installation and package integration.
