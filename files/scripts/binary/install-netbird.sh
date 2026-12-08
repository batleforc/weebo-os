#!/usr/bin/env bash

set -oue pipefail

# Install Netbird (daemon + UI) from prebuilt binaries

NETBIRD_VERSION="0.85.0"
BASE_URL="https://github.com/netbirdio/netbird/releases/download/v${NETBIRD_VERSION}"

TEMP_DIR=$(mktemp -d)
trap 'rm -rf "${TEMP_DIR}"' EXIT
cd "${TEMP_DIR}"

echo "Installing Netbird ${NETBIRD_VERSION} from prebuilt binary..."

curl -fLO "${BASE_URL}/netbird_${NETBIRD_VERSION}_linux_amd64.tar.gz"
curl -fLO "${BASE_URL}/netbird-ui-linux_${NETBIRD_VERSION}_linux_amd64.tar.gz"
curl -fsSL "${BASE_URL}/netbird_${NETBIRD_VERSION}_checksums.txt" | sha256sum -c --ignore-missing
curl -fsSL "${BASE_URL}/netbird-ui_${NETBIRD_VERSION}_checksums.txt" | sha256sum -c --ignore-missing

tar -xzf "netbird_${NETBIRD_VERSION}_linux_amd64.tar.gz"
install -m 755 netbird /usr/bin/netbird
echo "Netbird installed successfully at /usr/bin/netbird"

tar -xzf "netbird-ui-linux_${NETBIRD_VERSION}_linux_amd64.tar.gz"
install -m 755 netbird-ui /usr/bin/netbird-ui
echo "Netbird UI installed successfully at /usr/bin/netbird-ui"
