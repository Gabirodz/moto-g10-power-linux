#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
cd build
ports=d8319f8a6dc314553b598b83c98bd45454414d61
kernel=232c314e8909dd77395b2c553e7dda2232e4a4cc
if [ ! -d pmaports/.git ]; then
    git init -q pmaports
    git -C pmaports remote add origin https://github.com/michaelmcallister/pmaports.git
fi
if ! git -C pmaports cat-file -e "$ports^{commit}" 2>/dev/null; then
    git -C pmaports fetch --depth=1 origin "$ports"
fi
git -C pmaports checkout --detach "$ports"
archive="linux-motorola-capri-$kernel.tar.gz"
fetch() {
    if [ ! -f "$2" ]; then
        curl -fL --retry 2 "$1" -o "$2.part"
        mv "$2.part" "$2"
    fi
}
fetch "https://github.com/michaelmcallister/linux-motorola-capri/archive/$kernel.tar.gz" "$archive"
grep "  $archive$" pmaports/device/testing/linux-motorola-capri/APKBUILD | sha512sum -c -
if [ ! -d linux ]; then
    tmp=$(mktemp -d ./kernel.XXXXXX)
    tar xzf "$archive" --strip-components=1 -C "$tmp"
    mv "$tmp" linux
fi
fetch https://deb.debian.org/debian/pool/main/b/busybox/busybox-static_1.37.0-6+b9_arm64.deb bb.deb
echo 'c833be48abfa16bc19c4966ec93e289ff1ce5d2f1476cad3a57bd105378cd15c  bb.deb' | sha256sum -c -
dpkg-deb -x bb.deb arm
