# Configuration

[All guides](README.md) · [Profiles](profiles.md)

## First run

Run [setup.sh](../setup.sh) as your regular user on Linux or macOS. Have
`pipx` available so the script can install Ansible if needed. For example,
to start with the minimal profile, run the following command in a terminal.

```sh
./setup.sh minimal
```

When `configuration.yml` is missing, setup copies the selected template and
opens it in `$VISUAL`, `$EDITOR` or `vi`, in that order. **Saving and closing
the editor continues installation.** Setup installs the Galaxy dependencies
and asks for the privilege escalation password when it runs the playbook.

Before closing the editor, review these settings.

- Replace the sample `user.name` and `user.email`. Both profiles validate them.
- Set `dotfiles.src` to your repository or archive and review the installation
  command. Set `dotfiles.install` to `false` to skip this step.
- Review the enabled packages and tools. For the personal profile, also check
  the driver, application and sandbox selections.

For a noninteractive session, prepare `configuration.yml` first. If setup has
to create it, the script stops so you can edit it before running setup again.

## Change profiles without losing local edits

Both profiles read the same root `configuration.yml`. When switching profiles,
compare your file with the [minimal](../vars/configuration-minimal.yml.tpl)
or [personal](../vars/configuration-personal.yml.tpl) template and merge the
sections you need. Selecting a different profile reuses the existing file.

**Setting the CONFIGURATION environment variable overwrites configuration.yml**
with the selected template, even when the variable is empty. Leave it unset
to preserve your edits.

## Override defaults

The playbook loads [global defaults](../defaults/main.yml) and then looks
for `overrides.yml` at the repository root, with `vars/overrides.yml` as a
fallback. Use the root file to customize settings such as the directory
Ansible reads for [release pins](versionfile.md).

```yaml
versionfile: "/absolute/path/to/local/pins"
```

The updater still writes to `support/versionfile/`. Keep local configuration,
overrides and credentials out of commits.
