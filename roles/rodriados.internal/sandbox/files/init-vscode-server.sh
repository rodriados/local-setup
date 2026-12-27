#!/usr/bin/env bash
# Personal workspace setup automation.
# @file Script for isolating vscode container extensions.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira
set -eu

declare VSCODE_SERVER_HOME="${HOME:?}/.vscode-server"
declare VSCODE_SERVER_SHARED="${SANDBOX_SHARED_VOLUME:?}/.vscode-server"
declare VSCODE_SERVER_PRIVATE="${SANDBOX_PRIVATE_VOLUME:?}/.vscode-server"

# Ensure a symlink at the given link path points to the expected target, recreating
# it if missing, broken, or pointing elsewhere.
# @param $1 The target path the symlink should point to.
# @param $2 The symlink path to create or verify.
ensure_symlink() {
  local target="$1"
  local link="$2"

  if [ ! -L "${link}" ] || [ ! -e "${link}" ] \
      || [ "$(readlink -f "${link}")" != "$(readlink -f "${target}")" ]; then
    rm -rf "${link}"
    ln -s "${target}" "${link}"
  fi
}

# Ensure the root .vscode-server directory exists so the server binaries can be shared
# with the host and other sandbox containers.
if [ ! -d "${VSCODE_SERVER_SHARED}" ]; then
  mkdir -p "${VSCODE_SERVER_SHARED}"
fi

# Isolate extensions and their cache so each container has its own list of extensions
# independent from the host and every other sandbox container.
for directory in extensions extensionsCache; do
  PRIVATE="${VSCODE_SERVER_PRIVATE}/${directory}"
  SHARED="${VSCODE_SERVER_SHARED}/${directory}"

  if [ ! -d "${PRIVATE}" ]; then
    mkdir -p "${PRIVATE}"
  fi

  ensure_symlink "${PRIVATE}" "${SHARED}"
done

# Link the home directory to the shared volume so vscode can access the shared binaries
# and files while keeping extensions private to each sandbox container.
ensure_symlink "${VSCODE_SERVER_SHARED}" "${VSCODE_SERVER_HOME}"
