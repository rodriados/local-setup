# Personal workspace setup automation.
# @file Extract and validate the latest stable OpenMPI 5.0 source archive.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira

include "common";

# The first release may be a release candidate. Use the stable version named by the
# index and require exactly one matching gzip source archive.
assert(isempty(inputs); "Expected one OpenMPI release index.") |
.latest_release as $version |
assert($version | type == "string" and test("\\A5[.]0[.][0-9]+\\z"); "Invalid OpenMPI 5.0 release.") |
[
  .release_details[] |
  select(.version == $version) |
  .files[] |
  select(.name == "openmpi-\($version).tar.gz")
] |
assert(length == 1; "Expected one OpenMPI source archive.") |
.[0] |
assert(.url | is_valid_url; "Invalid OpenMPI archive URL.") |
assert(.sha256 | is_valid_sha256; "Invalid OpenMPI SHA-256 checksum.") |
[.url, .sha256] | join(" ")
