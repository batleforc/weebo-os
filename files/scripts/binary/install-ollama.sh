#!/usr/bin/env bash

set -oue pipefail

# Install Ollama from its release tarballs, with the ROCm backend for AMD GPUs.
#
# The upstream install.sh is not usable in an image build: it puts the binary
# in /usr/local/bin, which on an ostree system is /var/usrlocal and is not
# shipped by the image, and its systemd unit and `ollama` user are created
# imperatively. Here everything lands in /usr, and the unit and the system
# user are declared by files/system (ollama.service, sysusers.d/ollama.conf).
#
# The CUDA backends (lib/ollama/cuda_v*) are left out of the generic tarball:
# they weigh over a gigabyte and this image targets AMD hardware.

OLLAMA_VERSION="v0.40.21"
BASE_URL="https://github.com/ollama/ollama/releases/download/${OLLAMA_VERSION}"

TEMP_DIR=$(mktemp -d)
trap 'rm -rf "${TEMP_DIR}"' EXIT
cd "${TEMP_DIR}"

echo "Installing Ollama ${OLLAMA_VERSION} (CPU + ROCm backends)..."

curl -fLO "${BASE_URL}/ollama-linux-amd64.tar.zst"
curl -fLO "${BASE_URL}/ollama-linux-amd64-rocm.tar.zst"
curl -fsSL "${BASE_URL}/sha256sum.txt" | sha256sum -c --ignore-missing

tar --zstd -xf ollama-linux-amd64.tar.zst -C /usr --exclude='lib/ollama/cuda_v*'
tar --zstd -xf ollama-linux-amd64-rocm.tar.zst -C /usr

/usr/bin/ollama --version || true

echo "Ollama installed successfully at /usr/bin/ollama"
