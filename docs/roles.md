# Roles

[All guides](README.md) · [Testing](testing.md)

## Where a change belongs

- [Profile roles](../roles/rodriados.profile/) read the `configuration` object
  loaded by [main.yml](../main.yml). They decide what to install and pass
  resolved settings to the other roles.
- [Software roles](../roles/rodriados.software/) install individual tools.
- [Internal roles](../roles/rodriados.internal/) provide shared operations such
  as registering sandboxes and installing packages through NVM.

Put shared behavior in the minimal profile. The personal profile inherits it.
Keep global defaults independent of `configuration`. Use role `defaults/main.yml`
for settings users can override and `vars/main.yml` for internal constants
or values derived within the role.

## Add an application to the personal profile

1. Add the switch under `apps.install` in the
   [personal template](../vars/configuration-personal.yml.tpl). Add it to your
   local configuration too if you want to exercise it on an existing setup.
2. Import the role in [apps.yml](../roles/rodriados.profile/personal/tasks/apps.yml).
   Give it a tag, guard the option with `default(false)` for older configurations,
   and check any platform restrictions here.
3. Implement the installer under `roles/rodriados.software/<name>/tasks/`.
   Check for the desired installed state before downloading or running an
   installer. When calling `rodriados.internal/nvm`, specify `tasks_from`
   explicitly for the operation.
4. Add tests for a fresh installation and an unchanged second run. Check
   both profiles so that personal additions leave minimal usable.

## Example with Anki

The profile handles the platform check and privilege escalation. The
[role variables](../roles/rodriados.software/anki/vars/main.yml) use the
[versionfile lookup](versionfile.md) to retrieve the archive metadata.

The [installer](../roles/rodriados.software/anki/tasks/main.yml) checks for
the pinned version's metadata under `/usr/local/share/anki`. It ensures
the runtime dependencies are present even when that version is installed.
When installation is needed, it verifies the download, extracts the archive
and runs its installer. An `always` block cleans up the temporary directory.
