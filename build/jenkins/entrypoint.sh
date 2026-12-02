#!/bin/bash
# Wonderland Jenkins entrypoint. Stages the per-player flag into the directory JCasC reads file
# secrets from ($SECRETS), so the `flag` credential resolves at boot — WITHOUT the flag ever being
# an image layer, a spec value or a process environment variable (a pipeline must bind the
# credential to read it, and the deploy step only prints it once a public bucket is deployed, which
# is the whole point of the challenge).
#
# Isoloom mounts the per-player input as a read-only file at /run/lab/secrets/flag. When it is empty
# (an offline start — local, CI) the inert development placeholder is staged instead, so the lab
# still comes up and is solvable.
set -eu

DEV='dodo-dev-flag-not-a-real-secret-0000'
SRC_FLAG='/run/lab/secrets/flag'
SECRETS_DIR="${SECRETS:-/run/lab/casc_secrets}"

# admin's password: random, once per container (kept across restarts so a running Jenkins still
# matches it), never shown. The player is alice; nothing in the lab signs in as admin.
ADMIN_PASSWORD="$(head -c 32 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 32)"

stage() {  # $1 = destination directory
  mkdir -p "$1"
  if [ -s "$SRC_FLAG" ]; then
    tr -d '\r\n' < "$SRC_FLAG" > "$1/flag"
  else
    printf '%s' "$DEV" > "$1/flag"
  fi
  chmod 0400 "$1/flag"
  if [ ! -s "$1/admin_password" ]; then
    printf '%s' "$ADMIN_PASSWORD" > "$1/admin_password"
    chmod 0400 "$1/admin_password"
  fi
}

stage "$SECRETS_DIR"
# Fallback: JCasC's Docker secret source defaults to /run/secrets when $SECRETS is unset.
stage /run/secrets 2>/dev/null || true

exec /usr/bin/tini -- /usr/local/bin/jenkins.sh "$@"
