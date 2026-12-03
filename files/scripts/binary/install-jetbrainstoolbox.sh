#!/usr/bin/env bash

set -oue pipefail

# Install JetBrains Toolbox

JETBRAINS_TOOLBOX_VERSION="3.10.0.90010"
ASSET="jetbrains-toolbox-${JETBRAINS_TOOLBOX_VERSION}.tar.gz"
BASE_URL="https://download.jetbrains.com/toolbox"

TEMP_DIR=$(mktemp -d)
trap 'rm -rf "${TEMP_DIR}"' EXIT
cd "${TEMP_DIR}"

echo "Installing JetBrains Toolbox ${JETBRAINS_TOOLBOX_VERSION} from prebuilt binary..."

curl -fLO "${BASE_URL}/${ASSET}"
curl -fsSL "${BASE_URL}/${ASSET}.sha256" | sha256sum -c
tar -xzf "${ASSET}"

# Install in a subdirectory of /opt and expose the binary in /usr/bin
mkdir -p /opt/jetbrains-toolbox
cp -r jetbrains-toolbox-*/* /opt/jetbrains-toolbox/
ln -sf /opt/jetbrains-toolbox/bin/jetbrains-toolbox /usr/bin/jetbrains-toolbox

echo "JetBrains Toolbox installed successfully at /opt/jetbrains-toolbox and symlinked to /usr/bin/jetbrains-toolbox"
