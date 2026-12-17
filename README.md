# Novaris for Termux

Novaris for Termux is the ARM64 mobile edition of Novaris. Today it uses a dedicated Debian ARM64 userspace managed by Termux's `proot-distro`, while Android's Linux kernel remains in control. It does not replace Android, boot a Novaris kernel, require root, or repartition the phone.

## Install

In Termux:

```sh
pkg update
pkg install git
git clone --branch termux-edition --single-branch https://github.com/CubeHub-studio/Novaris-common.git
cd Novaris-common
sh install.sh
novaris
```

No paid service, subscription, or root access is required. The initial userspace download requires internet access and storage.

## Update

Run:

```sh
novaris-update
```

Keep the original repository checkout on the device; the updater fast-forwards that checkout and reinstalls the launchers and support files.

## Shell and account behavior

- The login shell loads the Novaris profile automatically and displays `username@Admin-$` for members of the `sudo` group, or `username@User-$` otherwise.
- Existing installations are repaired at launch: the configured account is added to `sudo`, the sudoers policy is validated, and Bash startup files are configured.
- `sudo command` uses normal Debian sudo behavior and asks for the user's password.
- `sudo shutdown`, `sudo poweroff`, and `sudo halt` exit the Novaris shell and return to Termux. They do not power off Android.
- `sudo reboot` replaces the current Novaris shell with a fresh login shell. It does not reboot Android or its kernel.

## Display modes

Novaris starts in command-line mode:

```sh
novaris-mode status
novaris-mode terminal
novaris-mode gui
```

Graphical mode is available only when both the Termux:X11 Android app (`com.termux.x11`) and its `termux-x11` command are detected. Novaris does not silently install the Android app.

Launch a graphical application through:

```sh
novaris-run-gui -- application [arguments...]
```

This requests graphical mode, sets `DISPLAY=:1`, and starts/checks Termux:X11. Once the X11 socket is ready, it prints:

```text
Graphical mode has been started in Termux:X11.
```

GUI packages must install their own application dependencies. KDE Plasma is not bundled yet.

## Commands

- `novaris` — start the Novaris userspace.
- `novaris-mode status|terminal|gui` — inspect or select the display mode.
- `novaris-run-gui -- command ...` — launch a GUI application.
- `novaris-update` — update and reinstall the Termux edition.
- `novaris-uninstall` — remove Novaris launchers, installed files, the dedicated Debian userspace, and Novaris state after confirmation.

## Roadmap: becoming a more independent distribution

The Termux edition is currently a Novaris-configured Debian userspace, not yet a fully independent distribution. The next steps toward distribution independence are:

1. Define a Novaris filesystem layout, release metadata, versioning, and system configuration policy.
2. Create a Novaris package format, package manager, signing keys, and package repository.
3. Replace Debian-specific first-boot and system-management assumptions with Novaris-owned tools.
4. Build and test reproducible Novaris root filesystem images rather than depending on a stock Debian rootfs at install time.
5. Maintain a clear platform split: the Termux edition uses Android's kernel; a bootable PC/VM edition can ship its own kernel, initramfs, bootloader configuration, and installer.

A custom package manager and root filesystem can make the userspace increasingly independent while still reusing selected Debian packages during development. A truly independent bootable OS is a separate engineering target from the Android-hosted Termux edition.

## Current architecture and limitations

- CPU architecture: ARM64.
- Host: Android with Termux.
- Kernel: Android-provided Linux kernel.
- Userspace: dedicated Debian ARM64 root filesystem under `proot-distro`.
- No root access, kernel modules, conventional systemd boot, or independent kernel boot in this edition.
