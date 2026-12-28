# Personal workspace setup automation.
# @file Testinfra tests for the OpenSpec role.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira

import json

def run_in_bash(host, command):
  return host.check_output("bash -ecl %s", command)

def test_openspec_executable(host, varfile):
  nvmdir = varfile["nvm_installation_directory"]
  prefix = run_in_bash(host, "npm prefix -g")
  assert prefix.startswith(f"{nvmdir}/versions/node/v{varfile['nvm_node_version']}.")
  assert run_in_bash(host, "command -v openspec") == f"{prefix}/bin/openspec"

def test_openspec_version(host, varfile):
  package = varfile["expected_package"]
  modules = run_in_bash(host, "npm root -g")
  manifest = host.file(f"{modules}/{package}/package.json")
  metadata = json.loads(manifest.content_string)
  assert metadata["name"] == package

  version = run_in_bash(host, "openspec --version")
  assert version == metadata["version"]
