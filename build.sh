#!/usr/bin/env bash
set -euo pipefail

RAW_VERSION=$(sed -n 's/.*"\(.*\)".*/\1/p' src/version.cpp)
VERSION=$(echo "$RAW_VERSION" | sed -E 's/ \(([^)]+)\)/+git\1/; s/[^a-zA-Z0-9.+~:-]/-/g')
VERSION="${VERSION:-0.0.0}"

PKG_NAME="chdman"
ARCH="${ARCH:-aarch64}"
PKG_DIR="build-pkg"
PREFIX_PATH="$PKG_DIR/data/data/com.termux/files/usr"
DEB_FILE="${PKG_NAME}_${VERSION}_${ARCH}.deb"

rm -rf "$PKG_DIR"
mkdir -p "$PKG_DIR/DEBIAN" \
         "$PREFIX_PATH/bin" \
         "$PREFIX_PATH/share/man/man1" \
         "$PREFIX_PATH/share/doc/chdman"

cp build/chdman "$PREFIX_PATH/bin/chdman"
if [ -f man/chdman.1.gz ]; then
    cp man/chdman.1.gz "$PREFIX_PATH/share/man/man1"
elif [ -f man/chdman.1 ]; then
    gzip -c man/chdman.1 > "$PREFIX_PATH/share/man/man1/chdman.1.gz"
fi
cp README.md "$PREFIX_PATH/share/doc/chdman"

chmod 755 "$PREFIX_PATH/bin/"* "$PKG_DIR/DEBIAN"

INSTALLED_SIZE=$(du -sk "$PKG_DIR/data" | cut -f1)

command cat <<EOF > "$PKG_DIR/DEBIAN/control"
Package: ${PKG_NAME}
Version: ${VERSION}
Architecture: ${ARCH}
Maintainer: ${MAINTAINER:-$(git config user.name 2>/dev/null || echo "termux")}
Installed-Size: ${INSTALLED_SIZE}
Depends: libflac, utf8proc, zlib, zstd
Section: utils
Priority: optional
Description: chdman standalone
EOF

dpkg-deb --build --root-owner-group "$PKG_DIR" "$DEB_FILE"
rm -rf "$PKG_DIR"
echo "Built: $DEB_FILE"
