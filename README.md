# Novaris for Termux

Novaris for Termux is a Termux-native ARM64 edition. It runs as an ordinary userspace inside Termux and uses Android's existing kernel. It does not boot a Novaris kernel, replace Android, require root, or repartition the phone.

## Requirements

- Android with a current Termux release.
- An ARM64 device (AArch64).
- Internet access for the initial Git clone.
- Git for updates.
- Optional: the Termux:X11 Android app and its Termux command package.

## Install

In Termux:

```sh
pkg update
pkg install git
git clone --branch termux-edition --single-branch https://github.com/CubeHub-studio/Novaris-common.git
cd Novaris-common
sh install.sh
```

Then run:

```sh
novaris
```

No paid service, subscription, or root access is required.

## Update

After installation, run:

```sh
novaris-update
```

The updater fast-forwards the local `termux-edition` checkout and reinstalls the updated launchers and support files. It requires the original repository checkout to remain on the device.

## Display modes

Novaris starts in command-line mode. Run:

```sh
novaris-mode status
novaris-mode terminal
novaris-mode gui
```

Graphical mode is available only when both the Termux:X11 Android package (com.termux.x11) and the termux-x11 command are detected. If either is missing, Novaris remains command-line-only and explains what is missing. Novaris does not silently install the X11 app.

Packages should launch graphical applications through:

```sh
novaris-run-gui -- application [arguments...]
```

This requests graphical mode, sets DISPLAY=:1 for the application, and starts the Termux:X11 server if needed. After the X11 socket is ready, it prints exactly:

```text
Graphical mode has been started in Termux:X11.
```

Packages are responsible for installing their own GUI dependencies. KDE Plasma or another desktop environment is not bundled in this initial edition.

## Commands

- `novaris` — start the Novaris Termux userspace.
- `novaris-mode status` — report graphical availability.
- `novaris-mode terminal` — select command-line mode.
- `novaris-mode gui` — start/check Termux:X11.
- `novaris-run-gui -- command ...` — run a GUI application with DISPLAY=:1.
- `novaris-update` — update the checkout and reinstall Novaris.
- `novaris-uninstall` — remove Novaris launchers, installed files, its dedicated Debian userspace, and Novaris state. It asks for confirmation first.

## Architecture

This is an ARM64 Termux userspace, not the existing x86_64 ISO adapted to run directly. It uses Termux-provided utilities and Android's kernel. Linux features requiring a conventional Linux boot environment, kernel modules, systemd, or root privileges are not provided by this edition.
