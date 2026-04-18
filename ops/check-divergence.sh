#!/usr/bin/env bash
# Bounded sync receipt — never mutates state.
set -euo pipefail
UPSTREAM_REF="${UPSTREAM_REF:-upstream/main}"
BRANCH="${BRANCH:-HEAD}"
git fetch upstream --tags --quiet
git fetch origin --tags --quiet
echo "repo=$(basename "$(git rev-parse --show-toplevel)")"
echo "branch=$(git rev-parse --abbrev-ref "$BRANCH")"
echo "head=$(git rev-parse "$BRANCH")"
echo "upstream_ref=$UPSTREAM_REF"
echo "upstream_sha=$(git rev-parse "$UPSTREAM_REF")"
echo "ahead=$(git rev-list --count "$UPSTREAM_REF..$BRANCH")"
echo "behind=$(git rev-list --count "$BRANCH..$UPSTREAM_REF")"
echo "latest_upstream_tag=$(git describe --tags --abbrev=0 "$UPSTREAM_REF" 2>/dev/null || true)"
