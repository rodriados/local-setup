# Personal workspace setup automation.
# @file Extract and validate the latest stable UCX source archive.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira

include "common";

# Select the archive published by UCX. GitHub's automatically generated source archives
# do not include the same build files.
assert(isempty(inputs); "Expected one UCX release.") |
assert(.draft != true and .prerelease != true; "Expected a stable UCX release.") |
assert(.tag_name | type == "string" and test("\\Av?[0-9]+[.][0-9]+[.][0-9]+\\z"); "Invalid UCX release tag.") |
(.tag_name | ltrimstr("v")) as $version |
[.assets[] | select(.name == "ucx-\($version).tar.gz")] |
assert(length == 1; "Expected one UCX source archive.") |
.[0] |
assert(.browser_download_url | is_valid_url; "Invalid UCX archive URL.") |
assert(.digest | type == "string" and startswith("sha256:"); "Expected a UCX SHA-256 digest.") |
(.digest | ltrimstr("sha256:")) as $checksum |
assert($checksum | is_valid_sha256; "Invalid UCX SHA-256 checksum.") |
[.browser_download_url, $checksum] | join(" ")
