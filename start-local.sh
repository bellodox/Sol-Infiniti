#!/bin/sh
set -eu
cd -- "$(dirname -- "$0")"
if ! command -v node >/dev/null 2>&1; then
  echo 'Install Node.js 22 or 24 LTS (including npm), then run this script.' >&2
  exit 1
fi
exec node start-local.mjs "$@"
