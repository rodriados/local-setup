#!/usr/bin/env bash
# Personal workspace setup automation.
# @file The bootstrap script for Ubuntu 24 devbox containers.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira
set -e

# Unfortunately the 'fzf' version installed by the package manager on Ubuntu 24 is
# incompatible to later versions and may cause issues that breaks the seamless integration
# between the host and the devbox containers. Therefore, we must manually install
# a newer version to restore the desired behavior.

export DEBIAN_FRONTEND=noninteractive

# Read the OS release variables for the Ubuntu distribution currently running in
# the container. Note that it may be different from the host.
source /etc/os-release
UBUNTU_ARCH="$(dpkg --print-architecture)"
UBUNTU_MAJOR="${VERSION_ID%%.*}"

# Download the 'fzf' version packaged for Ubuntu-26. The version hardcoded here is
# believed to be enough to be integrated seamlessly with the host.
FZF_DEB="fzf_0.67.0-1_${UBUNTU_ARCH}.deb"
TMP_FZF_DEB=$(mktemp --suffix=.deb)
curl -fsSL "http://de.archive.ubuntu.com/ubuntu/pool/universe/f/fzf/${FZF_DEB}" -o "${TMP_FZF_DEB}"

# Remove the version installed by the container's bootstrap and force installation
# of the version previously downloaded above.
sudo apt-get remove -y fzf
sudo apt-get install -y "${TMP_FZF_DEB}"
