#!/usr/bin/env bash

set -oue pipefail

# Install rmux from the upstream release tarball.
#
# Since v0.11.0 the tarball is a relocatable prefix (bin/, libexec/, share/):
# bin/rmux is a thin launcher that execs ../libexec/rmux/rmux, so the tree is
# installed under /usr as a whole rather than copying a single binary.

RMUX_VERSION="v0.11.0"
VERSION="${RMUX_VERSION#v}"
ASSET="rmux-${VERSION}-linux-x86_64.tar.gz"
BASE_URL="https://github.com/Helvesec/rmux/releases/download/${RMUX_VERSION}"

TEMP_DIR=$(mktemp -d)
trap 'rm -rf "${TEMP_DIR}"' EXIT
cd "${TEMP_DIR}"

echo "Installing rmux ${RMUX_VERSION} from prebuilt binary..."

curl -fLO "${BASE_URL}/${ASSET}"
curl -fsSL "${BASE_URL}/SHA256SUMS" | sha256sum -c --ignore-missing

tar -xzf "${ASSET}"
SRC="rmux-${VERSION}-linux-x86_64"

install -Dm 755 "${SRC}/bin/rmux" /usr/bin/rmux
install -Dm 755 "${SRC}/bin/rmux-daemon" /usr/bin/rmux-daemon
install -Dm 755 "${SRC}/libexec/rmux/rmux" /usr/libexec/rmux/rmux
install -Dm 644 "${SRC}/share/man/man1/rmux.1" /usr/share/man/man1/rmux.1
install -Dm 644 "${SRC}/share/bash-completion/completions/rmux" /usr/share/bash-completion/completions/rmux
install -Dm 644 "${SRC}/share/zsh/site-functions/_rmux" /usr/share/zsh/site-functions/_rmux
install -Dm 644 "${SRC}/share/fish/vendor_completions.d/rmux.fish" /usr/share/fish/vendor_completions.d/rmux.fish
install -Dm 644 -t /usr/share/licenses/rmux "${SRC}"/LICENSE* "${SRC}/share/licenses/rmux/THIRD-PARTY-NOTICES.txt"

rmux --version

echo "rmux installed successfully at /usr/bin/rmux"
