#!/usr/bin/env bash
set -euo pipefail

# docker-compose-all.sh
# Usage: ./docker-compose-all.sh <command> [args...]
# Scans the current directory for docker-compose.*.yml and docker-compose.yml files
# and runs `docker compose -f <file> -f <file> ... <command> [args...]`.

cd "$(dirname "$(readlink -f "$0")")"

if [ $# -lt 1 ]; then
  echo "Usage: $0 <command> [args...]"
  exit 2
fi

cmd="$1"
shift || true

# Candidate patterns in priority order
patterns=(docker-compose.*.yml docker-compose.yml)
compose_args=()

for pat in "${patterns[@]}"; do
  # expand the glob; if no matches, the glob stays literal, so use a loop
  for f in $pat; do
    if [ -f "$f" ]; then
      compose_args+=( -f "$f" )
    fi
  done
done

if [ ${#compose_args[@]} -eq 0 ]; then
  echo "No docker-compose files found in $(pwd). Looking for patterns: ${patterns[*]}" >&2
  exit 1
fi

# Run docker compose with constructed args
exec docker compose "${compose_args[@]}" "$cmd" "$@"
