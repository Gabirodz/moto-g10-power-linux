#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
install -d build/ram/{bin,dev,proc,sys,tmp,run,etc}
install -m755 init build/ram/init
cd build
install -m755 arm/usr/bin/busybox ram/bin/busybox
ln -sfn busybox ram/bin/sh
sh -n ram/init
(cd ram; find . -print0 | cpio --null -o -H newc --owner=0:0 | gzip -n > ../initrd.gz)
test -s linux/out/Image.capri
mkbootimg --header_version 3 --kernel linux/out/Image.capri --ramdisk initrd.gz --cmdline 'console=tty0 rdinit=/init rootwait' --output capri-test.img
python3 - <<'PY'
import struct,pathlib
b=pathlib.Path('capri-test.img').read_bytes()
k,r=struct.unpack_from('<II',b,8)
assert b[:8]==b'ANDROID!' and b[40:44]==b'\x03\0\0\0'
assert b[4096:4096+k]==pathlib.Path('linux/out/Image.capri').read_bytes()
p=4096+((k+4095)//4096)*4096
assert b[p:p+r]==pathlib.Path('initrd.gz').read_bytes()
print('Verified v3 kernel and ramdisk layout',len(b))
PY
