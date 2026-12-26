#!/bin/bash
set -e
BUILD_DIR="$1"
OUT_DIR="$2"
mkdir -p "$OUT_DIR" /tmp/sd-static-libs
TC=$(find "$BUILD_DIR/staging_dir" -maxdepth 1 -type d -name "toolchain-x86_64_gcc-*_musl" | head -1)/bin
INC="$BUILD_DIR/staging_dir/target-x86_64_musl/usr/include"
ln -sf "$BUILD_DIR/staging_dir/target-x86_64_musl/usr/lib/libcrypto.a" /tmp/sd-static-libs/
ln -sf "$BUILD_DIR/staging_dir/target-x86_64_musl/usr/lib/libssl.a"    /tmp/sd-static-libs/
export PATH="$BUILD_DIR/staging_dir/host/bin:$HOME/.cargo/bin:$PATH"
source "$HOME/.cargo/env" 2>/dev/null || true
if [ ! -d sd-src/.git ]; then
  git clone --depth 1 https://github.com/pymumu/smartdns.git sd-src
else
  git -C sd-src fetch --depth 1 origin master && git -C sd-src reset --hard FETCH_HEAD
fi
cd sd-src
echo "SmartDNS commit: $(git rev-parse HEAD) $(git log -1 --format='%ci %s')"
export CC="$TC/x86_64-openwrt-linux-musl-gcc"
export STRIP="$TC/x86_64-openwrt-linux-musl-strip"
export CFLAGS="-O2 -g -I$INC"
export LDFLAGS="-L/tmp/sd-static-libs"
export CARGO_TARGET_X86_64_UNKNOWN_LINUX_MUSL_LINKER="$TC/x86_64-openwrt-linux-musl-gcc"
./package/build-pkg.sh \
  --platform openwrt \
  --arch all \
  --filearch x86_64-openwrt-all \
  --static --with-ui \
  --outputdir "$OUT_DIR"
ls -lh "$OUT_DIR"/*.apk
