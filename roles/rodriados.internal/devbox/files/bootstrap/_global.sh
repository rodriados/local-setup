#!/usr/bin/env bash
# Personal workspace setup automation.
# @file The bootstrap script for all devbox containers.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira
set -e

VSCODE_SERVER_VOLUME="${HOME}/.volume/.vscode-server"
VSCODE_SERVER_HOME="${HOME}/.vscode-server"

# Ensure the root .vscode-server directory exists so the server binaries can be shared
# with the host and other devbox containers.
if [ ! -d "${VSCODE_SERVER_HOME}" ]; then
  mkdir -p "${VSCODE_SERVER_HOME}"
fi

# Isolate extensions and their cache so each container has its own list of extensions
# independent from the host and every other devbox container.
for directory in extensions extensionsCache; do
  TARGET="${VSCODE_SERVER_VOLUME}/${directory}"
  LINK="${VSCODE_SERVER_HOME}/${directory}"

  if [ ! -d "${TARGET}" ]; then
    mkdir -p "${TARGET}"
  fi

  if [ ! -L "${LINK}" ] || [ ! -e "${LINK}" ] \
      || [ "$(readlink -f "${LINK}")" != "$(readlink -f "${TARGET}")" ]; then
    rm -rf "${LINK}"
    ln -s "${TARGET}" "${LINK}"
  fi
done
