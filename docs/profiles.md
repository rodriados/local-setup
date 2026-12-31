# Profiles

[All guides](README.md) · [Configuration](configuration.md)

[The playbook](../main.yml) selects one profile for the workstation. Running
`./setup.sh` without an argument prompts for a profile in a terminal. The
default is `minimal`.

- [Minimal](../roles/rodriados.profile/minimal/tasks/main.yml)
  covers essentials, packages, SSH, GPG, Git, shell tools and dotfiles.
- [Personal](../roles/rodriados.profile/personal/tasks/main.yml)
  adds drivers, desktop applications and sandboxes.

The personal profile [depends on minimal](../roles/rodriados.profile/personal/meta/main.yml).
Run it once to apply both sets of enabled tasks.

```sh
./setup.sh personal
```

## Run a subset

Once you have prepared the configuration and installed the dependencies,
use Ansible tags to limit a run. Inspect the available tags first.

```sh
ansible-playbook main.yml -e profile=personal --list-tags
```

For example, to install Anki, enable the following option in the existing
`apps.install` section of `configuration.yml`.

```yaml
apps:
  install:
    anki: true
```

```sh
ansible-playbook main.yml -e profile=personal --tags anki -K
```

The tag filters tasks. The [application conditions](../roles/rodriados.profile/personal/tasks/apps.yml)
still apply, so Anki runs only on Debian-family x86-64 systems with the option
enabled. Tasks tagged `always` still load configuration and validate the user
details. See [testing](testing.md) for a dry run.
