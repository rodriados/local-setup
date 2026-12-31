# Local Setup

## Configuration

- Only roles under `roles/rodriados.profile/` may read the `configuration` object.
  The root playbook loads it from `configuration.yml`.
- Resolve user choices in the profile and pass the resulting values to internal
  and software roles as variables. Keep global defaults independent of
  `configuration`.
- Put settings shared by both profiles in the minimal profile. The personal
  profile depends on it.
- Use `defaults/main.yml` for settings users can change through `overrides.yml`.
- Use `vars/main.yml` for internal constants such as installer URLs and for
  values derived from profile configuration.
- Always specify `tasks_from` when calling `rodriados.internal/nvm`. Choose
  `install`, `node`, or `package` according to what the caller needs.

## Verification

- Use the Git-ignored `.ai-playground/` directory for local test scripts,
  fixtures, and other temporary work. Never commit its contents.
- Keep `.ai-playground/` lean. Reuse existing test environments and fixtures
  when possible. After testing, remove disposable artifacts you created and
  keep only files you expect to reuse.
- Run `yamllint .` and check both profiles with `ansible-playbook main.yml
  --syntax-check -e profile=PROFILE`, replacing `PROFILE` with `minimal` or
  `personal`.
- Use an isolated home for installation tests. Keep local configuration and
  credentials out of commits.
