# Novaris for Termux

Novaris for Termux runs the Novaris first-boot setup and terminal environment inside its own ARM64 Debian userspace managed by proot-distro. It uses Android's existing kernel: it does not boot a Novaris kernel, replace Android, require root, or repartition the phone.

## Requirements

- Android with a current Termux release.
- An ARM64 device (AArch64).
- Internet access for the initial Debian userspace installation.
- Optional: the Termux:X11 Android app and its Termux command package.

## Install

In Termux:

```sh
pkg update
pkg upgrade
pkg install git
git clone --branch termux-edition --single-branch https://github.com/CubeHub-studio/Novaris-common.git
cd Novaris-common/termux
sh install.sh
```

The installer installs the free `proot-distro` package. The first `novaris` launch creates a separate Debian-based ARM64 userspace named `novaris`; this can take a while and requires internet access. It will not reuse or modify a pre-existing Debian proot installation.

## Start and exit

```sh
novaris
```

On first launch, Novaris opens its first-boot language selector and account creator. Choose one of:

- United States (US/USA) — `en_US.UTF-8`
- Canada — `en_CA.UTF-8`
- United Kingdom (UK) — `en_GB.UTF-8`

Then create the Novaris administrator username and password. The account is created inside Novaris's proot Linux userspace, not as an Android device account.

After setup, Novaris opens its Bash prompt. Enter:

```sh
sudo shutdown
```

to exit the Novaris session and return to Termux. This does not power off Android.

## Display modes

Novaris starts in command-line mode. Run:

```sh
novaris-mode status
novaris-mode terminal
novaris-mode gui
```

Graphical mode is available only when both the Termux:X11 Android package (`com.termux.x11`) and the `termux-x11` command are detected. GUI applications installed inside the Debian userspace can be launched with:

```sh
novaris-run-gui -- application [arguments...]
```

## Architecture and limitations

This edition uses the Novaris first-boot selector/account-creation flow and Novaris-style account prompt in an ARM64 Debian userspace. It does not run the x86_64 Novaris kernel or its PID 1 init script: Android owns the kernel and boot process, and proot cannot replace them. Novaris accounts exist only inside this isolated userspace. No paid service or root access is required.
