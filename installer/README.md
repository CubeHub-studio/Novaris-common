# Novaris installer

This directory contains the installer implementation and the files migrated from the former `install` branch.

## Unified build

The active GitHub Actions workflow is now `.github/workflows/build-iso.yml` on `main`. It builds four independently downloadable artifacts:

- `novaris-preinstalled-iso-<commit>` — preinstalled/live Novaris ISO.
- `novaris-installer-iso-<commit>` — automatic installation ISO.
- `novaris-updater-archive-<commit>` — `novaris-update.tar.gz`.
- `novaris-updater-checksum-<commit>` — `novaris-update.tar.gz.sha256`.

The installer source is kept here, while the workflow remains in GitHub's required `.github/workflows` directory. The preinstalled ISO is assembled from a dedicated staging directory and does not copy this source directory into its filesystem.

## Installer

- `scripts/novaris-install` performs disk selection, explicit destructive-operation confirmation, partitioning, root filesystem installation, and GRUB setup.
- `scripts/build-iso.sh`, `scripts/init`, `config/grub.cfg`, and the other migrated files preserve the former install-branch source snapshot. The unified workflow uses the current Novaris build scripts from the repository root and the installer script from this directory.
