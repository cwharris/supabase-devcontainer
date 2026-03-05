#!/usr/bin/env bash
set -euo pipefail

# Directory of this script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

REPO_SSH="git@github.com:supabase/supabase.git"
REPO_TAG="v1.26.02"

DEST_ROOT="$SCRIPT_DIR/.."
DEST="$DEST_ROOT/supabase"
PATHS=(docker)   # add more paths if you want

# Ensure deps dir exists
mkdir -p "$DEST_ROOT"

# Clone if missing
if [[ ! -d "$DEST/.git" ]]; then
  echo "Cloning (shallow + partial + sparse) into $DEST ..."
  git clone \
    --depth 1 \
    --filter=blob:none \
    --sparse \
    --no-checkout \
    "$REPO_SSH" "$DEST"
else
  echo "Repo already exists at $DEST"
fi

cd "$DEST"

# # Make sure we're on a branch (some Git versions leave you detached after clone+no-checkout)
# # Prefer origin/HEAD, fall back to origin/master/main if needed.
# DEFAULT_BRANCH="$(git symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null | sed 's|^origin/||' || true)"
# if [[ -z "${DEFAULT_BRANCH}" ]]; then
#   for b in main master; do
#     if git show-ref --verify --quiet "refs/remotes/origin/$b"; then
#       DEFAULT_BRANCH="$b"
#       break
#     fi
#   done
# fi
# : "${DEFAULT_BRANCH:=main}"

# Ensure remote is up to date (still shallow)
git fetch --depth 1 origin "refs/tags/$REPO_TAG:refs/tags/$REPO_TAG" >/dev/null 2>&1 || true

# Configure sparse checkout to only the requested paths
git sparse-checkout init --cone >/dev/null 2>&1 || true
git sparse-checkout set "${PATHS[@]}"

# Checkout/update working tree
git checkout -q "refs/tags/$REPO_TAG" 2>/dev/null || git checkout -q -B "$REPO_TAG" "refs/tags/$REPO_TAG"
git pull --ff-only --depth 1 origin "refs/tags/$REPO_TAG" >/dev/null 2>&1 || true

echo "Done."
echo "Supabase docker directory is at: $DEST/docker"