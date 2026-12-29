#!/usr/bin/env bash
# Personal workspace setup automation.
# @file Update the UCX and OpenMPI archive URLs and checksums in versions.txt.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira
set -euo pipefail

SCRIPTFILE=$(realpath "$0")
SCRIPTPATH=$(dirname "$SCRIPTFILE")
SOURCEROOT=$(dirname "$SCRIPTPATH")
VERSIONFILE="$SOURCEROOT/roles/rodriados.internal/sandbox/files/containers/mpi/versions.txt"
declare -r SCRIPTFILE SCRIPTPATH SOURCEROOT VERSIONFILE

# Auxiliary function to bail out with a message.
# @param $1 The informative message to bail out of the script with.
# @return Never returns and kills execution.
die () {
  echo "$1" >&2
  exit 1
}

# Select the UCX release archive and its SHA-256 digest. The automatically generated
# GitHub source archives do not include the same build files.
# @return The UCX source download link and its corresponding SHA-256 digest.
get-ucx-release() {
  curl -fsSL "https://api.github.com/repos/openucx/ucx/releases/latest" |
    jq -er -L "$SCRIPTPATH/filters" -f "$SCRIPTPATH/filters/extract-ucx-release.jq"
}

# Track stable releases in the OpenMPI 5.0 series. The first entry in the release
# details may be a release candidate that must be skipped.
# @return The OpenMPI source download link and its corresponding SHA-256 digest.
get-mpi-release() {
  curl -fsSL "https://www.open-mpi.org/software/ompi/v5.0/downloads/releases.json" |
    jq -er -L "$SCRIPTPATH/filters" -f "$SCRIPTPATH/filters/extract-mpi-release.jq"
}

# Write the manifest atomically by creating a temporary file beside the destination.
# Preserve existing permissions and discard the temporary file if the update fails.
# @param stdin The complete contents of the versions file.
write-versionfile() (
  TEMPORARY=$(mktemp "$VERSIONFILE.XXXXX")
  trap 'rm -f -- "$TEMPORARY"' EXIT

  if [ -f "$VERSIONFILE" ];
    then chmod --reference="$VERSIONFILE" "$TEMPORARY"
    else chmod 644 "$TEMPORARY"
  fi

  cat > "$TEMPORARY"
  mv -fT "$TEMPORARY" "$VERSIONFILE"
)

# Each filter returns a validated archive URL and SHA-256 checksum. Resolve both
# releases before writing the manifest.
UCXRELEASE=$(get-ucx-release) || die "Cannot resolve the UCX release."
MPIRELEASE=$(get-mpi-release) || die "Cannot resolve the OpenMPI release."

# Write one row per package in the format expected by the MPI sandbox build scripts.
# Each row contains the package name, archive URL and SHA-256 checksum.
write-versionfile <<EOF
ucx $UCXRELEASE
openmpi $MPIRELEASE
EOF
