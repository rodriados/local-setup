# Personal workspace setup automation.
# @file Read pinned release metadata for one or more applications.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira
DOCUMENTATION = r"""
  name: versionfile
  author: Rodrigo Siqueira <me@rodriados.com>
  short_description: Read pinned application releases.
  description:
    - Return the name, version, SHA-256 checksum and URL for each requested app.
  options:
    _terms:
      description: Application names.
      required: true
      type: list
    directory:
      description: Override the directory specified by the versionfile variable.
      required: true
      type: str
      vars:
        - name: versionfile
    raw:
      description: Return the original record without the trailing newline.
      type: bool
      default: false
"""

import os, re

from ansible.errors import AnsibleLookupError
from ansible.plugins.lookup import LookupBase

VERSIONFILE_PATTERN = re.compile(
  pattern = r"""
    (?P<name>[a-zA-Z0-9][a-zA-Z0-9-_]+)\s+
    (?P<version>\S+)\s+
    (?P<sha256>[a-fA-F0-9]{64})\s+
    (?P<url>https?://\S+)
  """,
  flags = re.VERBOSE,
)

class LookupModule(LookupBase):
  """
  Lookup plugin for pinned application versions.
  It searches the pinned application version in the versionfile.
  It returns the retrieved version as a structured object.
  """

  def run(self, terms, variables=None, **kwargs):
    """
    Retrieves a pinned application version from the specified versionfile.
    :param terms: List of applications to retrieve the version for.
    :param variables: The caller's context variables registry.
    :param kwargs: Additional keyword arguments:
      - directory: If set, defines the target versions lookup directory.
      - raw: If true, forces the return of the raw version string.
    :return: List of found application versions.
    """
    self.set_options(var_options=variables, direct=kwargs)

    if not terms:
      raise AnsibleLookupError('At least one application required')

    self.raw = self.get_option('raw')
    self.directory = os.path.expanduser(
      self._templar.template(self.get_option('directory')))
    return list(self._read_version(self.directory, terms))

  def _read_version(self, directory, applist):
    """
    Reads and validates each application's version file in the requested order.
    :param directory: Directory containing the version files.
    :param applist: List of application names to look up.
    :yield: The stripped first line in raw mode or the parsed release metadata.
    :raises AnsibleLookupError: If a file cannot be read or its record is invalid.
    """
    for app in applist:
      try:
        filepath = os.path.join(directory, app)
        with open(filepath, 'r') as f:
          version = f.readline().strip()
        parsed = self._parse_version(app, version)
        yield version if self.raw else parsed
      except OSError as e:
        raise AnsibleLookupError(f"Cannot read versionfile for {app}: {e}") from e

  def _parse_version(self, app, version):
    """
    Parses a release record and checks that it names the requested application.
    :param app: Expected application name.
    :param version: Release record read from the version file.
    :return: A dictionary with the name, version, SHA-256 checksum and URL.
    :raises AnsibleLookupError: If the format is invalid or the name differs.
    """
    if match := re.fullmatch(VERSIONFILE_PATTERN, version):
      if app == match['name']:
        return match.groupdict()
    raise AnsibleLookupError(f"Invalid versionfile formatting for {app}")
