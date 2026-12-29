#!/usr/bin/env bash
# Personal workspace setup automation.
# @file Create unversioned linker names for the CUDA runtime libraries.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira
set -euo pipefail
shopt -s nullglob

declare -r CUDALIB="/usr/local/cuda/lib64"

# The CUDA-runtime image provides versioned libraries such as libcudart.so.12 that
# linkers do not use. Therefore, we add the name used by the linker, and preserve
# any previously existing files and valid links.
for LIBRARY in "$CUDALIB"/lib*.so.[0-9]*; do
  LINK="${LIBRARY%%.so.*}.so"
  if [[ -f "$LIBRARY" && ! -e "$LINK" ]]; then
    ln -sfn "$LIBRARY" "$LINK"
  fi
done
