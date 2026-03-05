#!/usr/bin/env bash
set -euo pipefail

# Directory of this script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

sudo rm -rf "$SCRIPT_DIR/../supabase/docker/volumes/db/data"