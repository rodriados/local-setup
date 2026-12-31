# Sandboxes

[All guides](README.md) · [Profiles](profiles.md)

## Select environments

Edit the existing `sandboxes.install` list in the personal configuration.
This example requests the PHP environment and the CUDA-enabled MPI image.

```yaml
sandboxes:
  install:
    - php
    - mpi
```

Use `install: []` to skip sandbox registration. To run sandbox setup after
preparing the personal profile, use the sandbox tag.

```sh
ansible-playbook main.yml -e profile=personal --tags sandboxes -K
```

The [registration tasks](../roles/rodriados.internal/sandbox/tasks/register.yml)
prepare the host and add each requested sandbox to the temporary
`container_provisioning` inventory group. The second play runs the
[provisioning tasks](../roles/rodriados.internal/sandbox/tasks/provision.yml)
for those entries. Check mode skips registration.

## Define an environment

Create a folder under
[files/containers](../roles/rodriados.internal/sandbox/files/containers/)
with a matching name and a `config.yml`. For example, a sandbox named
`tools` could export the container's `jq` command to the host.

```yaml
name: tools
image: ubuntu:26.04
additional_packages:
  - jq
exported_bins:
  - /usr/bin/jq
```

Add `tools` to the installation list. To use a definition outside the role,
supply a mapping with `name` and an absolute `file` path instead of a string.

The [assembly template](../roles/rodriados.internal/sandbox/templates/sandbox-assembly.ini.j2)
turns list items into repeated Distrobox settings. It adds a shared volume
at `/opt/sandbox/shared` and a private one at `/opt/sandbox/private`.
Inspect the generated file at `~/.local/share/sandbox/assembly/tools.ini`
when diagnosing the example. The role runs the container setup tasks when
Distrobox reports that it created the container.

## Build a local image

The [PHP definition](../roles/rodriados.internal/sandbox/files/containers/php/config.yml)
uses a published image. For a local build, place a `Containerfile` or
`Dockerfile` beside `config.yml` and set `image` to `localhost/sandbox:<name>`.
Provisioning prefers the Containerfile when both exist.

The build file's directory is the primary context. A second named context,
`versionfile`, makes [release pins](versionfile.md) available to the build.
The [MPI Dockerfile](../roles/rodriados.internal/sandbox/files/containers/mpi/Dockerfile)
copies just two pins into its builder stage.

```dockerfile
COPY --from=versionfile /ucx /openmpi /tmp/mpi/versionfile/
```

Changing Anki leaves this layer cached. Changing UCX or Open MPI invalidates
the copy and the following build steps. To build the MPI image manually with
the repository pins, run the following from the repository root.

```sh
podman build --build-context versionfile="$PWD/support/versionfile" \
  -t localhost/sandbox:mpi roles/rodriados.internal/sandbox/files/containers/mpi
```
