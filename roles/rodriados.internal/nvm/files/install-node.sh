#!/usr/bin/env bash
# Personal workspace setup automation.
# @file Install the requested Node.js version with NVM.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira
set -eu

export NVM_DIR="${NVM_DIRECTORY:?}"

# Source NVM to make the it functionally available in this script's shell context.
# The --no-use flag keeps NVM from automatically activating a Node.js version.
source "$NVM_DIRECTORY/nvm.sh" --no-use || exit 1

# Try to activate the requested Node.js version from the local installation. If it
# is missing, ask NVM to install and activate it instead.
if nvm use --silent "${NVM_NODE_VERSION:?}";
  then echo "present"
  else
    nvm install "$NVM_NODE_VERSION" >&2 || exit 1
    echo "installed"
fi

# Report the path of the binary folder of the now-in-use Node.js version. Ansible
# requires this to enable the correct version of NPM to be used.
echo "${NVM_BIN:?}"
