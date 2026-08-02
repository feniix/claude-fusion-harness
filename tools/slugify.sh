#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

export LC_ALL=C

slug=$(
  printf '%s' "${1-}" |
    tr '[:upper:]' '[:lower:]' |
    tr -cs '[:alnum:]' '-' |
    sed 's/^-//; s/-$//'
)

printf '%s\n' "$slug"
# touched by user during takeover
