# Testing

[All guides](README.md) · [Roles](roles.md)

Use an isolated home for installation tests. Keep temporary scripts and
fixtures in the Git-ignored `.ai-playground/` directory. Run the commands
below from the repository root so Ansible finds [ansible.cfg](../ansible.cfg).

## Lint and syntax checks

Install [lint dependencies](../requirements-lint.txt) in a Python environment
and install the roles and collections listed in [requirements.yml](../requirements.yml).

```sh
python3 -m pip install -r requirements-lint.txt
ansible-galaxy install -r requirements.yml
yamllint .
ansible-lint
ansible-playbook main.yml --syntax-check -e profile=minimal
ansible-playbook main.yml --syntax-check -e profile=personal
```

A warning about the empty `container_provisioning` group is expected during
syntax checks. The workstation play adds hosts to that group at runtime.

## Preview a profile

Prepare a matching [configuration](configuration.md) before running the
playbook. This example uses the same exclusions as the
[CI dry run](../.github/workflows/run-tests-ci.yml).

```sh
ansible-playbook main.yml --check -e profile=personal \
  --skip-tags dotfiles,postman,spotify,vscode
```

Check mode skips sandbox registration and the Anki archive installation.
Use an isolated installation test to exercise those paths.

## Preview release updates

Compare the [release pins](versionfile.md) with upstream releases without
writing changes. This command requires network access.

```sh
support/update-versions.sh --dry-run
```

## Run a Molecule scenario

Use Docker and a Python environment containing the
[Molecule dependencies](../requirements-molecule.txt). Make sure `pytest`
and `molecule` come from that environment so the verifier can load Testinfra.

```sh
python3 -m pip install -r requirements-molecule.txt
molecule test -s anki
```

The [Anki scenario](../molecule/anki/molecule.yml) installs Anki in a
disposable container, repeats the role to check for unexpected changes
and verifies that the binary runs and the desktop entry and audio tools
are present. Use `nvm` or `openspec` in place of `anki` for the other
[CI scenarios](../.github/workflows/run-tests-molecule.yml).
