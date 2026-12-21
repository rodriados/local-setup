#!/usr/bin/env bash
# Personal workspace setup automation.
# @file Select or install the requested Node.js version with NVM.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira

source "$NVM_DIR/nvm.sh" --no-use || exit 1

if ! nvm use --silent "$NODE_VERSION"; then
  nvm install "$NODE_VERSION" >&2 || exit 1
  echo installed
fi

# Ansible uses the last line to configure PATH for npm.
echo "${NVM_BIN:?}"
