# Novaris Installer

This branch builds the Novaris 1.0.0-alpha installer ISO. The workflow checks out the operating-system sources from `main`, builds the Novaris kernel and persistent minimal root filesystem, and packages a Debian-based installer environment with partitioning, filesystem, and GRUB utilities.

## Installation

1. Build the `Build Novaris Installer ISO` GitHub Actions workflow.
2. Download the `novaris-installer-iso-<commit>` artifact.
3. Attach the ISO to a VM with a blank virtual disk of at least 4 GiB.
4. Boot the VM from the ISO.
5. Select **Start Novaris Installer**.
6. Review the detected target disk and the destructive warning.
7. Enter `y` to continue, or `n` to cancel and power off.

Exact confirmation prompt:

> WARNING! Any existing data on the system will be ERASED during the Novaris setup! y = continue, n = cancel and power off

The installer does not run partitioning, formatting, or GRUB installation before the user confirms with `y`.

## Partition layout

- **UEFI:** GPT, 512 MiB FAT32 EFI System Partition, and an ext4 Novaris root partition.
- **BIOS:** GPT, 2 MiB BIOS Boot Partition, and an ext4 Novaris root partition.

The installer installs the persistent root filesystem, kernel, initramfs, fstab, three Novaris GRUB menu entries, and GRUB for the firmware mode used to boot the installer.

## Safe shell

**Start Novaris Installer (safe shell)** opens the installer maintenance shell and does not start automatic installation.

## Current alpha limitations

Novaris 1.0.0-alpha is a minimal BusyBox-based terminal system. It does not yet include a graphical desktop, a package manager, or a general-purpose service manager. The installer ISO uses a Debian userspace for installation utilities; this is not the installed Novaris operating system.
