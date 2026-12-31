# Release pins

[All guides](README.md) · [Sandbox builds](sandboxes.md)

The [release index](../support/versionfile/.index.json) lists the applications
and their upstream sources. Each application has a pin beside the index in
[support/versionfile](../support/versionfile/). A pin contains one line with
four space-separated fields in this order.

```text
<name> <version> <sha256> <url>
```

The name matches the filename. The checksum is a 64-digit hexadecimal digest
without a prefix. See the [Anki record](../support/versionfile/anki) for an
example. Ansible and Podman consume these files during installation.

## Refresh pins

The [updater](../support/update-versions.sh) uses Bash 4 or later, curl,
jq 1.6 or later and GNU coreutils. Run these examples from the repository
root. Omit application names to process every entry in the index.

| Task | Command |
| --- | --- |
| Check all pins | `support/update-versions.sh --dry-run` |
| Check one application | `support/update-versions.sh --dry-run anki` |
| Refresh selected pins | `support/update-versions.sh ucx openmpi` |
| Refresh every configured pin | `support/update-versions.sh` |

Use `-d` or `--dry-run` to preview changes without writing files. The updater
prints `Outdated` for each missing or changed pin and skips unchanged pins
silently. A successful dry run exits with 0 even when updates are available.
Use the output to identify which pins would change.

**Only `-d` and `--dry-run` enable a preview.** The updater treats unknown
flags as application names, so `--check anki` can still update Anki.

Each changed pin is replaced atomically as the updater processes it. If a
later lookup fails, earlier updates remain in place.
Review the changes with `git diff -- support/versionfile/` and check
`git status --short support/versionfile/` for new files. Commit the pins
with any related installer changes.

## Add a release source

Add an entry to [.index.json](../support/versionfile/.index.json) using the
application name as the key. All three settings are required.

```json
{
  "ucx": {
    "schema": "github",
    "asset": "ucx-$VERSION.tar.gz",
    "url": "https://api.github.com/repos/openucx/ucx/releases/latest"
  }
}
```

- `github` selects a published asset from a stable release with a numeric
  tag. The asset must provide a SHA-256 digest.
- `openmpi` uses the stable version identified by the Open MPI 5.0 index,
  which can also list release candidates.

The [jq filter](../support/process-version-schema.jq) expands `$NAME` to the
application name, `$TAG` to the upstream tag and `$VERSION` to the version
without a leading `v`. For example, the UCX tag `v1.23.0` produces the
filename `ucx-1.23.0.tar.gz`. For Open MPI the tag and version are identical.

The filter uses the first exact filename match and verifies the format of
its SHA-256 digest and HTTPS URL. A missing asset stops the update.

Run the updater with the new name and inspect the resulting file before
using it in a role or image.

## Read pins in Ansible

The [lookup plugin](../plugins/lookup/versionfile.py) requires at least one
application name. A single lookup returns a dictionary with `name`, `version`,
`sha256` and `url`. Use `query` to retrieve a list in the requested order.

```yaml
anki_release: "{{ lookup('versionfile', 'anki') }}"
mpi_releases: "{{ query('versionfile', 'ucx', 'openmpi') }}"
ucx_record: "{{ lookup('versionfile', 'ucx', raw=true) }}"
```

Raw mode returns the original line without its trailing newline. The default
directory comes from [defaults/main.yml](../defaults/main.yml). To read
a different directory for just one call, supply the `directory` argument.

```yaml
anki_release: "{{ lookup('versionfile', 'anki', directory='/path/to/pins') }}"
```

The [Anki role](../roles/rodriados.software/anki/tasks/main.yml) passes the
archive URL and checksum to its installer through `ANKI_URL` and
`ANKI_CHECKSUM`. Changing the pin affects fresh installations only.
For container builds, see [sandboxes](sandboxes.md).
