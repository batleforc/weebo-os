#!/usr/bin/env bash

set -oue pipefail

# Install OpenLogi, the Logitech HID++ companion (DPI, report rate, SmartShift…).
# It replaces Solaar: its own udev rule (/etc/udev/rules.d/70-openlogi.rules)
# grants the seat user the hidraw/uinput access solaar-udev used to provide.
OPENLOGI_VERSION="0.9.0"
OPENLOGI_REPO="AprilNEA/OpenLogi"
ASSET="openlogi-v${OPENLOGI_VERSION}-linux-amd64.rpm"
BASE_URL="https://github.com/${OPENLOGI_REPO}/releases/download/v${OPENLOGI_VERSION}"

TEMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TEMP_DIR}"' EXIT
cd "${TEMP_DIR}"

echo "Installing OpenLogi ${OPENLOGI_VERSION}..."

curl -fLO "${BASE_URL}/${ASSET}"
# The RPM is unsigned, so its integrity rests on the published checksum.
curl -fsSL "${BASE_URL}/SHA256SUMS" | sha256sum -c --ignore-missing

# The rpm declares no dependencies, so its runtime libraries are pulled explicitly
dnf install -y libxcb libxkbcommon-x11

# --nosignature: upstream does not sign the RPM, and rpm 6 (Fedora 45) refuses
# unsigned packages by default. The checksum above stands in for it.
# --noscripts: the %post scriptlet runs `udevadm control` under `set -e`, which
# fails during an image build because udevd is not running. Udev rules are
# read at boot anyway.
rpm -i --nosignature --noscripts "${ASSET}"

# Cache refreshes normally done by the skipped scriptlet
gtk-update-icon-cache -qtf /usr/share/icons/hicolor || true
update-desktop-database -q /usr/share/applications || true

echo "OpenLogi installed successfully at /usr/bin/openlogi"
