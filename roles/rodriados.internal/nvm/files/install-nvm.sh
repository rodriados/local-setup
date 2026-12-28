#!/usr/bin/env bash
# Personal workspace setup automation.
# @file Install NVM without installing Node.js.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira
set -euo pipefail

declare NVM_PREVIOUS_VERSION=""
export NVM_DIR="${NVM_DIRECTORY:?}"

# Load NVM without activating a Node.js version and return the installed NVM version.
# @return The version of NVM that is installed in the given directory.
get_current_nvm_version() {
  set +u
  source "$NVM_DIRECTORY/nvm.sh" --no-use >/dev/null 2>&1 || return 1
  nvm --version
}

# Skip installation when NVM is already present unless the caller explicitly requests
# an update by setting NVM_FORCE_UPDATE.
if [ ! -s "${NVM_DIRECTORY}/nvm.sh" ];
  then mkdir -p "${NVM_DIRECTORY}"
  else
    # If we cannot read the installed version because of possible corruption, stop
    # even on a forced update. A corrupted NVM installation requires manual repair.
    NVM_PREVIOUS_VERSION="$(get_current_nvm_version)"
    if [ -z "${NVM_FORCE_UPDATE:-}" ]; then
      echo present
      exit 0
    fi
fi

export PROFILE="${NVM_PROFILE:?}"
export NODE_VERSION="${NVM_INSTALL_NODE_VERSION:-}"
export NVM_INSTALL_VERSION="${NVM_INSTALL_VERSION:-}"
export XDG_CONFIG_HOME=''

# The NVM installer honors PROFILE only if the file already exists, otherwise it
# is simply ignored. Therefore, we must create it first if it is missing.
if [ ! -f "$NVM_PROFILE" ];
  then touch "$NVM_PROFILE"
fi

# Download the NVM installer from the configured URL and pipe it directly to bash.
# This lets the installer configure the shell profile, but it also allows the server
# to run arbitrary code with the current user's privileges. That's not great, but
# apparently it is the best NVM got.
curl -fsSL "${NVM_INSTALL_URL:?}" | bash >&2
NVM_CURRENT_VERSION="$(get_current_nvm_version)"

# Compare the current NVM version with the previously installed version, if any.
# Report installed for a first install or a version change and present if the version
# stayed the same.
if [ "$NVM_CURRENT_VERSION" != "$NVM_PREVIOUS_VERSION" ];
  then echo "installed"
  else echo "present"
fi
