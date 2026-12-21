<img width="1536" height="1024" alt="image" src="https://github.com/user-attachments/assets/c72c9b18-2c35-4fff-b8f2-3d3fc865097e" />

# Novaris for Termux

Novaris for Termux is an ARM64 Linux userspace distribution that runs inside Android through Termux. It has its own root filesystem, statically linked BusyBox build, startup script, release metadata, and configuration. It does not use Debian, Ubuntu, Alpine, proot-distro, or another distribution as its runtime base.

Android still supplies the device kernel and hardware drivers. PRoot is used only to provide a filesystem boundary and a root-like userspace view; it is not a Linux virtual machine and does not replace Android.

## Install

In Termux:

    pkg update
    pkg install git curl proot tar coreutils
    git clone --branch termux-edition --single-branch https://github.com/CubeHub-studio/Novaris-common.git
    cd Novaris-common
    sh install.sh
    novaris

The installer downloads the ARM64 Novaris root filesystem built by this repository's GitHub Actions workflow. If the rolling rootfs release has not been published yet, wait for the workflow to finish and retry. No paid service, subscription, or root access is required.

## Current architecture

- CPU architecture: ARM64 (aarch64).
- Host: Android and Termux.
- Kernel: Android-provided Linux kernel.
- Isolation: PRoot from Termux.
- Runtime: Novaris-built BusyBox, statically linked against musl.
- Filesystem: Novaris-owned root filesystem under the Termux prefix at var/lib/novaris/rootfs.
- Startup: Novaris /init script.
- Package manager: not implemented yet.

The root filesystem is built from BusyBox source inside an ARM64 Alpine build container. Alpine is a build environment only: its packages and root filesystem are not copied into Novaris. The delivered Novaris runtime contains the BusyBox binary and Novaris-owned files.

## Commands

- novaris — start the independent Novaris userspace.
- novaris-mode status|terminal|gui — inspect or select the Termux display mode.
- novaris-run-gui -- command ... — request Termux:X11 and launch a Termux-side graphical application.
- novaris-update — update the source checkout and reinstall the latest rootfs.
- novaris-uninstall — remove Novaris files and rootfs after confirmation. It separately asks before removing any legacy Debian environment.

Inside Novaris, the initial shell is a development root shell. Account separation, privilege management, and the Novaris package manager are future milestones. Do not treat this early image as a hardened multi-user environment.

## Roadmap

1. Independent ARM64 root filesystem and startup.
2. Novaris account management and privilege model.
3. Novaris service management.
4. Native Novaris package format, package manager, repository metadata, and signing.
5. Termux:X11 application integration.
6. Optional additional architectures and platform editions.

## Limitations

Novaris for Termux cannot boot its own kernel or replace Android's bootloader without changing the device's system software and requiring device-specific support. This edition is an independent userspace running on the Android kernel. It does not require root.
