#!/bin/sh
# Compatibility wrapper for older Vercel settings that used
# "sh scripts/vercel-build.sh". The real script lives in the project root.
# Plain POSIX sh; also strips Windows (CR) line endings before running it.
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
tr -d '\r' < "${ROOT}/vercel-build.sh" > /tmp/luna-build.sh
LUNA_PROJECT_ROOT="${ROOT}" exec bash /tmp/luna-build.sh "$@"
