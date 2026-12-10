#!/usr/bin/env bash

set -oue pipefail

# Install Zed from its release tarball. The upstream install.sh targets
# ~/.local, which during an image build is root's home and is not shipped.
# This mirrors what it does, rooted at /opt instead (BlueBuild's optfix moves
# /opt/zed.app to /usr/lib/opt at build time).

ZED_VERSION="v1.32.0"
ASSET="zed-linux-x86_64.tar.gz"

TEMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TEMP_DIR}"' EXIT
cd "${TEMP_DIR}"

echo "Installing Zed ${ZED_VERSION} from prebuilt binary..."

curl -fLO "https://github.com/zed-industries/zed/releases/download/${ZED_VERSION}/${ASSET}"
tar -xzf "${ASSET}"

mkdir -p /opt
cp -r zed.app /opt/zed.app
ln -sf /opt/zed.app/bin/zed /usr/bin/zed

install -Dm 644 zed.app/share/applications/dev.zed.Zed.desktop /usr/share/applications/dev.zed.Zed.desktop
sed -i "s|Exec=zed|Exec=/usr/bin/zed|g" /usr/share/applications/dev.zed.Zed.desktop
for icon in zed.app/share/icons/hicolor/*/apps/zed.png; do
  size_dir="$(basename "$(dirname "$(dirname "${icon}")")")"
  install -Dm 644 "${icon}" "/usr/share/icons/hicolor/${size_dir}/apps/zed.png"
done

echo "Zed installed successfully at /opt/zed.app, launched via /usr/bin/zed"
