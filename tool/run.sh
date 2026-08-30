#!/usr/bin/env bash
# Loads the gitignored .env and runs the app with the API key injected
# via --dart-define, so the secret is NEVER stored in the repository.
set -euo pipefail
cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
  echo "ERROR: .env not found. Copy .env.example to .env and fill in API_KEY." >&2
  exit 1
fi

set -a
source .env
set +a

exec flutter run --dart-define=API_KEY="${API_KEY}" "$@"
