#!/usr/bin/env bash
# Personal workspace setup automation.
# @file Update the pinned application versions.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira
set -eo pipefail

SCRIPTFILE=$(realpath "$0")
SCRIPTPATH=$(dirname "$SCRIPTFILE")
declare -r SCRIPTFILE SCRIPTPATH

readonly VERSIONDIR="$SCRIPTPATH/versionfile"
readonly VERSIONINDEX="$VERSIONDIR/.index.json"

# Auxiliary function to bail out with a message.
# @param $1 The informative message to bail out of the script with.
# @return Never returns and kills execution.
die() {
  echo "$1" >&2
  exit 1
}

# Extract the release sources for the requested applications from the index.
# @param $@ The application names to look up.
# @return One tab-separated row per match with the name, schema, template and url.
extract-index() {
  cat "$VERSIONINDEX" | jq -er '
    to_entries[]
      | select(.key | IN($ARGS.positional[]))
      | [.key, .value.schema, .value.asset, .value.url]
      | @tsv' --args "$@"
}

# Fetch the upstream release index and extract the matching archive details.
# @param stdin One tab-separated source row from extract-index.
# @return A tab-separated row with the name, version, checksum and download url.
process-index() {
  IFS=$'\t' read -r NAME SCHEMA TEMPLATE INDEXURL || return 1

  curl -fsSL "$INDEXURL" |
    jq -er -f "$SCRIPTPATH/process-version-schema.jq" \
      --arg name "$NAME"                              \
      --arg schema "$SCHEMA"                          \
      --arg template "$TEMPLATE"
}

# Update missing or outdated version files.
# @param $@ The application names to check.
# @return A status message for each missing or outdated version file.
update() {
  extract-index "$@" | while read -r index; do
    process-index <<< "$index" | {
      IFS=$'\t' read -r NAME NUMBER SHA256 URL || return 1
      local FILECONTENTS="$NAME $NUMBER $SHA256 $URL"

      if ! cmp -s "$VERSIONDIR/$NAME" <<< "$FILECONTENTS"; then
        if [[ -n "$UPDATE_DRYRUN_ARGUMENT" ]];
          then echo "Outdated $NAME, found $NUMBER"
          else
            write-versionfile "$VERSIONDIR/$NAME" <<< "$FILECONTENTS"
            echo "Updated $NAME to $NUMBER"
        fi
      fi
    }
  done
}

# Replace a version file atomically, preserving its existing permissions.
# @param $1 The destination path for the application's version file.
# @param stdin A space-separated record with the name, version, checksum and url.
# @return Zero on success or a nonzero status if the write fails.
write-versionfile() (
  TEMPORARY=$(mktemp "$1.XXXXX")
  trap 'rm -f -- "$TEMPORARY"' EXIT

  if [ -f "$1" ];
    then chmod --reference="$1" "$TEMPORARY"
    else chmod 644 "$TEMPORARY"
  fi

  cat > "$TEMPORARY"
  mv -fT "$TEMPORARY" "$1"
)

# Show a help message to the user and terminate script execution.
# @param $@ The optional command to get help message for.
runhelp() {
  echo "Usage: update-versions.sh [options] [name ...]"
  echo
  echo "Update pinned application versions."
  echo
  echo "Arguments:"
  echo "  name              Name of application to update version of."
  echo "                    By default, all known version are updated."
  echo
  echo "Options:"
  echo "  -d, --dry-run     Run in dry-run mode and makes no changes."
  echo "  -h, --help        Display this help message and exit."
}


# Interpret the command line arguments. We assume that every positional argument
# is the name of a version file that may be updated.
while [ "$#" -gt 0 ]; do
  case "$1" in
    -h | --help | help ) runhelp; exit 0                    ;;
    -d | --dry-run     ) UPDATE_DRYRUN_ARGUMENT=1;  shift   ;;
    *                  ) UPDATE_NAMELIST+=("$1");   shift   ;;
  esac
done

# Update the list of version files given by the command line. If no name is given
# by the user through the command line, then all version files found in the index
# will be updated, respecting dry-run mode.
if [[ ${#UPDATE_NAMELIST[@]} -eq 0 ]]; then
  readarray -t UPDATE_NAMELIST < <(
    jq -r 'keys[]' "$VERSIONINDEX"
  )
fi

update "${UPDATE_NAMELIST[@]}"
