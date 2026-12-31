# Personal workspace setup automation.
# @file Extract and validate release metadata for a versionfile entry.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira

def EXPECTED_PATTERN_SHA256: "^[a-fA-F0-9]{64}$";
def EXPECTED_PATTERN_URL: "^https://[^\\s/]+/\\S+$";
def EXPECTED_PATTERN_GITHUB_VERSION: "^v?[0-9]+(\\.[0-9]+)+$";
def EXPECTED_PATTERN_OPENMPI_VERSION: "^5\\.0\\.[0-9]+$";

# Raise an error if the given condition is false or null.
# @param $cond The condition to check.
# @param $msg The error message to report if the check fails.
# @return The original input unchanged if the check passes.
def assert($cond; $msg):
  if $cond then . else error($msg) end;

# Expand the archive filename template supplied by the updater.
# @param $template The filename pattern containing $NAME, $TAG or $VERSION.
# @param $name The application name from the release index.
# @param $tag The original release tag.
# @param $version The release version number.
# @return The expected archive filename.
def format_template($tag; $version):
  $template
    | gsub("\\$NAME"; $name)
    | gsub("\\$TAG"; $tag)
    | gsub("\\$VERSION"; $version);

# Select the first matching asset from a stable GitHub release.
# @param . The release object returned by the GitHub API.
# @return An array containing the version, SHA-256 digest and download URL.
def process_release_github:
  if .draft or .prerelease or (.tag_name | test(EXPECTED_PATTERN_GITHUB_VERSION) | not)
    then error("Expected a stable numeric GitHub release")
    else (.tag_name | ltrimstr("v")) as $version
      | format_template(.tag_name; $version) as $file
      | (first(.assets[] | select(.name == $file)) // error("Missing GitHub release: \($file)"))
      | assert(.digest | startswith("sha256:"); "Expected a SHA-256 digest")
        | [$version, (.digest | ltrimstr("sha256:")), .browser_download_url]
  end;

# Select the first matching archive for the latest stable OpenMPI 5.0 release.
# @param . The OpenMPI release index with the latest version and release details.
# @return An array containing the version, SHA-256 digest and download URL.
def process_release_openmpi:
  .latest_release as $version |
  if ($version | test(EXPECTED_PATTERN_OPENMPI_VERSION) | not)
    then error("Expected a stable OpenMPI 5.0 release")
    else format_template($version; $version) as $file
      | (first(.release_details[] | select(.version == $version) | .files[] | select(.name == $file))
          // error("Missing OpenMPI release asset: \($file)"))
        | [$version, .sha256, .url]
  end;

# Process the release metadata using the schema selected by the updater.
# @param . The JSON response from the upstream release source.
# @param $schema The release schema, either github or openmpi.
# @return An array containing the version, SHA-256 digest and download URL.
def process_by_schema:
  if $schema == "github"
    then process_release_github
  elif $schema == "openmpi"
    then process_release_openmpi
  else
    error("Unknown schema: \($schema)")
  end;

process_by_schema as [$version, $sha256, $url]
  | assert($sha256 | test(EXPECTED_PATTERN_SHA256); "Invalid SHA-256 checksum")
  | assert($url | test(EXPECTED_PATTERN_URL); "Invalid archive URL")
  | [$name, $version, $sha256, $url] | @tsv
