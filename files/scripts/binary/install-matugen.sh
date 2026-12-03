#!/usr/bin/env bash

set -oue pipefail

# Install matugen (Material You colour generator used by the DMS theming) from
# its release tarball. `cargo install` would put it in root's ~/.cargo, which
# is not shipped by the image.

MATUGEN_VERSION="v4.2.0"
VERSION="${MATUGEN_VERSION#v}"
ASSET="matugen-${VERSION}-x86_64.tar.gz"

TEMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TEMP_DIR}"' EXIT
cd "${TEMP_DIR}"

echo "Installing matugen ${MATUGEN_VERSION} from prebuilt binary..."

curl -fLO "https://github.com/InioX/matugen/releases/download/${MATUGEN_VERSION}/${ASSET}"
tar -xzf "${ASSET}"
install -m 755 matugen /usr/bin/matugen

echo "matugen installed successfully at /usr/bin/matugen"
