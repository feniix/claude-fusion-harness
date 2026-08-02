#!/usr/bin/env bash
set -euo pipefail

input="${1:-}"

slug="$(printf '%s' "$input" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//')"

printf '%s\n' "$slug"
