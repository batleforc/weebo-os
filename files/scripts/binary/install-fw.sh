#!/usr/bin/env bash

set -oue pipefail

# Install the Framework laptop tools:
#   - framework_tool (FrameworkComputer/framework-system): EC / firmware CLI
#   - framework-control (ozturkkl/framework-control): fan / power service
#
# framework-control used to go to /usr/local/bin, which on an ostree system is
# /var/usrlocal and is not shipped by the image, leaving its unit pointing at
# a missing binary. It now lives in /usr/bin with its unit in /usr/lib. The
# service is not enabled: it drives the fans, so turning it on is left to
# `systemctl enable --now framework-control`.

FW_SYSTEM_VERSION="0.6.7"
FW_CONTROL_VERSION="0.5.5"
CONTROL_ASSET="framework-control-service-x86_64.tar.gz"
CONTROL_URL="https://github.com/ozturkkl/framework-control/releases/download/${FW_CONTROL_VERSION}"

TEMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TEMP_DIR}"' EXIT
cd "${TEMP_DIR}"

echo "Installing Framework system ${FW_SYSTEM_VERSION} from prebuilt binary..."
curl -fL "https://github.com/FrameworkComputer/framework-system/releases/download/v${FW_SYSTEM_VERSION}/framework_tool" -o framework_tool
install -m 755 framework_tool /usr/bin/framework_tool

echo "Installing Framework control ${FW_CONTROL_VERSION} from prebuilt binary..."
curl -fLO "${CONTROL_URL}/${CONTROL_ASSET}"
curl -fsSL "${CONTROL_URL}/SHA256SUMS" | sha256sum -c --ignore-missing
tar -xzf "${CONTROL_ASSET}"

install -m 755 framework-control /usr/bin/framework-control
install -Dm 644 framework-control.service /usr/lib/systemd/system/framework-control.service
sed -i 's|/usr/local/bin/framework-control|/usr/bin/framework-control|g' /usr/lib/systemd/system/framework-control.service
grep -q '^ExecStart=/usr/bin/framework-control' /usr/lib/systemd/system/framework-control.service

echo "Framework tools installed at /usr/bin/framework_tool and /usr/bin/framework-control"
