#!/usr/bin/env bash

set -oue pipefail

# Install kubectl and K9S from prebuilt binaries.
#
# Krew is not installed here: it installs itself into $HOME/.krew, which
# during an image build is root's home and is not shipped. Use it per user
# (e.g. through mise).

KUBECTL_VERSION="v1.37.3"
K9S_VERSION="v0.60.0"

TEMP_DIR=$(mktemp -d)
trap 'rm -rf "${TEMP_DIR}"' EXIT
cd "${TEMP_DIR}"

echo "Installing kubectl ${KUBECTL_VERSION} and K9S ${K9S_VERSION} from prebuilt binaries..."

# kubectl: the .sha256 file holds the bare hash
curl -fLO "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/amd64/kubectl"
echo "$(curl -fsSL "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/amd64/kubectl.sha256")  kubectl" | sha256sum -c
install -m 755 kubectl /usr/bin/kubectl
echo "kubectl installed successfully at /usr/bin/kubectl"

# K9S
K9S_URL="https://github.com/derailed/k9s/releases/download/${K9S_VERSION}"
curl -fLO "${K9S_URL}/k9s_Linux_amd64.tar.gz"
curl -fsSL "${K9S_URL}/checksums.sha256" | sha256sum -c --ignore-missing
tar -xzf k9s_Linux_amd64.tar.gz
install -m 755 k9s /usr/bin/k9s
echo "K9S installed successfully at /usr/bin/k9s"

# Bash completion for kubectl
kubectl completion bash > /etc/bash_completion.d/kubectl

echo "Installation of kubectl and K9S completed successfully."
