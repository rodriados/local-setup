#!/usr/bin/env bash
# Personal workspace setup automation.
# @file Build and install UCX and Open MPI with CUDA support.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira
set -eu

declare -r UCXDIR="/opt/ucx"
declare -r MPIDIR="/opt/openmpi"
declare -r CUDADIR="/usr/local/cuda-12.9"

SCRIPTFILE=$(realpath "$0")
SCRIPTPATH=$(dirname "$SCRIPTFILE")
SOURCEROOT=$(dirname "$SCRIPTPATH")
declare -r SCRIPTFILE SCRIPTPATH SOURCEROOT

BUILDJOBS="${BUILDJOBS:-$(nproc)}"

# Check for an existing Open MPI installation by looking for an executable mpirun.
# If found, skip installation without checking the installed version, and without
# checking whether the installed version has CUDA support or not.
if [ -x "$MPIDIR/bin/mpirun" ]; then
  echo "OpenMPI already installed at $MPIDIR, skipping build."
  exit 0
fi

# Auxiliary function to bail out with a message.
# @param $1 The informative message to bail out of the script with.
# @return Never returns and kills execution.
die () {
  echo "$1" >&2
  exit 1
}

# Read package dependency versions file. Require one row per package, with the name,
# download URL and SHA-256 digest separated by spaces.
while read -r PACKAGE RELEASE || [ -n "$PACKAGE" ]; do
  case "$PACKAGE" in
    ucx     ) read -r UCXURL UCXCHECKSUM      ;;
    openmpi ) read -r MPIURL MPICHECKSUM      ;;
    *       ) die "Unknown package: $PACKAGE" ;;
  esac <<< "$RELEASE"
done < "$SOURCEROOT/versions.txt"

: "${UCXURL:?}" "${UCXCHECKSUM:?}"
: "${MPIURL:?}" "${MPICHECKSUM:?}"

# Creates the temporary directory into which the packages will be downloaded and
# built. After a successful installation, the source code is automatically deleted.
BUILDDIR="$(mktemp --tmpdir -d build-XXXXX)"
trap 'rm -rf "${BUILDDIR}"' EXIT

# Download a gzip-compressed tar archive from the given URL into a temporary file
# and strip its top-level directory so the build path is independent of the version.
# @param $1 The URL of the gzip-compressed tar archive to download.
# @param $2 The expected SHA-256 checksum of the archive to download.
# @param $3 The directory to extract the sources into.
download-unpack() {
  local DOWNLOAD_URL="$1"
  local DOWNLOAD_CHECKSUM="$2"
  local DOWNLOAD_TARGET="$3"
  local DOWNLOAD_TEMPORARY="$BUILDDIR/download.tar.gz"

  curl -fsSL "$DOWNLOAD_URL" -o "$DOWNLOAD_TEMPORARY"
  echo "$DOWNLOAD_CHECKSUM" "$DOWNLOAD_TEMPORARY" |
    sha256sum --check --strict
  tar -xzf "$DOWNLOAD_TEMPORARY" --strip-components=1 -C "$DOWNLOAD_TARGET"
}

# Download and build UCX with multithreading and CUDA support. The installation will
# be placed in $UCXDIR for use by OpenMPI.
# @return UCX installation in $UCXDIR.
install-ucx() (
  UCXBUILDDIR="$(mktemp --tmpdir="$BUILDDIR" -d)"
  download-unpack "$UCXURL" "$UCXCHECKSUM" "$UCXBUILDDIR"

  cd "$UCXBUILDDIR"

  ./contrib/configure-release \
    --enable-mt               \
    --enable-optimizations    \
    --disable-logging         \
    --disable-debug           \
    --disable-assertions      \
    --prefix="$UCXDIR"        \
    --with-cuda="$CUDADIR"

  make -j"$BUILDJOBS"
  make install
)

# Download and build OpenMPI with CUDA support and the UCX installation in $UCXDIR,
# then install OpenMPI in $MPIDIR.
# @return MPI installation in $MPIDIR.
install-openmpi() (
  MPIBUILDDIR="$(mktemp --tmpdir="$BUILDDIR" -d)"
  download-unpack "$MPIURL" "$MPICHECKSUM" "$MPIBUILDDIR"

  cd "$MPIBUILDDIR"

  ./configure                     \
    --enable-mca-no-build=btl-uct \
    --disable-man-pages           \
    --disable-mpi-fortran         \
    --prefix="$MPIDIR"            \
    --with-cuda="$CUDADIR"        \
    --with-ucx="$UCXDIR"          \
    --with-pmix=internal          \
    --with-hwloc=internal         \
    --with-libevent=internal

  make -j"$BUILDJOBS"
  make install
)

# Install UCX first so that OpenMPI can find its headers and libraries as dependencies
# in $UCXDIR during configuration. Then, install OpenMPI itself in $MPIDIR.
install-ucx
install-openmpi
