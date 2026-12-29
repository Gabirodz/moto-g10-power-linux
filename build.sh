#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
cd build
d=$PWD/pmaports/device/testing/linux-motorola-capri
cd linux
if ! test -e .prepared; then
for p in "$d"/*.patch; do patch -p1 < "$p"; done
touch .prepared
fi
mkdir -p out
cp "$d"/config* out/.config
scripts/config --file out/.config -e DEBUG_INFO_NONE -d DEBUG_INFO_DWARF5 -d DEBUG_INFO_BTF -d DEBUG_INFO -d SYSTEM_TRUSTED_KEYRING
kmake(){ make -j"${JOBS:-3}" O=out ARCH=arm64 LLVM=1 "$@"; }
kmake olddefconfig
kmake qcom/sm4250-motorola-capri.dtb
python3 scripts/capri/embed-dtb.py out/arch/arm64/boot/dts/qcom/sm4250-motorola-capri.dtb out/include/generated/capri-dtb.h
kmake Image
python3 scripts/capri/wrap-image.py out/arch/arm64/boot/Image out/Image.capri
