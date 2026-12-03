#!/usr/bin/env bash

set -oue pipefail

# Install resumectl from prebuilt binary

RESUMECTL_VERSION="1.2.0"
ASSET="resumectl_${RESUMECTL_VERSION}_linux_amd64.tar.gz"
BASE_URL="https://github.com/juhnny5/resumectl/releases/download/v${RESUMECTL_VERSION}"

TEMP_DIR=$(mktemp -d)
trap 'rm -rf "${TEMP_DIR}"' EXIT
cd "${TEMP_DIR}"

echo "Installing resumectl ${RESUMECTL_VERSION} from prebuilt binary..."

curl -fLO "${BASE_URL}/${ASSET}"
curl -fsSL "${BASE_URL}/checksums.txt" | sha256sum -c --ignore-missing
tar -xzf "${ASSET}"
install -m 755 resumectl /usr/bin/resumectl

echo "resumectl installed successfully at /usr/bin/resumectl"
