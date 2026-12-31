#!/usr/bin/env bash
# Personal workspace setup automation.
# @file Download, verify and install the pinned Anki release.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira
set -euo pipefail

: "${ANKI_URL:?}" "${ANKI_CHECKSUM:?}"

WORKDIR=$(mktemp -d)
trap 'rm -rf -- "$WORKDIR"' EXIT
cd "$WORKDIR"

curl -fsSL "$ANKI_URL" -o anki.tar.zst
printf '%s  anki.tar.zst\n' "$ANKI_CHECKSUM" | sha256sum --check --strict
tar --extract --file=anki.tar.zst --strip-components=1 --no-same-owner
./install.sh
