#!/usr/bin/env bash
set -euo pipefail

VERSION="0.289"
PKG_NAME="chdman"
ARCH="aarch64"
PKG_DIR="build-pkg"
PREFIX_PATH="$PKG_DIR/data/data/com.termux/files/usr"
DEB_FILE="${PKG_NAME}_${VERSION}_${ARCH}.deb"

rm -rf "$PKG_DIR"
mkdir -p "$PKG_DIR/DEBIAN" \
         "$PREFIX_PATH/bin" \
         "$PREFIX_PATH/share/man/man1" \
         "$PREFIX_PATH/share/doc/chdman"

cp build/chdman "$PREFIX_PATH/bin/chdman"
cp man/chdman.1.gz "$PREFIX_PATH/share/man/man1"
cp README.md "$PREFIX_PATH/share/doc/chdman"

chmod 755 "$PREFIX_PATH/bin/"* \
          "$PKG_DIR/DEBIAN"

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
echo "Built: $DEB_FILE"
