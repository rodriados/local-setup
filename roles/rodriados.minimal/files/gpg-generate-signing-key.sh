#!/usr/bin/env sh
# Personal workspace setup automation.
# @file The script for finding and generating GPG keys.
# @author Rodrigo Siqueira <me@rodriados.com>
# @copyright 2026-present Rodrigo Siqueira
set -eu

# Auxiliary function to bail out with a message.
# @param $1 The informative message to bail out of the script with.
# @return Never returns and kills execution.
fatal () {
  echo "$1" >&2
  exit 1
}

# If we can't build the user identity, then we have no way of knowing whether a key
# already exists or a new one must be generated. Therefore, we bail out.
if [ -z "${ANSIBLE_USER_NAME:-}" ] || [ -z "${ANSIBLE_USER_EMAIL:-}" ]; then
  fatal "The user name and email are required to generate a GPG key."
fi

GPG_USER_IDENTITY="$ANSIBLE_USER_NAME <$ANSIBLE_USER_EMAIL>"
GPG_USER_PASSPHRASE="${ANSIBLE_GPG_PASSPHRASE:-}"
GPG_ALGORITHM="${ANSIBLE_GPG_ALGORITHM:-default}"
GPG_EXPIRY="${ANSIBLE_GPG_EXPIRY:-never}"
GPG_USAGE="${ANSIBLE_GPG_USAGE:-default}"

# Searches for an already present key for the given user identity.
# @param $1 The user identity to search a key for.
# @return The ids of existing valid keys for the user.
gpg_get_secret_key_id () {
  gpg --batch --with-colons --list-secret-keys "$1" 2> /dev/null | \
    grep -E '^(sec|ssb):[^erd]?:' | cut -d: -f5 | grep .
}

# Generates a new key with the given user identity and GPG configuration.
# @param stdin The passphrase to use with the newly generated key.
# @return None. The new key must be queried from GPG.
gpg_generate_new_key () {
  gpg --batch --yes --pinentry-mode loopback --passphrase-fd 0 \
    --quick-generate-key "$GPG_USER_IDENTITY" "$GPG_ALGORITHM" "$GPG_USAGE" "$GPG_EXPIRY"
}

# Searches for existing secret keys for the given user identity. If none is found,
# then a new key is generated given with the previously set configurations.
if SECRET_KEY_ID="$(gpg_get_secret_key_id "$GPG_USER_IDENTITY")";
  then echo "$SECRET_KEY_ID"
  else
    printf '%s' "$GPG_USER_PASSPHRASE" | gpg_generate_new_key > /dev/null 2>&1
    gpg_get_secret_key_id "$GPG_USER_IDENTITY"
    exit 9
fi
