#!/usr/bin/env bash

set -oue pipefail

# Install opencode from its release tarball. The upstream installer targets
# $HOME, which during an image build is root's home and is not shipped.

OPENCODE_VERSION="v2.4.6"
ASSET="opencode-linux-x64.tar.gz"
BASE_URL="https://github.com/anomalyco/opencode/releases/download/${OPENCODE_VERSION}"

TEMP_DIR=$(mktemp -d)
trap 'rm -rf "${TEMP_DIR}"' EXIT
cd "${TEMP_DIR}"

echo "Installing opencode ${OPENCODE_VERSION} from prebuilt binary..."

curl -fLO "${BASE_URL}/${ASSET}"
curl -fsSL "${BASE_URL}/SHA256SUMS" | sha256sum -c --ignore-missing

tar -xzf "${ASSET}"
install -m 755 opencode /usr/bin/opencode

echo "opencode installed successfully at /usr/bin/opencode"
