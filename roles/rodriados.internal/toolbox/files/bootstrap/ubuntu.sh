#!/usr/bin/env bash
# Personal workspace setup automation.
# @file The bootstrap script for Ubuntu toolbox containers.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira
set -e

export DEBIAN_FRONTEND=noninteractive

# Read the OS release variables for the Ubuntu distribution currently running in
# the container. Note that it may be different from the host.
source /etc/os-release
UBUNTU_ARCH="$(dpkg --print-architecture)"
UBUNTU_MAJOR="${VERSION_ID%%.*}"

# Installs the baseline packages for the container.
# @param $@ Additional packages to be installed.
install-packages() {
  local BASE_PACKAGES=(gawk git jq nano unzip)
  sudo apt-get install -y "${BASE_PACKAGES[@]}" "$@"
}

# Forces the installation of fzf version available for Ubuntu26.
# @return The temporary file of the fzf installation file.
get-fzf-ubuntu26() {
  if (( UBUNTU_MAJOR >= 26 )); then
    echo "fzf"
  else
    FZF_DEB="fzf_0.67.0-1_${UBUNTU_ARCH}.deb"
    TMP_FZF_DEB=$(mktemp --suffix=.deb)
    curl -fsSL "http://de.archive.ubuntu.com/ubuntu/pool/universe/f/fzf/${FZF_DEB}" -o "${TMP_FZF_DEB}"
    echo "${TMP_FZF_DEB}"
  fi
}

# Install required packages for toolbox container. These packages enable a seamless
# transition between the host and toolbox containers shells.
sudo apt-get update
sudo apt-get install -y ca-certificates curl

install-packages \
  "$(get-fzf-ubuntu26)"
