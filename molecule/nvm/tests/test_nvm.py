# Personal workspace setup automation.
# @file Testinfra tests for the NVM role.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira

def run_in_bash(host, command):
  return host.check_output(f"bash -ecl '{command}'")

def test_nvm_installed(host, varfile):
  nvmdir = varfile['nvm_installation_directory']
  script = host.file(f"{nvmdir}/nvm.sh")
  assert script.is_file
  assert script.size > 0

  version = run_in_bash(host, "nvm --version")
  assert version == "0.42.0"

def test_node_version(host, varfile):
  version = run_in_bash(host, "node --version")
  assert version.startswith(f"v{varfile['nvm_node_version']}.")

def test_global_package(host, varfile):
  nvmdir = varfile["nvm_installation_directory"]
  prefix = run_in_bash(host, "npm prefix -g")
  assert prefix.startswith(f"{nvmdir}/versions/node/v{varfile['nvm_node_version']}.")

  package = varfile["nvm_npm_package"]
  pkgfile = host.file(f"{prefix}/lib/node_modules/{package}/package.json")
  assert pkgfile.is_file
