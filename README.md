# Native Linux on the Moto G10 Power

Experimental ARM64 RAM boot for Motorola XT2127-4 (capri), Snapdragon 460, DJN NT36525B panel. The goal is a standalone Linux system using internal storage. No microSD card is required for this test.

**Status** — The first boot on XT2127-4 is unverified. This repository contains build scripts and a diagnostic initramfs, with no installer or flash commands.

## Build on Debian 13

Install the host tools with apt.

```sh
sudo apt install git curl build-essential bc bison flex clang llvm lld libssl-dev libelf-dev zlib1g-dev libzstd-dev python3 cpio gzip mkbootimg patch file
./prepare.sh
./build.sh
./pack.sh
```

The scripts use three parallel jobs by default. Set JOBS to override. Use a fresh build directory on a case-sensitive filesystem with no spaces in the path. The preparation step downloads and verifies a pinned kernel archive and Debian ARM64 BusyBox. If Debian rotates the package, retrieve the same file from Debian Snapshot and place it at build/bb.deb before retrying.

The kernel script applies the device patches, embeds the board description and wraps the kernel for Motorola bootloader alignment. Packaging creates build/capri-test.img and checks its Android v3 header and embedded files.

## Test plan

Keep stock Android, vendor_boot, DTBO and calibration partitions intact. Back up the handset before testing. Only consider a temporary fastboot boot on an unlocked XT2127-4. Never flash this diagnostic image. Check the boot partition size and firmware compatibility first.

The init script mounts virtual filesystems and attempts to report kernel, uptime, partitions and mounts over USB CDC ACM every five seconds. Look for a new /dev/ttyACM* on the host. There is no interactive shell. The script requests a reboot after 120 seconds if init runs successfully. A failed boot may require a manual restart. Monitor temperature and charging throughout testing.

## Upstream work

Based on Michael McAllister’s [Capri Linux 7.2.9 kernel](https://github.com/michaelmcallister/linux-motorola-capri/tree/232c314e8909dd77395b2c553e7dda2232e4a4cc) and [postmarketOS device recipes](https://github.com/michaelmcallister/pmaports/tree/d8319f8a6dc314553b598b83c98bd45454414d61/device/testing/device-motorola-capri). The upstream test device is XT2127-2. Matching display hardware does not establish Power variant battery or charging compatibility.

Keep unlock keys, fastboot output, phone backups and proprietary firmware outside this repository.
